import type { Lang } from "../centers/languages";

export interface Settings { theme: "system" | "light" | "dark"; textSize: "medium" | "large" | "xlarge"; reduceMotion: boolean; soundEffects: boolean; autoplayAudio: boolean }
export interface User { id: string; email: string; displayName: string; timezone: string; settings: Settings }
export interface ProfileChange { displayName?: string; timezone?: string; settings?: Partial<Settings> }
export interface Device { id: string; platform: "web" | "ios" | "android"; current: boolean; createdAt: string; lastSeenAt: string }

export type Reason = "travel" | "work" | "exam" | "hobby";
export interface Enrollment {
  lang: Lang; level: string; reason?: Reason; dailyMinutes: number; knowsKana: boolean; hidden: boolean; lastOpenedAt: string | null;
}
export type EnrollmentChange = Partial<Pick<Enrollment, "level" | "reason" | "dailyMinutes" | "knowsKana" | "hidden">>;
export interface Language { lang: Lang; nameVi: string; levels: { code: string; open: boolean }[] }

/** Lỗi có lời nhắn hiện được cho người dùng. status 0 là không tới được máy chủ, fields là lỗi theo từng ô nhập. */
export class ApiError extends Error {
  readonly status: number;
  readonly fields: Record<string, string>;
  constructor(status: number, message: string, fields: Record<string, string> = {}) {
    super(message);
    this.status = status;
    this.fields = fields;
  }
}

export async function call<T>(method: string, path: string, body?: object, keepalive = false): Promise<T> {
  let res: Response;
  try {
    res = await fetch(`/v1${path}`, {
      method, keepalive, headers: body && { "Content-Type": "application/json" }, body: body && JSON.stringify(body),
    });
  } catch {
    throw new ApiError(0, "Không kết nối được máy chủ. Bạn kiểm tra mạng rồi thử lại nhé.");
  }
  const data = await res.json().catch(() => null);
  if (!res.ok) throw new ApiError(res.status, data?.error?.message ?? "Có lỗi xảy ra. Bạn thử lại nhé.", data?.error?.details?.fields);
  return data as T;
}

const platform = "web";
interface Challenge { verificationToken: string }

export const api = {
  register: (form: { email: string; password: string; ageConfirmed: boolean; acceptTerms: boolean }) =>
    call<Challenge>("POST", "/auth/register", form),
  verifyEmail: (verificationToken: string, code: string) =>
    call<{ user: User }>("POST", "/auth/verify-email", { verificationToken, code, platform }),
  login: (email: string, password: string) => call<{ user: User }>("POST", "/auth/login", { email, password, platform }),
  logout: () => call<null>("POST", "/auth/logout"),
  forgotPassword: (email: string) => call<Challenge>("POST", "/auth/password/forgot", { email }),
  verifyResetCode: (verificationToken: string, code: string) =>
    call<{ resetToken: string }>("POST", "/auth/password/verify", { verificationToken, code }),
  resetPassword: (resetToken: string, password: string) =>
    call<null>("POST", "/auth/password/reset", { resetToken, password }),
  updateMe: (change: ProfileChange) => call<User>("PATCH", "/me", change),
  changePassword: (currentPassword: string, password: string) => call<null>("POST", "/me/password", { currentPassword, password }),
  devices: async () => (await call<{ items: Device[] }>("GET", "/me/sessions")).items,
  revokeDevice: (id: string) => call<null>("DELETE", `/me/sessions/${id}`),
  languages: async () => (await call<{ items: Language[] }>("GET", "/languages")).items,
  enrollments: async () => (await call<{ items: Enrollment[] }>("GET", "/enrollments")).items,
  saveEnrollment: (lang: Lang, change: EnrollmentChange) => call<Enrollment>("PUT", `/enrollments/${lang}`, change),
  openCenter: (lang: Lang) => call<null>("POST", `/enrollments/${lang}/open`),
  /** null khi chưa đăng nhập. */
  me: () => call<User>("GET", "/me").catch((e: unknown) => {
    if (e instanceof ApiError && e.status === 401) return null;
    throw e;
  }),
};
