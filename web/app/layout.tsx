import type { Metadata, Viewport } from "next";
import "./globals.css";

export function generateMetadata(): Metadata {
  const description =
    "记录每天的咖啡因摄入，查看当前预计剩余量、睡前可能残留与建议最后饮用时间。";
  return {
    title: "Caffeine Calculator",
    description,
    applicationName: "Caffeine Calculator",
    manifest: "/manifest.webmanifest",
    appleWebApp: {
      capable: true,
      statusBarStyle: "default",
      title: "Caffeine Calculator",
    },
    icons: {
      icon: "/icon-192.png",
      apple: "/icon-192.png",
    },
    openGraph: {
      type: "website",
      title: "Caffeine Calculator",
      description,
    },
  };
}

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
  themeColor: "#eef2eb",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="zh-CN">
      <body>
        {children}
      </body>
    </html>
  );
}
