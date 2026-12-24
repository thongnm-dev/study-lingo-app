"use client";
import { useEffect, useState, type ReactNode } from "react";

const key = "langloop.furigana";

/** Công tắc furigana áp dụng ngay cho mọi câu bên trong và nhớ trên máy này. */
export function Furigana({ children }: { children: (toggle: ReactNode) => ReactNode }) {
  const [on, setOn] = useState(true);
  useEffect(() => { try { setOn(localStorage.getItem(key) !== "off"); } catch { /* trình duyệt chặn lưu trữ: dùng mặc định */ } }, []);
  const toggle = (next: boolean) => {
    setOn(next);
    try { localStorage.setItem(key, next ? "on" : "off"); } catch { /* chỉ áp dụng cho lần này */ }
  };
  return (
    <div data-furigana={on ? "on" : "off"}>
      {children(<label className="tool"><input type="checkbox" role="switch" className="switch" checked={on} onChange={(e) => toggle(e.target.checked)} />Furigana</label>)}
    </div>
  );
}
