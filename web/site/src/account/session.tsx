"use client";
import { usePathname, useRouter } from "next/navigation";
import { createContext, use, useEffect, useState, type ReactNode } from "react";
import type { Lang } from "../centers/languages";
import { ErrorCard } from "../ui/state";
import { api, ApiError, type Enrollment, type EnrollmentChange, type ProfileChange, type User } from "./api";
import { applyDisplay } from "./display";

interface Session {
  user: User;
  /** Ngôn ngữ đang hiện, mở gần nhất đứng trước. */
  enrollments: Enrollment[];
  /** Kể cả ngôn ngữ đã ẩn, để giữ lại mục tiêu cũ khi thêm lại. */
  allEnrollments: Enrollment[];
  updateMe: (change: ProfileChange) => Promise<void>;
  saveEnrollment: (lang: Lang, change: EnrollmentChange) => Promise<void>;
  openCenter: (lang: Lang) => Promise<void>;
  logout: () => Promise<void>;
}

const Context = createContext<Session | null>(null);

export function useSession(): Session {
  const session = use(Context);
  if (!session) throw new Error("useSession cần SessionProvider");
  return session;
}

/** Tải hồ sơ và ngôn ngữ đang học một lần cho mọi trang cần đăng nhập. Hết phiên thì về trang đăng nhập rồi quay lại đúng trang. */
export function SessionProvider({ children }: { children: ReactNode }) {
  const router = useRouter();
  const path = usePathname();
  const [data, setData] = useState<{ user: User; enrollments: Enrollment[] } | null>(null);
  const [error, setError] = useState<ApiError | null>(null);

  const toLogin = () => router.replace(`/login?next=${encodeURIComponent(path + window.location.search)}`);
  const load = async () => {
    setError(null);
    try {
      const user = await api.me();
      if (!user) return toLogin();
      const enrollments = await api.enrollments();
      applyDisplay(user.settings);
      setData({ user, enrollments });
    } catch (e) {
      if (e instanceof ApiError && e.status === 401) return toLogin();
      setError(e instanceof ApiError ? e : new ApiError(0, "Có lỗi xảy ra. Bạn thử lại nhé."));
    }
  };
  useEffect(() => { void load(); }, []);

  /** Lệnh nào bị từ chối vì hết phiên thì mở trang đăng nhập. */
  const guarded = async <T,>(work: Promise<T>): Promise<T> => {
    try {
      return await work;
    } catch (e) {
      if (e instanceof ApiError && e.status === 401) toLogin();
      throw e;
    }
  };

  if (error) return <main className="center-page"><ErrorCard message={error.message} onRetry={() => void load()} /></main>;
  if (!data) return <main className="center-page" aria-busy="true"><p role="status" className="loading">Đang tải…</p></main>;

  const session: Session = {
    user: data.user,
    enrollments: data.enrollments.filter((e) => !e.hidden),
    allEnrollments: data.enrollments,
    updateMe: async (change) => {
      const user = await guarded(api.updateMe(change));
      applyDisplay(user.settings);
      setData((d) => d && { ...d, user });
    },
    saveEnrollment: async (lang, change) => {
      const saved = await guarded(api.saveEnrollment(lang, change));
      setData((d) => d && {
        ...d,
        enrollments: d.enrollments.some((e) => e.lang === lang) ? d.enrollments.map((e) => (e.lang === lang ? saved : e)) : [...d.enrollments, saved],
      });
    },
    openCenter: async (lang) => {
      await guarded(api.openCenter(lang));
      const lastOpenedAt = new Date().toISOString();
      setData((d) => d && {
        ...d,
        enrollments: d.enrollments.map((e) => (e.lang === lang ? { ...e, lastOpenedAt } : e)).sort((a, b) => Number(b.lang === lang) - Number(a.lang === lang)),
      });
    },
    logout: async () => {
      await api.logout();
      window.location.replace("/welcome");
    },
  };
  return <Context value={session}>{children}</Context>;
}
