// Package mail gửi email qua SMTP. Email nằm trong hàng đợi River và do worker gửi.
package mail

import (
	"context"
	"fmt"

	"github.com/riverqueue/river"
	gomail "github.com/wneessen/go-mail"
)

// Config là máy chủ SMTP và địa chỉ gửi.
type Config struct {
	Host     string
	Port     int
	Username string
	Password string
	From     string
}

// Args là một email trong hàng đợi.
type Args struct {
	To      string `json:"to"`
	Subject string `json:"subject"`
	Body    string `json:"body"`
}

// Kind là tên loại việc lưu trong hàng đợi.
func (Args) Kind() string { return "send_email" }

// InsertOpts giới hạn số lần thử, vì mã trong email chỉ dùng được vài phút.
func (Args) InsertOpts() river.InsertOpts { return river.InsertOpts{MaxAttempts: 5} }

// Worker gửi các email trong hàng đợi.
type Worker struct {
	river.WorkerDefaults[Args]
	client *gomail.Client
	from   string
}

// NewWorker tạo worker gửi email. Có tên đăng nhập thì bắt buộc mã hóa TLS.
func NewWorker(cfg Config) (*Worker, error) {
	opts := []gomail.Option{gomail.WithPort(cfg.Port), gomail.WithTLSPolicy(gomail.NoTLS)}
	if cfg.Username != "" {
		opts = []gomail.Option{
			gomail.WithPort(cfg.Port), gomail.WithTLSPolicy(gomail.TLSMandatory),
			gomail.WithSMTPAuth(gomail.SMTPAuthAutoDiscover),
			gomail.WithUsername(cfg.Username), gomail.WithPassword(cfg.Password),
		}
	}
	client, err := gomail.NewClient(cfg.Host, opts...)
	if err != nil {
		return nil, fmt.Errorf("create smtp client: %w", err)
	}
	return &Worker{client: client, from: cfg.From}, nil
}

// Work gửi một email. Lỗi thì River thử lại.
func (w *Worker) Work(ctx context.Context, job *river.Job[Args]) error {
	msg := gomail.NewMsg()
	if err := msg.From(w.from); err != nil {
		return fmt.Errorf("set sender: %w", err)
	}
	if err := msg.To(job.Args.To); err != nil {
		return river.JobCancel(fmt.Errorf("set recipient: %w", err))
	}
	msg.Subject(job.Args.Subject)
	msg.SetBodyString(gomail.TypeTextPlain, job.Args.Body)
	if err := w.client.DialAndSendWithContext(ctx, msg); err != nil {
		return fmt.Errorf("send email: %w", err)
	}
	return nil
}
