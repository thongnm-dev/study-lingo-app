export interface User { id: string; email: string; displayName: string }

/** Lỗi có lời nhắn hiện được cho người dùng. fields là lỗi theo từng ô nhập. */
export class ApiError extends Error {
  readonly status: number;
  readonly fields: Record<string, string>;
  constructor(status: number, message: string, fields: Record<string, string> = {}) {
    super(message);
    this.status = status;
    this.fields = fields;
  }
}

async function call<T>(method: string, path: string, body?: object): Promise<T> {
  let res: Response;
  try {
    res = await fetch(`/v1${path}`, {
      method, headers: body && { "Content-Type": "application/json" }, body: body && JSON.stringify(body),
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
  /** null khi chưa đăng nhập. */
  me: () => call<User>("GET", "/me").catch((e: unknown) => {
    if (e instanceof ApiError && e.status === 401) return null;
    throw e;
  }),
};
