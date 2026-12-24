"use client";
import { Volume2 } from "lucide-react";
import { useEffect } from "react";
import { useSession } from "../account/session";

let playing: HTMLAudioElement | null = null;
function play(src: string) {
  playing?.pause();
  playing = new Audio(`/v1/media/${src}`);
  // Trình duyệt chặn tự phát hoặc mất mạng: người học vẫn bấm được nút nghe và đọc được chữ.
  playing.play().catch(() => {});
}
export const stopSound = () => { playing?.pause(); playing = null; };

/** Nút nghe. auto là tự phát khi thẻ hiện ra, theo cài đặt của người dùng. Chưa có bản thu thì không hiện nút. */
export function Listen({ src, auto, label = "Nghe", big }: { src: string; auto?: boolean; label?: string; big?: boolean }) {
  const { autoplayAudio } = useSession().user.settings;
  useEffect(() => {
    if (auto && autoplayAudio && src) play(src);
    return stopSound;
  }, [src]);
  if (!src) return null;
  return (
    <button type="button" className={big ? "button secondary" : "icon-button listen"} aria-label={big ? undefined : label} onClick={() => play(src)}>
      <Volume2 aria-hidden />{big && label}
    </button>
  );
}

let context: AudioContext | null = null;
/** Tiếng báo ngắn: hai nốt đi lên khi đúng, một nốt trầm khi sai. */
export function chime(correct: boolean) {
  try {
    context ??= new AudioContext();
    const now = context.currentTime;
    (correct ? [660, 880] : [220]).forEach((hz, i) => {
      const tone = context!.createOscillator(), volume = context!.createGain(), start = now + i * 0.09;
      tone.frequency.value = hz;
      volume.gain.setValueAtTime(0.12, start);
      volume.gain.exponentialRampToValueAtTime(0.001, start + 0.18);
      tone.connect(volume).connect(context!.destination);
      tone.start(start);
      tone.stop(start + 0.18);
    });
  } catch { /* thiết bị không có âm thanh: đã có chữ Đúng và Chưa đúng */ }
}
