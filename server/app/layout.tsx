import type { Metadata } from "next";
import "@fontsource-variable/inter";
import "./globals.css";

export const metadata: Metadata = {
  title: "Todart · Công việc của tôi",
  description: "Lên kế hoạch trong tuần và theo dõi tiến độ công việc cá nhân.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="vi"><body>{children}</body></html>;
}
