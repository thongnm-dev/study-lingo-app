"use client";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { api } from "../../account/api";
import { AccountPage, CodeStep, Field, FormError, PasswordField, useAction } from "../../account/form";

export default function Register() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [ageConfirmed, setAgeConfirmed] = useState(false);
  const [acceptTerms, setAcceptTerms] = useState(false);
  const [token, setToken] = useState("");
  const { busy, error, onSubmit } = useAction();

  const sendCode = async () => {
    const challenge = await api.register({ email, password, ageConfirmed, acceptTerms });
    setToken(challenge.verificationToken);
  };
  const verify = async (code: string) => {
    await api.verifyEmail(token, code);
    router.replace("/");
  };

  if (token) {
    return (
      <AccountPage title="Xác minh email">
        <CodeStep verify={verify} resend={sendCode} onBack={() => setToken("")}>Nhập mã 6 số đã gửi tới <b>{email}</b>.</CodeStep>
      </AccountPage>
    );
  }
  return (
    <AccountPage title="Tạo tài khoản">
      <form onSubmit={onSubmit(sendCode)}>
        <Field label="Email" type="email" autoComplete="username" value={email} onChange={setEmail} error={error?.fields.email} />
        <PasswordField label="Mật khẩu (ít nhất 8 ký tự)" autoComplete="new-password" minLength={8} maxLength={128} value={password} onChange={setPassword} error={error?.fields.password} />
        <label className="check"><input type="checkbox" required checked={ageConfirmed} onChange={(e) => setAgeConfirmed(e.target.checked)} /> Tôi đủ 16 tuổi</label>
        <label className="check"><input type="checkbox" required checked={acceptTerms} onChange={(e) => setAcceptTerms(e.target.checked)} /> Tôi đồng ý Điều khoản và Chính sách quyền riêng tư</label>
        <FormError error={error} />
        <button className="primary" disabled={busy}>{busy ? "Đang gửi mã…" : "Tạo tài khoản"}</button>
      </form>
      <p>Đã có tài khoản? <Link href="/login">Đăng nhập</Link></p>
    </AccountPage>
  );
}
