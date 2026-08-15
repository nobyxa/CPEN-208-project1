import type { Metadata } from "next";
import localFont from "next/font/local";
import "./globals.css";
import { ThemeProvider } from '@/components/ThemeProvider';


// 1. Load your local font file from the app/fonts folder
const chelseaMarket = localFont({
  src: "./fonts/ChelseaMarket-Regular.ttf", // Make sure this matches your exact file name!
  display: "swap",
});

export const metadata: Metadata = {
  title: "CPEN portal",
  description: "portal and fees payment system",
};

export default function RootLayout({ children }) {
  return (
    <html lang="en" suppressHydrationWarning>
      <body>
        <ThemeProvider
          attribute="class"
          defaultTheme="system"
          enableSystem
          disableTransitionOnChange
        >
          {children}
        </ThemeProvider>
      </body>
    </html>
  );
}