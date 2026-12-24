import { ApiError, call } from "../account/api";
import type { Lang } from "../centers/languages";
import type { Attempt, Outgoing, Position } from "./types";

/** Bài học lưu ở trình duyệt trước rồi mới gửi đi, nên mất mạng không làm mất bài. */
type Storage = Pick<globalThis.Storage, "getItem" | "setItem" | "removeItem">;
export interface Draft { position: Position; savedAt: string }

const draftKey = (user: string, unit: string) => `langloop.lesson.${user}.${unit}`;
const outboxKey = (user: string) => `langloop.outbox.${user}`;

function read<T>(storage: Storage, key: string): T | null {
  try { return JSON.parse(storage.getItem(key) ?? "null") as T | null; } catch { return null; }
}
/** Trả false nếu trình duyệt chặn hoặc hết chỗ lưu. */
function write(storage: Storage, key: string, value: unknown): boolean {
  try { storage.setItem(key, JSON.stringify(value)); return true; } catch { return false; }
}

export const saveDraft = (user: string, unit: string, draft: Draft, storage: Storage = localStorage) => write(storage, draftKey(user, unit), draft);
export const clearDraft = (user: string, unit: string, storage: Storage = localStorage) => {
  try { storage.removeItem(draftKey(user, unit)); } catch { /* không xóa được thì lần sau bị loại vì cũ hơn lượt đã nộp */ }
};

/** Chọn chỗ học mới hơn giữa máy này và máy chủ. Chỗ cũ hơn lượt đã nộp thì bỏ. */
export function resumeFrom(local: Draft | null, server: { position: Position | null; savedAt: string | null; finishedAt: string | null }): Draft | null {
  const remote = server.position && server.savedAt ? { position: server.position, savedAt: server.savedAt } : null;
  const newest = [local, remote].filter((d) => d !== null).sort((a, b) => Date.parse(b.savedAt) - Date.parse(a.savedAt))[0] ?? null;
  return newest && server.finishedAt && Date.parse(newest.savedAt) <= Date.parse(server.finishedAt) ? null : newest;
}
export const loadDraft = (user: string, unit: string, storage: Storage = localStorage) => read<Draft>(storage, draftKey(user, unit));

export const pending = (user: string, storage: Storage = localStorage) => read<Outgoing[]>(storage, outboxKey(user)) ?? [];
export const enqueue = (user: string, item: Outgoing, storage: Storage = localStorage) => write(storage, outboxKey(user), [...pending(user, storage), item]);

type Send = (lang: Lang, attempt: Attempt) => Promise<unknown>;
export const sendAttempt: Send = (lang, attempt) => call("POST", `/${lang}/attempts`, attempt);

/** Máy chủ sẽ từ chối mãi: bài đã gỡ, sai định dạng hoặc trùng mã. Giữ lại chỉ làm kẹt các lượt sau. */
const hopeless = (e: unknown) => e instanceof ApiError && [400, 404, 409].includes(e.status);
/** Lượt này chưa gửi được nhưng không cản lượt của ngôn ngữ khác, ví dụ ngôn ngữ đang ẩn. */
const skippable = (e: unknown) => e instanceof ApiError && e.status === 403;

let running: Promise<void> | null = null;
/** Gửi các lượt đang chờ theo thứ tự làm bài. Mã lượt không đổi nên gửi trùng vẫn an toàn. */
export function flush(user: string, send: Send = sendAttempt, storage: Storage = localStorage): Promise<void> {
  running ??= (async () => {
    for (const { lang, attempt } of pending(user, storage)) {
      try {
        await send(lang, attempt);
      } catch (e) {
        if (skippable(e)) continue;
        if (!hopeless(e)) return;
      }
      write(storage, outboxKey(user), pending(user, storage).filter((o) => o.attempt.id !== attempt.id));
    }
  })().finally(() => { running = null; });
  return running;
}
