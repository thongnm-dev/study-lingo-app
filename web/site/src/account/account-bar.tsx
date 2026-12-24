"use client";
import Link from "next/link";
import { useEffect, useState } from "react";
import { api, type User } from "./api";
import { FormError, useAction } from "./form";

/** Cho biết ai đang đăng nhập, để thử phiên trên Web. */
export function AccountBar() {
  const [user, setUser] = useState<User | null>();
  const { busy, error, run } = useAction();
  useEffect(() => { void run(async () => setUser(await api.me())); }, []);
  return (
    <div className="account-bar">
      {user === null && <><Link href="/login">Đăng nhập</Link><Link href="/register">Đăng ký</Link></>}
      {user && (
        <>
          <span>Xin chào, <b>{user.displayName}</b></span>
          <button type="button" className="link" disabled={busy} onClick={() => void run(async () => { await api.logout(); setUser(null); })}>Đăng xuất</button>
        </>
      )}
      <FormError error={error} />
    </div>
  );
}
