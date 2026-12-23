"use client";
import { useEffect, useId, useState, type FormEvent, type InputHTMLAttributes, type ReactNode } from "react";
import { ApiError } from "./api";

/** Chạy lệnh gọi API, giữ trạng thái đang gửi và lỗi. */
export function useAction() {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<ApiError | null>(null);
  const run = async (action: () => Promise<void>) => {
    if (busy) return;
    setBusy(true);
    setError(null);
    try {
      await action();
    } catch (e) {
      setError(e instanceof ApiError ? e : new ApiError(0, "Có lỗi xảy ra. Bạn thử lại nhé."));
    } finally {
      setBusy(false);
    }
  };
  const onSubmit = (action: () => Promise<void>) => (event: FormEvent) => {
    event.preventDefault();
    void run(action);
  };
  return { busy, error, run, onSubmit };
}

export function AccountPage({ title, children }: { title: string; children: ReactNode }) {
  return <main className="account"><h1>{title}</h1>{children}</main>;
}

/** Lỗi chung của biểu mẫu. Lỗi thuộc về một ô thì hiện ngay dưới ô đó. */
export function FormError({ error }: { error: ApiError | null }) {
  return <p role="alert" className="error">{error && Object.keys(error.fields).length === 0 ? error.message : ""}</p>;
}

type FieldProps = Omit<InputHTMLAttributes<HTMLInputElement>, "onChange"> & { label: string; error?: string; onChange: (value: string) => void };

export function Field({ label, error, onChange, ...input }: FieldProps) {
  const id = useId();
  return (
    <div className="field">
      <label htmlFor={id}>{label}</label>
      <input id={id} required aria-invalid={!!error} aria-describedby={`${id}-error`} onChange={(e) => onChange(e.target.value)} {...input} />
      <p id={`${id}-error`} className="error">{error}</p>
    </div>
  );
}

export function PasswordField(props: FieldProps) {
  const [shown, setShown] = useState(false);
  return (
    <div className="password">
      <Field {...props} type={shown ? "text" : "password"} />
      <button type="button" className="link" onClick={() => setShown(!shown)}>{shown ? "Ẩn" : "Hiện"} mật khẩu</button>
    </div>
  );
}

/** Ô nhập mã 6 số. Dán hoặc gõ đủ 6 số thì gọi onComplete. */
function CodeField({ busy, onComplete }: { busy: boolean; onComplete: (code: string) => void }) {
  const [code, setCode] = useState("");
  return (
    <Field label="Mã 6 số" className="code" value={code} readOnly={busy} autoFocus inputMode="numeric" autoComplete="one-time-code"
      onChange={(value) => {
        const digits = value.replace(/\D/g, "").slice(0, 6);
        setCode(digits);
        if (digits.length === 6 && digits !== code) onComplete(digits);
      }} />
  );
}

interface CodeStepProps { children: ReactNode; verify: (code: string) => Promise<void>; resend: () => Promise<void>; onBack: () => void }

const resendAfter = 45;

/** Nút gửi lại mã, khóa trong lúc chờ để không gửi dồn dập. */
function ResendButton({ busy, onClick }: { busy: boolean; onClick: () => void }) {
  const [left, setLeft] = useState(resendAfter);
  useEffect(() => {
    const until = Date.now() + resendAfter * 1000;
    const timer = setInterval(() => setLeft(Math.max(0, Math.ceil((until - Date.now()) / 1000))), 500);
    return () => clearInterval(timer);
  }, []);
  return (
    <button type="button" className="link" disabled={busy || left > 0} onClick={onClick}>
      {left > 0 ? `Gửi lại mã sau 00:${String(left).padStart(2, "0")}` : "Gửi lại mã"}
    </button>
  );
}

/** Bước nhập mã đã gửi qua email, dùng cho đăng ký và đặt lại mật khẩu. */
export function CodeStep({ children, verify, resend, onBack }: CodeStepProps) {
  const [sent, setSent] = useState(0);
  const { busy, error, run } = useAction();
  return (
    <>
      <p>{children}</p>
      <CodeField key={sent} busy={busy} onComplete={(code) => void run(() => verify(code))} />
      <FormError error={error} />
      <p className="actions">
        <ResendButton key={sent} busy={busy} onClick={() => void run(async () => { await resend(); setSent(sent + 1); })} />
        <button type="button" className="link" disabled={busy} onClick={onBack}>Đổi email</button>
      </p>
      {sent > 0 && <p role="status">Đã gửi mã mới.</p>}
    </>
  );
}
