import type { Metadata, Viewport } from "next";
import type { ReactNode } from "react";
import "@fontsource/be-vietnam-pro/400.css";
import "@fontsource/be-vietnam-pro/600.css";
import "@fontsource/be-vietnam-pro/700.css";
import "@fontsource/noto-sans-jp/700.css";
import "@fontsource/noto-sans-sc/700.css";
import { toCss } from "@langloop/design-tokens";
import { displayScript } from "../account/display";
import "./globals.css";

export const metadata: Metadata = {
  title: { default: "LangLoop", template: "%s | LangLoop" },
  description: "Học tiếng Anh, tiếng Nhật và tiếng Trung",
};
export const viewport: Viewport = { width: "device-width", initialScale: 1, viewportFit: "cover" };

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="vi" suppressHydrationWarning>
      <head>
        <style dangerouslySetInnerHTML={{ __html: toCss() }} />
        <script dangerouslySetInnerHTML={{ __html: displayScript }} />
      </head>
      <body>{children}</body>
    </html>
  );
}
