"use client";
import { ChevronRight } from "lucide-react";
import Link from "next/link";
import { useState } from "react";
import { Field, FormError, useAction } from "../../../../account/form";
import { useSession } from "../../../../account/session";
import { languages } from "../../../../centers/languages";
import { initial } from "../../../../shell/nav";
import { Mascot } from "../../../../ui/state";

export default function Profile() {
  const { user, enrollments, updateMe } = useSession();
  const [name, setName] = useState(user.displayName);
  const [saved, setSaved] = useState(false);
  const { busy, error, onSubmit } = useAction();
  const save = async () => {
    await updateMe({ displayName: name });
    setName(name.trim());
    setSaved(true);
  };
  return (
    <>
      <title>Hồ sơ | LangLoop</title>
      <h1>Hồ sơ</h1>
      <div className="columns">
        <section className="card">
          <div className="person"><span className="avatar large" aria-hidden>{initial(user.displayName)}</span><div><h2>{user.displayName}</h2><p className="muted">{user.email}</p></div></div>
          <form onSubmit={onSubmit(save)}>
            <Field label="Tên hiển thị" autoComplete="name" maxLength={50} value={name} onChange={(v) => { setName(v); setSaved(false); }} error={error?.fields.displayName} />
            <FormError error={error} />
            <button className="button" disabled={busy || name.trim() === "" || name.trim() === user.displayName}>{busy ? "Đang lưu…" : "Lưu tên"}</button>
            {saved && <p role="status" className="saved">Đã lưu tên mới.</p>}
          </form>
        </section>
        <section className="card">
          <h2>Ngôn ngữ</h2>
          <ul className="rows">
            {enrollments.map((e) => (
              <li key={e.lang} data-center={e.lang}>
                <Link href={`/languages/${e.lang}/goal`} className="row">
                  <span className="nav-mascot"><Mascot lang={e.lang} size={40} /></span>
                  <span><b>{languages[e.lang].name}</b><small className="muted">Cấp {e.level}, {e.dailyMinutes} phút mỗi ngày</small></span><ChevronRight aria-hidden />
                </Link>
              </li>
            ))}
            {enrollments.length < 3 && <li><Link href="/languages/add" className="row"><span><b>Thêm ngôn ngữ</b></span><ChevronRight aria-hidden /></Link></li>}
            <li><Link href="/settings" className="row"><span><b>Cài đặt</b><small className="muted">Mật khẩu, thiết bị, giao diện</small></span><ChevronRight aria-hidden /></Link></li>
          </ul>
        </section>
      </div>
    </>
  );
}
