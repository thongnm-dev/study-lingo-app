import type { ReactNode } from "react";
import { Trio } from "../../ui/state";

/** Khuôn K7: từ 1024px, minh họa bên trái và biểu mẫu bên phải. */
export default function Layout({ children }: { children: ReactNode }) {
  return (
    <div className="auth">
      <div className="auth-art"><p className="wordmark">LangLoop</p><Trio size={150} /><p>Learn · Practice · Grow</p></div>
      {children}
    </div>
  );
}
