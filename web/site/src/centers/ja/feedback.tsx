"use client";
import { Check, X } from "lucide-react";
import { useState } from "react";
import type { Stroke } from "@langloop/stroke-core";
import type { Result } from "@langloop/stroke-ja";
import { feedback } from "./script";
import { Drawing } from "./strokes";

/** JA-15. Chữ của người học cạnh chữ mẫu, bốn tiêu chí và một lời khuyên. */
export function WritingResult({ symbol, written, template, result }: { symbol: string; written: Stroke[]; template: Stroke[]; result: Result }) {
  const [overlay, setOverlay] = useState(false);
  const { criteria, advice, stroke } = feedback(result, written, template);
  return (
    <div className="writing-result" role="status">
      <p className="verdict" data-ok={result.accepted}>{result.accepted ? <Check aria-hidden /> : <X aria-hidden />}{result.accepted ? "Viết đúng rồi!" : "Chưa đúng, thử lại nhé"}</p>
      <div className="compare">
        <figure><Drawing label={`Chữ ${symbol} bạn viết`} strokes={written} model={overlay ? template : undefined} /><figcaption>Chữ của bạn</figcaption></figure>
        <figure><Drawing label={`Chữ mẫu ${symbol}`} strokes={template} focus={stroke} /><figcaption>{stroke === null ? "Chữ mẫu" : `Chữ mẫu, xem nét ${stroke + 1}`}</figcaption></figure>
      </div>
      <button type="button" className="toggle" aria-pressed={overlay} onClick={() => setOverlay(!overlay)}>Chồng hai chữ lên nhau</button>
      <dl className="criteria">
        {criteria.map((c) => <div key={c.name} data-ok={c.ok}><dt>{c.name}</dt><dd>{c.ok ? <Check size={18} aria-hidden /> : <X size={18} aria-hidden />}{c.text}</dd></div>)}
      </dl>
      {advice && <p>{advice}</p>}
    </div>
  );
}
