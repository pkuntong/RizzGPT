import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: "RizzGPT - Your AI Dating Coach",
  description: "Master the art of modern dating with AI-powered conversation starters, profile optimization, and personalized coaching. Transform your matches into meaningful connections.",
  keywords: ["dating", "AI", "dating coach", "conversation starters", "dating app", "profile optimization", "dating tips"],
  authors: [{ name: "RizzGPT Team" }],
  icons: {
    icon: '/favicon.ico',
    apple: '/app-icon.png',
  },
  openGraph: {
    title: "RizzGPT - Your AI Dating Coach",
    description: "AI-powered dating coach app for iOS",
    type: "website",
    images: ['/app-icon.png'],
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body
        className={`${geistSans.variable} ${geistMono.variable} antialiased`}
      >
        {children}
      </body>
    </html>
  );
}
