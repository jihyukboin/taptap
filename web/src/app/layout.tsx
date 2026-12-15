import type { Metadata, Viewport } from "next";
import "./globals.css";

const siteUrl = process.env.SITE_URL;

export const metadata: Metadata = {
  metadataBase: siteUrl ? new URL(siteUrl) : undefined,
  applicationName: "TapTap",
  title: { default: "TapTap", template: "%s | TapTap" },
  description: "TapTap 공식 웹사이트",
  openGraph: {
    type: "website",
    siteName: "TapTap",
    locale: "ko_KR",
    title: "TapTap",
  },
  twitter: { card: "summary_large_image" },
};

export const viewport: Viewport = { themeColor: "#000000" };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ko">
      <body>{children}</body>
    </html>
  );
}
