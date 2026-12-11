import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Wellnest — Your health, in one place",
  description:
    "A private-by-design demo companion for organizing health documents, appointments, and questions for your care team.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
