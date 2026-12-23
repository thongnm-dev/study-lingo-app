"use client";
import { ArrowLeft, Monitor, Smartphone } from "lucide-react";
import Link from "next/link";
import { useEffect, useState } from "react";
import { api, type Device } from "../../../../../account/api";
import { Field, FormError, PasswordField, useAction } from "../../../../../account/form";
import { useSession } from "../../../../../account/session";

export default function AccountSettings() {
  const { user } = useSession();
  // Đổi mật khẩu đăng xuất thiết bị khác, nên danh sách cần tải lại.
  const [round, setRound] = useState(0);
  return (
    <>
      <title>Mật khẩu và thiết bị | LangLoop</title>
      <Link href="/settings" className="back"><ArrowLeft size={18} aria-hidden />Cài đặt</Link>
      <h1>Mật khẩu và thiết bị</h1>
      <div className="columns">
        <PasswordCard email={user.email} onChanged={() => setRound(round + 1)} />
        <Devices key={round} timezone={user.timezone} />
      </div>
    </>
  );
}

function PasswordCard({ email, onChanged }: { email: string; onChanged: () => void }) {
  const [current, setCurrent] = useState("");
  const [next, setNext] = useState("");
  const [saved, setSaved] = useState(false);
  const { busy, error, onSubmit } = useAction();
  const save = async () => {
    setSaved(false);
    await api.changePassword(current, next);
    setCurrent("");
    setNext("");
    setSaved(true);
    onChanged();
  };
  return (
    <section className="card">
      <h2>Đổi mật khẩu</h2>
      <form onSubmit={onSubmit(save)}>
        <Field label="Email" type="email" autoComplete="username" value={email} readOnly onChange={() => {}} />
        <PasswordField label="Mật khẩu hiện tại" autoComplete="current-password" maxLength={128} value={current} onChange={setCurrent} error={error?.fields.currentPassword} />
        <PasswordField label="Mật khẩu mới (ít nhất 8 ký tự)" autoComplete="new-password" minLength={8} maxLength={128} value={next} onChange={setNext} error={error?.fields.password} />
        <FormError error={error} />
        <button className="button" disabled={busy}>{busy ? "Đang lưu…" : "Đổi mật khẩu"}</button>
        {saved && <p role="status" className="saved">Đã đổi mật khẩu. Các thiết bị khác đã được đăng xuất.</p>}
      </form>
    </section>
  );
}

const platforms = { web: "Trình duyệt Web", ios: "App trên iPhone, iPad", android: "App trên Android" };

function Devices({ timezone }: { timezone: string }) {
  const [devices, setDevices] = useState<Device[] | null>(null);
  const { busy, error, run } = useAction();
  const load = async () => setDevices(await api.devices());
  useEffect(() => { void run(load); }, []);
  const day = (iso: string) => new Date(iso).toLocaleDateString("vi-VN", { timeZone: timezone });
  return (
    <section className="card">
      <h2>Thiết bị đang đăng nhập</h2>
      <ul className="rows">
        {devices?.map((d) => (
          <li key={d.id} className="row">
            {d.platform === "web" ? <Monitor aria-hidden /> : <Smartphone aria-hidden />}
            <span><b>{platforms[d.platform]}</b><small className="muted">{d.current ? "Thiết bị này" : `Đăng nhập ngày ${day(d.createdAt)}, dùng gần nhất ngày ${day(d.lastSeenAt)}`}</small></span>
            {!d.current && <button type="button" className="button secondary small" disabled={busy} onClick={() => void run(async () => { await api.revokeDevice(d.id); await load(); })}>Đăng xuất</button>}
          </li>
        ))}
      </ul>
      {!devices && !error && <p className="loading" role="status">Đang tải…</p>}
      <FormError error={error} />
      {!devices && error && <button type="button" className="button secondary" onClick={() => void run(load)}>Thử lại</button>}
    </section>
  );
}
