"use client";
import { useEffect, useState } from "react";
import { Listen } from "../../study/sound";
import type { Line } from "./study";

const layers = [["pinyin", "Pinyin"], ["vi", "Nghĩa"]] as const;
const key = "langloop.dialogue";

/** Hội thoại của bài khóa. Người học tự bật tắt pinyin và nghĩa, lựa chọn được nhớ trên máy này. */
export function Dialogue({ lines }: { lines: Line[] }) {
  const [shown, setShown] = useState<Record<string, boolean>>({ pinyin: true, vi: true });
  useEffect(() => { try { setShown((s) => ({ ...s, ...JSON.parse(localStorage.getItem(key) ?? "{}") })); } catch { /* dùng mặc định */ } }, []);
  const toggle = (layer: string) => {
    const next = { ...shown, [layer]: !shown[layer] };
    setShown(next);
    try { localStorage.setItem(key, JSON.stringify(next)); } catch { /* chỉ áp dụng cho lần này */ }
  };
  const speakers = [...new Set(lines.map((l) => l.speaker))];
  return (
    <>
      <div className="toggles" role="group" aria-label="Phần hiện kèm chữ Hán">
        {layers.map(([layer, name]) => <button key={layer} type="button" className="toggle" aria-pressed={shown[layer]} onClick={() => toggle(layer)}>{name}</button>)}
      </div>
      {lines.every((l) => !l.audio) && <p className="muted">Chưa có bản thu, bạn đọc tạm lời thoại.</p>}
      <ol className="dialogue">
        {lines.map((l, i) => (
          <li key={i} data-side={speakers.indexOf(l.speaker) % 2 ? "right" : "left"}>
            <small lang="zh-Hans">{l.speaker}</small>
            <div className="bubble">
              <p className="sentence" lang="zh-Hans">{l.text}</p>
              {shown.pinyin && <p lang="zh-Latn-pinyin">{l.pinyin}</p>}
              {shown.vi && <p className="muted">{l.vi}</p>}
              <Listen src={l.audio} label={`Nghe câu ${i + 1}`} />
            </div>
          </li>
        ))}
      </ol>
    </>
  );
}
