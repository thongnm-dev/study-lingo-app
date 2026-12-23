"use client";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { api } from "../../account/api";
import { AccountPage, Field, FormError, PasswordField, useAction } from "../../account/form";

export default function Login() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const { busy, error, onSubmit } = useAction();
  const login = async () => {
    await api.login(email, password);
    router.replace("/");
  };
  return (
    <AccountPage title="Chào bạn trở lại!">
      <form onSubmit={onSubmit(login)}>
        <Field label="Email" type="email" autoComplete="username" value={email} onChange={setEmail} error={error?.fields.email} />
        <PasswordField label="Mật khẩu" autoComplete="current-password" value={password} onChange={setPassword} error={error?.fields.password} />
        <p><Link href="/reset-password">Quên mật khẩu?</Link></p>
        <FormError error={error} />
        <button className="primary" disabled={busy}>{busy ? "Đang đăng nhập…" : "Đăng nhập"}</button>
      </form>
      <p>Chưa có tài khoản? <Link href="/register">Đăng ký</Link></p>
    </AccountPage>
  );
}
