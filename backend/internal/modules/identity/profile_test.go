package identity_test

import (
	"encoding/json"
	"net/http"
	"strings"
	"testing"
	"time"
)

type profile struct {
	Email, DisplayName, Timezone string
	Settings                     struct {
		Theme, TextSize string
		ReduceMotion    bool
		SoundEffects    bool
		AutoplayAudio   bool
	}
}

func decode[T any](t *testing.T, res response) (v T) {
	t.Helper()
	if err := json.Unmarshal([]byte(res.raw), &v); err != nil {
		t.Fatal(err)
	}
	return v
}

func (a *app) as(token, method, path, body string) response {
	a.t.Helper()
	return a.call(method, "/v1/me"+path, body, "Authorization", "Bearer "+token)
}

// FR-ACC-07
func TestIdentity_ProfileIsSharedByDevices(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	phone := a.signUp("an@example.com", "mat-khau-1")
	tablet := a.post("login", login("an@example.com", "mat-khau-1", "ios")).body.Token
	first := decode[profile](t, a.as(phone, http.MethodGet, "", ""))
	if first.Timezone != "Asia/Ho_Chi_Minh" || first.Settings.Theme != "system" || first.Settings.TextSize != "medium" ||
		!first.Settings.SoundEffects || !first.Settings.AutoplayAudio {
		t.Fatalf("defaults = %+v", first)
	}
	a.want(a.as(phone, http.MethodPatch, "", `{"displayName":"  Thu An ","settings":{"theme":"dark","autoplayAudio":false}}`), http.StatusOK, "")
	a.want(a.as(tablet, http.MethodPatch, "", `{"timezone":"Asia/Tokyo","settings":{"reduceMotion":true}}`), http.StatusOK, "")
	got := decode[profile](t, a.as(phone, http.MethodGet, "", ""))
	if got.DisplayName != "Thu An" || got.Timezone != "Asia/Tokyo" || got.Settings.Theme != "dark" || !got.Settings.ReduceMotion ||
		!got.Settings.SoundEffects || got.Settings.AutoplayAudio || got.Email != "an@example.com" {
		t.Errorf("profile = %+v", got)
	}
}

func TestIdentity_ProfileValidation(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	token := a.signUp("an@example.com", "mat-khau-1")
	for field, body := range map[string]string{
		"displayName": `{"displayName":"   "}`,
		"timezone":    `{"timezone":"Local"}`,
		"theme":       `{"settings":{"theme":"pink"}}`,
		"textSize":    `{"settings":{"textSize":"tiny"}}`,
	} {
		res := a.as(token, http.MethodPatch, "", body)
		a.want(res, http.StatusBadRequest, "VALIDATION_FAILED")
		if res.body.Error.Details.Fields[field] == "" {
			t.Errorf("%s: %s", field, res.raw)
		}
	}
	a.want(a.call(http.MethodPatch, "/v1/me", `{"displayName":"x"}`), http.StatusUnauthorized, "SESSION_EXPIRED")
}

func TestIdentity_ChangePasswordKeepsOnlyThisDevice(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	here := a.signUp("an@example.com", "mat-khau-1")
	other := a.post("login", login("an@example.com", "mat-khau-1", "ios")).body.Token
	res := a.as(here, http.MethodPost, "/password", `{"currentPassword":"sai-mat-khau","password":"mat-khau-2"}`)
	a.want(res, http.StatusBadRequest, "VALIDATION_FAILED")
	if res.body.Error.Details.Fields["currentPassword"] == "" {
		t.Error(res.raw)
	}
	a.want(a.as(other, http.MethodGet, "", ""), http.StatusOK, "")
	a.want(a.as(here, http.MethodPost, "/password", `{"currentPassword":"mat-khau-1","password":"mat-khau-2"}`), http.StatusNoContent, "")
	a.want(a.as(here, http.MethodGet, "", ""), http.StatusOK, "")
	a.want(a.as(other, http.MethodGet, "", ""), http.StatusUnauthorized, "SESSION_EXPIRED")
	a.want(a.post("login", login("an@example.com", "mat-khau-1", "ios")), http.StatusUnauthorized, "INVALID_CREDENTIALS")
	a.want(a.post("login", login("an@example.com", "mat-khau-2", "ios")), http.StatusOK, "")
}

func TestIdentity_PasswordGuessesAreLimited(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	token := a.signUp("an@example.com", "mat-khau-1")
	for range 10 {
		a.want(a.as(token, http.MethodPost, "/password", `{"currentPassword":"sai","password":"mat-khau-2"}`), http.StatusBadRequest, "VALIDATION_FAILED")
	}
	a.want(a.as(token, http.MethodPost, "/password", `{"currentPassword":"mat-khau-1","password":"mat-khau-2"}`), http.StatusTooManyRequests, "RATE_LIMITED")
}

type devices struct {
	Items []struct {
		ID, Platform string
		Current      bool
	}
}

func TestIdentity_RevokeDevice(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	here := a.signUp("an@example.com", "mat-khau-1")
	lost := a.post("login", login("an@example.com", "mat-khau-1", "ios")).body.Token
	stranger := a.signUp("binh@example.com", "mat-khau-1")
	list := decode[devices](t, a.as(here, http.MethodGet, "/sessions", ""))
	if len(list.Items) != 2 {
		t.Fatalf("devices = %+v", list)
	}
	for _, d := range list.Items {
		if d.Current != (d.Platform == "android") {
			t.Errorf("device = %+v", d)
		}
		if !d.Current {
			a.want(a.as(stranger, http.MethodDelete, "/sessions/"+d.ID, ""), http.StatusNotFound, "NOT_FOUND")
			a.want(a.as(lost, http.MethodGet, "", ""), http.StatusOK, "")
			a.want(a.as(here, http.MethodDelete, "/sessions/"+d.ID, ""), http.StatusNoContent, "")
		}
	}
	a.want(a.as(lost, http.MethodGet, "", ""), http.StatusUnauthorized, "SESSION_EXPIRED")
	a.want(a.as(here, http.MethodGet, "", ""), http.StatusOK, "")
	a.want(a.as(here, http.MethodDelete, "/sessions/khong-phai-id", ""), http.StatusNotFound, "NOT_FOUND")
}

func TestIdentity_SessionRenewsWhileInUse(t *testing.T) {
	t.Parallel()
	a := newApp(t)
	a.signUp("an@example.com", "mat-khau-1")
	res := a.post("login", login("an@example.com", "mat-khau-1", "web"))
	pair, _, _ := strings.Cut(res.header.Get("Set-Cookie"), ";")
	if got := a.call(http.MethodGet, "/v1/me", "", "Cookie", pair).header.Get("Set-Cookie"); got != "" {
		t.Errorf("fresh session was renewed: %s", got)
	}
	a.exec("UPDATE identity.session SET expires_at = now() + interval '3 days'")
	renewed := a.call(http.MethodGet, "/v1/me", "", "Cookie", pair).header.Get("Set-Cookie")
	if !strings.HasPrefix(renewed, pair+";") {
		t.Fatalf("cookie = %q", renewed)
	}
	cookie, err := http.ParseSetCookie(renewed)
	if err != nil || time.Until(cookie.Expires) < 29*24*time.Hour {
		t.Errorf("cookie expires %v, %v", cookie, err)
	}
	if n := a.count("SELECT count(*) FROM identity.session WHERE expires_at > now() + interval '29 days'"); n != 1 {
		t.Errorf("%d sessions renewed, want 1", n)
	}
}
