import type { ReactNode } from "react";
import { SessionProvider } from "../../account/session";

export default function Layout({ children }: { children: ReactNode }) {
  return <SessionProvider>{children}</SessionProvider>;
}
