import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "شبكتي بلس",
  description: "منصة تجريبية لإدارة الشبكات وخدمات الزبائن",
};

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="ar" dir="rtl">
      <body>{children}</body>
    </html>
  );
}
