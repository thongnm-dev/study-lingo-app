import type { Metadata } from "next";
import type { ReactNode } from "react";
import { toCss } from "@langloop/design-tokens";
import "./globals.css";

export const metadata: Metadata = { title: "LangLoop", description: "Học tiếng Anh, tiếng Nhật và tiếng Trung" };

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="vi">
      <head><style dangerouslySetInnerHTML={{ __html: toCss() }} /></head>
      <body>{children}</body>
    </html>
  );
}
