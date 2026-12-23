/** Trang cần mở sau khi đăng nhập. Chỉ nhận đường dẫn trong LangLoop, để liên kết lạ không dẫn người dùng sang trang khác. */
export function safeNext(next: string | null): string | null {
  if (!next?.startsWith("/")) return null;
  const base = "https://langloop.invalid";
  const url = URL.canParse(next, base) ? new URL(next, base) : null;
  return url?.origin === base ? url.pathname + url.search + url.hash : null;
}

/** Trang đầu tiên sau khi đăng nhập: trang đang mở dở, chọn ngôn ngữ nếu chưa có, còn lại là Tổng quan. */
export const landing = (next: string | null, languageCount: number) =>
  safeNext(next) ?? (languageCount > 0 ? "/home" : "/languages/add");

/** m***@mail.com, đủ để nhận ra email mà người đứng cạnh không đọc được. */
export function maskEmail(email: string): string {
  const at = email.lastIndexOf("@");
  return at < 1 ? email : `${email[0]}***${email.slice(at)}`;
}

/** Múi giờ của thiết bị. Vài trình duyệt vẫn trả tên cũ của múi giờ Việt Nam. */
export function deviceTimezone(): string {
  const zone = Intl.DateTimeFormat().resolvedOptions().timeZone;
  return zone === "Asia/Saigon" ? "Asia/Ho_Chi_Minh" : zone;
}
