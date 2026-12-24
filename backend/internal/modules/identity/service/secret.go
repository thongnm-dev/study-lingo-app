package service

import (
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"math/big"

	"github.com/alexedwards/argon2id"
)

// hashParams theo mức tối thiểu OWASP khuyến nghị cho argon2id: 19 MiB, 2 vòng, 1 luồng.
var hashParams = &argon2id.Params{Memory: 19 * 1024, Iterations: 2, Parallelism: 1, SaltLength: 16, KeyLength: 32}

// newToken trả mã ngẫu nhiên ít nhất 128 bit.
func newToken() string { return rand.Text() }

func newCode() (string, error) {
	n, err := rand.Int(rand.Reader, big.NewInt(1_000_000))
	if err != nil {
		return "", fmt.Errorf("generate code: %w", err)
	}
	return fmt.Sprintf("%06d", n), nil
}

func hashToken(token string) string {
	sum := sha256.Sum256([]byte(token))
	return hex.EncodeToString(sum[:])
}

// hashCode băm mã 6 số bằng token của thiết bị. Cơ sở dữ liệu không có token gốc,
// nên người đọc được bảng cũng không dò ngược ra mã.
func hashCode(token, code string) string {
	mac := hmac.New(sha256.New, []byte(token))
	mac.Write([]byte(code))
	return hex.EncodeToString(mac.Sum(nil))
}
