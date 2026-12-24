"use client";
import Link from "next/link";
import { useState } from "react";
import { api } from "../../../account/api";
import { AccountPage, CodeStep, Field, FormError, PasswordField, useAction } from "../../../account/form";

type Step = { name: "email" } | { name: "code"; token: string } | { name: "password"; resetToken: string } | { name: "done" };

export default function ResetPassword() {
  const [step, setStep] = useState<Step>({ name: "email" });
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const { busy, error, onSubmit } = useAction();

  const sendCode = async () => setStep({ name: "code", token: (await api.forgotPassword(email)).verificationToken });

  switch (step.name) {
    case "email":
      return (
        <AccountPage title="Đặt lại mật khẩu">
          <form onSubmit={onSubmit(sendCode)}>
            <Field label="Email" type="email" autoComplete="username" value={email} onChange={setEmail} error={error?.fields.email} />
            <FormError error={error} />
            <button className="button wide-button" disabled={busy}>{busy ? "Đang gửi…" : "Gửi mã"}</button>
          </form>
          <p><Link href="/login">Quay lại đăng nhập</Link></p>
        </AccountPage>
      );
    case "code":
      return (
        <AccountPage title="Nhập mã xác nhận">
          <CodeStep resend={sendCode} onBack={() => setStep({ name: "email" })}
            verify={async (code) => setStep({ name: "password", resetToken: (await api.verifyResetCode(step.token, code)).resetToken })}>
            Nếu <b>{email}</b> có tài khoản, bạn sẽ nhận được thư chứa mã 6 số.
          </CodeStep>
        </AccountPage>
      );
    case "password":
      return (
        <AccountPage title="Mật khẩu mới">
          <form onSubmit={onSubmit(async () => { await api.resetPassword(step.resetToken, password); setStep({ name: "done" }); })}>
            <PasswordField label="Mật khẩu mới (ít nhất 8 ký tự)" autoComplete="new-password" minLength={8} maxLength={128} value={password} onChange={setPassword} error={error?.fields.password} />
            <FormError error={error} />
            <button className="button wide-button" disabled={busy}>{busy ? "Đang lưu…" : "Lưu mật khẩu"}</button>
          </form>
        </AccountPage>
      );
    case "done":
      return (
        <AccountPage title="Đã đổi mật khẩu">
          <p>Mọi thiết bị đã được đăng xuất. Bạn đăng nhập lại bằng mật khẩu mới nhé.</p>
          <p><Link href="/login">Đăng nhập</Link></p>
        </AccountPage>
      );
  }
}
