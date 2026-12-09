"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useState } from "react";
import { MerkatLogo } from "./MerkatLogo";

const NAV_LINKS = [
  { label: "Features", href: "/#features" },
  { label: "Categories", href: "/#categories" },
  { label: "Boost Plans", href: "/#boost-plans" },
  { label: "Support", href: "/support" },
];

export function SiteHeader() {
  const pathname = usePathname();
  const [mobileOpen, setMobileOpen] = useState(false);

  return (
    <header className="sticky top-0 z-50 border-b border-[#E2E8F0]/80 bg-white/90 backdrop-blur-md">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        <MerkatLogo />

        <nav className="hidden items-center gap-7 md:flex" aria-label="Primary">
          {NAV_LINKS.map((item) => {
            const active =
              item.href !== "/" &&
              !item.href.startsWith("/#") &&
              pathname === item.href;
            return (
              <Link
                key={item.href}
                href={item.href}
                className={`text-sm font-semibold transition-colors ${
                  active
                    ? "text-[#4C6FFF]"
                    : "text-[#4B5563] hover:text-[#030712]"
                }`}
              >
                {item.label}
              </Link>
            );
          })}
        </nav>

        <div className="hidden items-center gap-3 md:flex">
          <Link
            href="/privacy-policy"
            className={`rounded-lg px-3 py-2 text-sm font-semibold transition-colors ${
              pathname === "/privacy-policy"
                ? "text-[#4C6FFF]"
                : "text-[#6B7280] hover:text-[#030712]"
            }`}
          >
            Privacy
          </Link>
          <Link
            href="/terms-and-conditions"
            className={`rounded-lg px-3 py-2 text-sm font-semibold transition-colors ${
              pathname === "/terms-and-conditions" ||
              pathname === "/terms-conditions"
                ? "text-[#4C6FFF]"
                : "text-[#6B7280] hover:text-[#030712]"
            }`}
          >
            Terms
          </Link>
          <Link
            href="/#download"
            className="inline-flex items-center gap-2 rounded-xl bg-[#4C6FFF] px-4 py-2.5 text-sm font-bold text-white shadow-sm shadow-[#4C6FFF]/25 transition hover:bg-[#3B5BDB]"
          >
            Get the App
          </Link>
        </div>

        <button
          type="button"
          onClick={() => setMobileOpen((prev) => !prev)}
          className="inline-flex h-10 w-10 items-center justify-center rounded-xl border border-[#E2E8F0] bg-white text-[#030712] md:hidden"
          aria-label={mobileOpen ? "Close menu" : "Open menu"}
          aria-expanded={mobileOpen}
        >
          <svg
            width="20"
            height="20"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
          >
            {mobileOpen ? (
              <path d="M18 6L6 18M6 6l12 12" />
            ) : (
              <path d="M4 7h16M4 12h16M4 17h16" />
            )}
          </svg>
        </button>
      </div>

      {mobileOpen && (
        <div className="border-t border-[#E2E8F0] bg-white px-4 py-4 md:hidden">
          <nav className="flex flex-col gap-1" aria-label="Mobile">
            {NAV_LINKS.map((item) => (
              <Link
                key={item.href}
                href={item.href}
                onClick={() => setMobileOpen(false)}
                className="rounded-xl px-3 py-2.5 text-sm font-semibold text-[#111827] hover:bg-[#F8FAFC]"
              >
                {item.label}
              </Link>
            ))}
            <div className="my-2 border-t border-[#F1F5F9]" />
            <Link
              href="/privacy-policy"
              onClick={() => setMobileOpen(false)}
              className="rounded-xl px-3 py-2 text-sm font-medium text-[#6B7280] hover:bg-[#F8FAFC]"
            >
              Privacy Policy
            </Link>
            <Link
              href="/terms-and-conditions"
              onClick={() => setMobileOpen(false)}
              className="rounded-xl px-3 py-2 text-sm font-medium text-[#6B7280] hover:bg-[#F8FAFC]"
            >
              Terms &amp; Conditions
            </Link>
            <Link
              href="/disclaimer"
              onClick={() => setMobileOpen(false)}
              className="rounded-xl px-3 py-2 text-sm font-medium text-[#6B7280] hover:bg-[#F8FAFC]"
            >
              Disclaimer
            </Link>
            <Link
              href="/#download"
              onClick={() => setMobileOpen(false)}
              className="mt-2 inline-flex items-center justify-center rounded-xl bg-[#4C6FFF] px-4 py-3 text-sm font-bold text-white"
            >
              Get the App
            </Link>
          </nav>
        </div>
      )}
    </header>
  );
}
