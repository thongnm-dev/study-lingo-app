import { beforeEach, describe, expect, it } from "vitest";
import { ApiError } from "../account/api";
import { enqueue, flush, pending, resumeFrom, type Draft } from "./store";
import type { Attempt } from "./types";

const items = new Map<string, string>();
const storage = { getItem: (k: string) => items.get(k) ?? null, setItem: (k: string, v: string) => void items.set(k, v), removeItem: (k: string) => void items.delete(k) };
const attempt = (id: string): Attempt => ({ id, unitId: "u", startedAt: "", completedAt: "", activeSeconds: 0, answers: [] });
const ids = () => pending("an", storage).map((o) => o.attempt.id);
beforeEach(() => { items.clear(); for (const id of ["1", "2", "3"]) enqueue("an", { lang: "en", attempt: attempt(id) }, storage); });

describe("hàng đợi gửi bài", () => {
  it("gửi theo thứ tự rồi xóa", async () => {
    const sent: string[] = [];
    await flush("an", async (_, a) => { sent.push(a.id); }, storage);
    expect(sent).toEqual(["1", "2", "3"]);
    expect(ids()).toEqual([]);
  });
  it.each([0, 401, 429, 503])("lỗi %i thì dừng và giữ lại", async (status) => {
    await flush("an", async (_, a) => { if (a.id === "2") throw new ApiError(status, ""); }, storage);
    expect(ids()).toEqual(["2", "3"]);
  });
  it.each([400, 404, 409])("lỗi %i thì bỏ lượt đó, gửi tiếp lượt sau", async (status) => {
    await flush("an", async (_, a) => { if (a.id === "2") throw new ApiError(status, ""); }, storage);
    expect(ids()).toEqual([]);
  });
  it("ngôn ngữ đang ẩn thì giữ lượt đó, gửi tiếp lượt sau", async () => {
    await flush("an", async (_, a) => { if (a.id === "2") throw new ApiError(403, ""); }, storage);
    expect(ids()).toEqual(["2"]);
  });
  it("bài thêm trong lúc đang gửi không bị mất", async () => {
    await flush("an", async (_, a) => { if (a.id === "1") enqueue("an", { lang: "ja", attempt: attempt("4") }, storage); }, storage);
    expect(ids()).toEqual(["4"]);
  });
  it("mỗi tài khoản một hàng đợi", () => expect(pending("binh", storage)).toEqual([]));
});

describe("học tiếp", () => {
  const at = (hour: number) => `2026-12-24T0${hour}:00:00Z`;
  const draft = (step: string, hour: number): Draft => ({ savedAt: at(hour), position: { step, startedAt: at(0), activeSeconds: 0, answers: {} } });
  const server = (d: Draft | null, finishedAt: string | null = null) => ({ position: d?.position ?? null, savedAt: d?.savedAt ?? null, finishedAt });
  it("lấy chỗ mới hơn", () => {
    expect(resumeFrom(draft("web", 2), server(draft("app", 1)))?.position.step).toBe("web");
    expect(resumeFrom(draft("web", 1), server(draft("app", 2)))?.position.step).toBe("app");
  });
  it("bỏ chỗ cũ hơn lượt đã nộp", () => {
    expect(resumeFrom(draft("web", 1), server(null, at(2)))).toBeNull();
    expect(resumeFrom(draft("web", 3), server(null, at(2)))?.position.step).toBe("web");
  });
});
