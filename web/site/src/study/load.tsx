"use client";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState, type ReactNode } from "react";
import { ApiError, call } from "../account/api";
import { useSession } from "../account/session";
import type { Lang } from "../centers/languages";
import { Empty, ErrorCard } from "../ui/state";
import { flush, pending } from "./store";

/** Tải một đường dẫn của trung tâm. Gửi các lượt đang chờ trước, để tiến độ vừa học hiện đúng. */
export function useStudy<T>(lang: Lang, path: string) {
  const { user } = useSession();
  const router = useRouter();
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<ApiError | null>(null);
  const load = async (current: () => boolean) => {
    setError(null);
    try {
      if (pending(user.id).length > 0) await flush(user.id);
      const found = await call<T>("GET", `/${lang}${path}`);
      if (current()) setData(found);
    } catch (e) {
      if (!current()) return;
      if (e instanceof ApiError && e.status === 401) return router.replace(`/login?next=${encodeURIComponent(window.location.pathname)}`);
      setError(e instanceof ApiError ? e : new ApiError(0, "Có lỗi xảy ra. Bạn thử lại nhé."));
    }
  };
  useEffect(() => {
    let live = true;
    void load(() => live);
    return () => { live = false; };
  }, [lang, path]);
  return { data, error, retry: () => void load(() => true) };
}

/** Trạng thái tải, lỗi và nội dung của một trang học. */
export function Study<T>({ lang, path, children }: { lang: Lang; path: string; children: (data: T) => ReactNode }) {
  const { data, error, retry } = useStudy<T>(lang, path);
  if (data) return children(data);
  const back = <Link href={`/${lang}/roadmap`} className="button secondary">Về lộ trình</Link>;
  if (error?.status === 404) return <Empty lang={lang} title="Không tìm thấy bài này" action={back}>Bài có thể đã được đổi hoặc gỡ xuống.</Empty>;
  if (error?.status === 409) return <Empty lang={lang} title="Bài này còn khóa" action={back}>{error.message}</Empty>;
  if (error) return <ErrorCard message={error.message} onRetry={retry} />;
  return <p className="loading" role="status">Đang tải…</p>;
}
