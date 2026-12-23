package identity_test

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"regexp"
	"strings"
	"sync"
	"testing"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/labstack/echo/v4"
	"github.com/rs/zerolog"

	"github.com/thongnm-dev/study-lingo-app/backend/internal/modules/identity"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/database/dbtest"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/platform/queue"
	"github.com/thongnm-dev/study-lingo-app/backend/internal/server"
)

type app struct {
	t    *testing.T
	pool *pgxpool.Pool
	http *echo.Echo
}

type response struct {
	status int
	header http.Header
	body   struct {
		VerificationToken, ResetToken, Token string
		User                                 struct{ Email, DisplayName string }
		Error                                struct {
			Code    string
			Details struct{ Fields map[string]string }
		}
	}
	raw string
}

func newApp(t *testing.T) *app {
	t.Helper()
	pool := dbtest.New(t)
	jobs, err := queue.NewInserter(pool)
	if err != nil {
		t.Fatal(err)
	}
	accounts, err := identity.New(pool, jobs, true)
	if err != nil {
		t.Fatal(err)
	}
	return &app{t: t, pool: pool, http: server.New(pool, zerolog.Nop(), accounts.Routes)}
}

// call gửi một yêu cầu. headers là các cặp tên, giá trị.
func (a *app) call(method, path, body string, headers ...string) response {
	a.t.Helper()
	req := httptest.NewRequest(method, path, strings.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	for i := 0; i < len(headers); i += 2 {
		req.Header.Set(headers[i], headers[i+1])
	}
	rec := httptest.NewRecorder()
	a.http.ServeHTTP(rec, req)
	res := response{status: rec.Code, header: rec.Header(), raw: rec.Body.String()}
	if res.raw != "" {
		if err := json.Unmarshal(rec.Body.Bytes(), &res.body); err != nil {
			a.t.Fatalf("%s %s: %v: %s", method, path, err, res.raw)
		}
	}
	return res
}

func (a *app) post(path, body string, headers ...string) response {
	a.t.Helper()
	return a.call(http.MethodPost, "/v1/auth/"+path, body, headers...)
}

func (a *app) want(res response, status int, code string) {
	a.t.Helper()
	if res.status != status || res.body.Error.Code != code {
		a.t.Fatalf("got %d %s, want %d %q", res.status, res.raw, status, code)
	}
}

var sixDigits = regexp.MustCompile(`\b\d{6}\b`)

// lastMail trả tiêu đề và mã trong email mới nhất gửi tới địa chỉ này.
func (a *app) lastMail(to string) (subject, code string) {
	a.t.Helper()
	var body string
	err := a.pool.QueryRow(context.Background(),
		`SELECT args->>'subject', args->>'body' FROM queue.river_job WHERE kind = 'send_email' AND args->>'to' = $1 ORDER BY id DESC LIMIT 1`, to).
		Scan(&subject, &body)
	if err != nil {
		a.t.Fatalf("mail to %s: %v", to, err)
	}
	return subject, sixDigits.FindString(body)
}

func (a *app) exec(sql string) {
	a.t.Helper()
	if _, err := a.pool.Exec(context.Background(), sql); err != nil {
		a.t.Fatal(err)
	}
}

func (a *app) count(sql string) (n int) {
	a.t.Helper()
	if err := a.pool.QueryRow(context.Background(), sql).Scan(&n); err != nil {
		a.t.Fatal(err)
	}
	return n
}

func registration(email, password string) string {
	return `{"email":"` + email + `","password":"` + password + `","ageConfirmed":true,"acceptTerms":true}`
}

func login(email, password, platform string) string {
	return `{"email":"` + email + `","password":"` + password + `","platform":"` + platform + `"}`
}

func verification(token, code string) string {
	return `{"verificationToken":"` + token + `","code":"` + code + `","platform":"android"}`
}

// signUp tạo tài khoản và trả token của app.
func (a *app) signUp(email, password string) string {
	a.t.Helper()
	res := a.post("register", registration(email, password))
	a.want(res, http.StatusAccepted, "")
	_, code := a.lastMail(email)
	done := a.post("verify-email", verification(res.body.VerificationToken, code))
	a.want(done, http.StatusCreated, "")
	return done.body.Token
}

func wrong(code string) string {
	if code == "000000" {
		return "111111"
	}
	return "000000"
}

func TestIdentity_RegisterAndRevokeSession(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	res := a.post("register", registration(" An@Example.com ", "mat-khau-1"))
	a.want(res, http.StatusAccepted, "")
	if n := a.count("SELECT count(*) FROM identity.user_account"); n != 0 {
		t.Fatalf("%d accounts before verification", n)
	}
	a.want(a.post("login", login("an@example.com", "mat-khau-1", "ios")), http.StatusUnauthorized, "INVALID_CREDENTIALS")

	_, code := a.lastMail("an@example.com")
	a.want(a.post("verify-email", verification(res.body.VerificationToken, wrong(code))), http.StatusBadRequest, "CODE_INVALID")
	done := a.post("verify-email", verification(res.body.VerificationToken, code))
	a.want(done, http.StatusCreated, "")
	if done.body.User.Email != "an@example.com" || done.body.User.DisplayName != "an" || done.body.Token == "" {
		t.Fatalf("session = %s", done.raw)
	}
	a.want(a.post("verify-email", verification(res.body.VerificationToken, code)), http.StatusBadRequest, "CODE_INVALID")
	if n := a.count("SELECT count(*) FROM identity.consent WHERE withdrawn_at IS NULL"); n != 3 {
		t.Errorf("%d consents, want 3", n)
	}

	bearer := "Bearer " + done.body.Token
	a.want(a.call(http.MethodGet, "/v1/me", "", "Authorization", bearer), http.StatusOK, "")
	a.want(a.post("logout", "", "Authorization", bearer), http.StatusNoContent, "")
	a.want(a.call(http.MethodGet, "/v1/me", "", "Authorization", bearer), http.StatusUnauthorized, "SESSION_EXPIRED")
	a.want(a.call(http.MethodGet, "/v1/me", ""), http.StatusUnauthorized, "SESSION_EXPIRED")
}

func TestIdentity_StoresNoPlainSecret(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	token := a.signUp("an@example.com", "mat-khau-1")
	if n := a.count(`SELECT count(*) FROM identity.auth_identity WHERE secret_hash LIKE '$argon2id$v=19$m=19456,t=2,p=1$%'`); n != 1 {
		t.Error("password is not hashed with argon2id")
	}
	if n := a.count("SELECT count(*) FROM identity.session WHERE token_hash = '" + token + "'"); n != 0 {
		t.Error("session token is stored in plain text")
	}
}

func TestIdentity_ExistingEmailIsNotRevealed(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	a.signUp("an@example.com", "mat-khau-1")
	for _, path := range []string{"register", "password/forgot"} {
		known := a.post(path, registration("an@example.com", "ke-la-mat"))
		unknown := a.post(path, registration("binh@example.com", "ke-la-mat"))
		if known.status != unknown.status || len(known.raw) != len(unknown.raw) {
			t.Errorf("%s: %d %s and %d %s differ", path, known.status, known.raw, unknown.status, unknown.raw)
		}
	}
	known := a.post("login", login("an@example.com", "sai-mat-khau", "ios"))
	unknown := a.post("login", login("khong-co@example.com", "sai-mat-khau", "ios"))
	a.want(known, http.StatusUnauthorized, "INVALID_CREDENTIALS")
	a.want(unknown, http.StatusUnauthorized, "INVALID_CREDENTIALS")
	// Người lạ đăng ký lại không đổi được mật khẩu.
	a.want(a.post("login", login("an@example.com", "mat-khau-1", "ios")), http.StatusOK, "")
}

func TestIdentity_ExistingEmailGetsNotice(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	a.signUp("an@example.com", "mat-khau-1")
	a.want(a.post("register", registration("an@example.com", "ke-la-mat")), http.StatusAccepted, "")
	if subject, code := a.lastMail("an@example.com"); subject != "Bạn đã có tài khoản LangLoop" || code != "" {
		t.Errorf("mail = %q with code %q", subject, code)
	}
	a.want(a.post("password/forgot", `{"email":"binh@example.com"}`), http.StatusAccepted, "")
	if n := a.count("SELECT count(*) FROM queue.river_job WHERE args->>'to' = 'binh@example.com'"); n != 0 {
		t.Error("reset code was sent to an address without an account")
	}
}

func TestIdentity_CodeAttemptsAreLimited(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	res := a.post("register", registration("an@example.com", "mat-khau-1"))
	_, code := a.lastMail("an@example.com")
	var wg sync.WaitGroup
	for range 20 {
		wg.Go(func() { a.post("verify-email", verification(res.body.VerificationToken, wrong(code))) })
	}
	wg.Wait()
	if n := a.count("SELECT attempts FROM identity.email_challenge"); n != 5 {
		t.Errorf("%d attempts counted, want 5", n)
	}
	a.want(a.post("verify-email", verification(res.body.VerificationToken, code)), http.StatusBadRequest, "CODE_INVALID")
}

func TestIdentity_CodeAndSessionExpire(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	token := a.signUp("binh@example.com", "mat-khau-1")
	res := a.post("register", registration("an@example.com", "mat-khau-1"))
	_, code := a.lastMail("an@example.com")
	a.exec("UPDATE identity.email_challenge SET expires_at = now() - interval '1 second'")
	a.exec("UPDATE identity.session SET expires_at = now() - interval '1 second'")
	a.want(a.post("verify-email", verification(res.body.VerificationToken, code)), http.StatusBadRequest, "CODE_INVALID")
	a.want(a.call(http.MethodGet, "/v1/me", "", "Authorization", "Bearer "+token), http.StatusUnauthorized, "SESSION_EXPIRED")
}

func TestIdentity_ConcurrentVerificationCreatesOneAccount(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	var bodies []string
	for range 4 {
		res := a.post("register", registration("an@example.com", "mat-khau-1"))
		_, code := a.lastMail("an@example.com")
		bodies = append(bodies, verification(res.body.VerificationToken, code))
	}
	results := make([]response, len(bodies))
	var wg sync.WaitGroup
	for i, body := range bodies {
		wg.Go(func() { results[i] = a.post("verify-email", body) })
	}
	wg.Wait()
	created := 0
	for _, res := range results {
		if res.status == http.StatusCreated {
			created++
			continue
		}
		a.want(res, http.StatusBadRequest, "CODE_INVALID")
	}
	if n := a.count("SELECT count(*) FROM identity.user_account"); created != 1 || n != 1 {
		t.Errorf("created %d sessions and %d accounts, want 1 and 1", created, n)
	}
}

func TestIdentity_ResetPasswordRevokesEverySession(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	token := a.signUp("an@example.com", "mat-khau-1")
	res := a.post("password/forgot", `{"email":"an@example.com"}`)
	a.want(res, http.StatusAccepted, "")
	_, code := a.lastMail("an@example.com")

	// Mã đặt lại không dùng được cho luồng đăng ký, và ngược lại.
	a.want(a.post("verify-email", verification(res.body.VerificationToken, code)), http.StatusBadRequest, "CODE_INVALID")
	a.want(a.post("password/reset", `{"resetToken":"`+res.body.VerificationToken+`","password":"mat-khau-2"}`), http.StatusBadRequest, "CODE_INVALID")

	ready := a.post("password/verify", verification(res.body.VerificationToken, code))
	a.want(ready, http.StatusOK, "")
	reset := `{"resetToken":"` + ready.body.ResetToken + `","password":"mat-khau-2"}`
	a.want(a.post("password/reset", reset), http.StatusNoContent, "")
	a.want(a.post("password/reset", reset), http.StatusBadRequest, "CODE_INVALID")

	a.want(a.call(http.MethodGet, "/v1/me", "", "Authorization", "Bearer "+token), http.StatusUnauthorized, "SESSION_EXPIRED")
	a.want(a.post("login", login("an@example.com", "mat-khau-1", "ios")), http.StatusUnauthorized, "INVALID_CREDENTIALS")
	a.want(a.post("login", login("an@example.com", "mat-khau-2", "ios")), http.StatusOK, "")
}

func TestIdentity_WebUsesCookie(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	a.signUp("an@example.com", "mat-khau-1")
	res := a.post("login", login("an@example.com", "mat-khau-1", "web"), "Sec-Fetch-Site", "same-origin")
	a.want(res, http.StatusOK, "")
	if res.body.Token != "" {
		t.Error("web response contains the session token")
	}
	cookie := res.header.Get("Set-Cookie")
	for _, part := range []string{"HttpOnly", "Secure", "SameSite=Lax", "Path=/"} {
		if !strings.Contains(cookie, part) {
			t.Errorf("cookie has no %s", part)
		}
	}
	pair, _, _ := strings.Cut(cookie, ";")
	a.want(a.call(http.MethodGet, "/v1/me", "", "Cookie", pair), http.StatusOK, "")
	a.want(a.post("logout", "", "Cookie", pair, "Sec-Fetch-Site", "cross-site"), http.StatusForbidden, "FORBIDDEN")
	a.want(a.call(http.MethodGet, "/v1/me", "", "Cookie", pair), http.StatusOK, "")
	a.want(a.post("logout", "", "Cookie", pair, "Sec-Fetch-Site", "same-origin"), http.StatusNoContent, "")
	a.want(a.call(http.MethodGet, "/v1/me", "", "Cookie", pair), http.StatusUnauthorized, "SESSION_EXPIRED")
}

func TestIdentity_RateLimits(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	for range 10 {
		a.want(a.post("login", login("an@example.com", "sai-mat-khau", "ios")), http.StatusUnauthorized, "INVALID_CREDENTIALS")
	}
	limited := a.post("login", login("an@example.com", "sai-mat-khau", "ios"))
	a.want(limited, http.StatusTooManyRequests, "RATE_LIMITED")
	if limited.header.Get("Retry-After") == "" {
		t.Error("no Retry-After header")
	}
	a.want(a.post("login", login("binh@example.com", "sai-mat-khau", "ios")), http.StatusUnauthorized, "INVALID_CREDENTIALS")
	a.exec("UPDATE identity.rate_limit SET resets_at = now() - interval '1 second'")
	a.want(a.post("login", login("an@example.com", "sai-mat-khau", "ios")), http.StatusUnauthorized, "INVALID_CREDENTIALS")

	for range 5 {
		a.want(a.post("password/forgot", `{"email":"an@example.com"}`), http.StatusAccepted, "")
	}
	a.want(a.post("password/forgot", `{"email":"an@example.com"}`), http.StatusTooManyRequests, "RATE_LIMITED")
}

func TestIdentity_Validation(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	tests := []struct{ name, path, body, field string }{
		{"email sai", "register", registration("khong-phai-email", "mat-khau-1"), "email"},
		{"email kèm tên", "register", registration("An <an@example.com>", "mat-khau-1"), "email"},
		{"mật khẩu ngắn", "register", registration("an@example.com", "1234567"), "password"},
		{"mật khẩu quá dài", "register", registration("an@example.com", strings.Repeat("a", 129)), "password"},
		{"chưa đủ tuổi", "register", `{"email":"an@example.com","password":"mat-khau-1","acceptTerms":true}`, "ageConfirmed"},
		{"chưa đồng ý", "register", `{"email":"an@example.com","password":"mat-khau-1","ageConfirmed":true}`, "acceptTerms"},
		{"mã sai dạng", "verify-email", verification("x", "12345"), "code"},
		{"nền tảng lạ", "login", login("an@example.com", "mat-khau-1", "tivi"), "platform"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			res := a.post(tt.path, tt.body)
			if res.status != http.StatusBadRequest || res.body.Error.Details.Fields[tt.field] == "" {
				t.Errorf("got %d %s", res.status, res.raw)
			}
		})
	}
	if n := a.count("SELECT count(*) FROM identity.email_challenge"); n != 0 {
		t.Errorf("%d rejected registrations were stored", n)
	}
}
