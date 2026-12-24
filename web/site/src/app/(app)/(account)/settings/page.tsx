"use client";
import { ChevronRight } from "lucide-react";
import Link from "next/link";
import { useState } from "react";
import type { Settings } from "../../../../account/api";
import { FormError, useAction } from "../../../../account/form";
import { deviceTimezone } from "../../../../account/paths";
import { useSession } from "../../../../account/session";
import { languages, langs, type Lang } from "../../../../centers/languages";
import { Mascot } from "../../../../ui/state";

const themes = [["system", "Theo thiết bị"], ["light", "Sáng"], ["dark", "Tối"]] as const;
const sizes = [["medium", "Vừa"], ["large", "Lớn"], ["xlarge", "Rất lớn"]] as const;

/** GL-05. Đổi là lưu ngay. Lưu lỗi thì ô chọn giữ giá trị cũ và báo lỗi. */
export default function SettingsPage() {
  const { user, allEnrollments, updateMe, saveEnrollment, logout } = useSession();
  const { busy, error, run } = useAction();
  const [confirming, setConfirming] = useState<Lang | null>(null);
  const zone = deviceTimezone();
  const set = (settings: Partial<Settings>) => void run(() => updateMe({ settings }));
  const mine = langs.flatMap((lang) => allEnrollments.find((e) => e.lang === lang) ?? []);
  return (
    <>
      <title>Cài đặt | LangLoop</title>
      <h1>Cài đặt</h1>
      <FormError error={error} />
      <div className="columns">
        <section className="card">
          <h2>Tài khoản</h2>
          <ul className="rows">
            <li><Link href="/settings/account" className="row"><span><b>Mật khẩu và thiết bị</b><small className="muted">{user.email}</small></span><ChevronRight aria-hidden /></Link></li>
            <li className="row"><span><b>Múi giờ</b><small className="muted">{user.timezone}, dùng để tính ngày học</small></span>
              {zone !== user.timezone && <button type="button" className="button secondary small" disabled={busy} onClick={() => void run(() => updateMe({ timezone: zone }))}>Đổi sang {zone}</button>}</li>
          </ul>
        </section>
        <section className="card">
          <h2>Hiển thị</h2>
          <label className="row"><b>Giao diện</b>
            <select value={user.settings.theme} disabled={busy} onChange={(e) => set({ theme: e.target.value as Settings["theme"] })}>{themes.map(([v, name]) => <option key={v} value={v}>{name}</option>)}</select></label>
          <label className="row"><b>Cỡ chữ</b>
            <select value={user.settings.textSize} disabled={busy} onChange={(e) => set({ textSize: e.target.value as Settings["textSize"] })}>{sizes.map(([v, name]) => <option key={v} value={v}>{name}</option>)}</select></label>
          <label className="row"><b>Giảm chuyển động</b>
            <input type="checkbox" role="switch" className="switch" checked={user.settings.reduceMotion} disabled={busy} onChange={(e) => set({ reduceMotion: e.target.checked })} /></label>
        </section>
        <section className="card">
          <h2>Học tập</h2>
          <label className="row"><span><b>Hiệu ứng âm thanh</b><small className="muted">Tiếng báo khi trả lời đúng hoặc sai</small></span>
            <input type="checkbox" role="switch" className="switch" checked={user.settings.soundEffects} disabled={busy} onChange={(e) => set({ soundEffects: e.target.checked })} /></label>
          <label className="row"><span><b>Tự phát âm thanh</b><small className="muted">Phát bản thu ngay khi mở từ mới hoặc câu nghe</small></span>
            <input type="checkbox" role="switch" className="switch" checked={user.settings.autoplayAudio} disabled={busy} onChange={(e) => set({ autoplayAudio: e.target.checked })} /></label>
        </section>
        <section className="card">
          <h2>Ngôn ngữ của tôi</h2>
          <ul className="rows">
            {mine.map((e) => (
              <li key={e.lang} className="row" data-center={e.lang}>
                <span className="nav-mascot"><Mascot lang={e.lang} size={40} /></span>
                <span><b>{languages[e.lang].name}</b><small className="muted">{e.hidden ? "Đang ẩn, mục tiêu vẫn được giữ" : `Cấp ${e.level}, ${e.dailyMinutes} phút mỗi ngày`}</small></span>
                {e.hidden
                  ? <button type="button" className="button secondary small" disabled={busy} onClick={() => void run(() => saveEnrollment(e.lang, { hidden: false }))}>Hiện lại</button>
                  : <button type="button" className="button secondary small" disabled={busy} aria-label={`Ẩn ${languages[e.lang].name}`} onClick={() => setConfirming(e.lang)}>Ẩn</button>}
                {confirming === e.lang && (
                  <div className="confirm" role="group" aria-label="Xác nhận ẩn">
                    <p>{languages[e.lang].name} sẽ không hiện ở Tổng quan. Tiến độ và mục tiêu vẫn được giữ.</p>
                    <button type="button" className="button small" disabled={busy} autoFocus onClick={() => void run(async () => { await saveEnrollment(e.lang, { hidden: true }); setConfirming(null); })}>Ẩn {languages[e.lang].name}</button>
                    <button type="button" className="button secondary small" onClick={() => setConfirming(null)}>Giữ lại</button>
                  </div>
                )}
              </li>
            ))}
            {mine.length < 3 && <li><Link href="/languages/add" className="row"><span><b>Thêm ngôn ngữ</b></span><ChevronRight aria-hidden /></Link></li>}
          </ul>
        </section>
      </div>
      <button type="button" className="button secondary logout" disabled={busy} onClick={() => void run(logout)}>Đăng xuất</button>
    </>
  );
}
