"use client";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { Suspense, useState } from "react";
import { api } from "../../../account/api";
import { landing } from "../../../account/paths";
import { AccountPage, Field, FormError, PasswordField, useAction } from "../../../account/form";

function Login() {
  const router = useRouter();
  const next = useSearchParams().get("next");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const { busy, error, onSubmit } = useAction();
  const login = async () => {
    await api.login(email, password);
    router.replace(landing(next, (await api.enrollments()).length));
  };
  return (
    <AccountPage title="Chào bạn trở lại!">
      <form onSubmit={onSubmit(login)}>
        <Field label="Email" type="email" autoComplete="username" value={email} onChange={setEmail} error={error?.fields.email} />
        <PasswordField label="Mật khẩu" autoComplete="current-password" value={password} onChange={setPassword} error={error?.fields.password} />
        <p><Link href="/reset-password">Quên mật khẩu?</Link></p>
        <FormError error={error} />
        <button className="button wide-button" disabled={busy}>{busy ? "Đang đăng nhập…" : "Đăng nhập"}</button>
      </form>
      <p>Chưa có tài khoản? <Link href="/register">Đăng ký</Link></p>
    </AccountPage>
  );
}

export default function Page() {
  return <Suspense><Login /></Suspense>;
}
