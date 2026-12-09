import Link from "next/link";
import type { ReactNode } from "react";
import { SITE_META } from "@/data/merkat-data";

export interface LegalSection {
  id: string;
  title: string;
}

interface LegalDocumentLayoutProps {
  badge: string;
  title: string;
  subtitle: string;
  lastUpdated?: string;
  sections: LegalSection[];
  currentPath: string;
  children: ReactNode;
}

const LEGAL_NAV = [
  { label: "Privacy Policy", href: "/privacy-policy" },
  { label: "Terms & Conditions", href: "/terms-and-conditions" },
  { label: "Disclaimer", href: "/disclaimer" },
  { label: "Help & Support", href: "/support" },
];

export function LegalDocumentLayout({
  badge,
  title,
  subtitle,
  lastUpdated = SITE_META.effectiveDate,
  sections,
  currentPath,
  children,
}: LegalDocumentLayoutProps) {
  return (
    <div className="bg-[#F8FAFC] py-12 sm:py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        {/* Top Banner */}
        <div className="rounded-3xl border border-[#E2E8F0] bg-white p-6 shadow-sm sm:p-10">
          <div className="flex flex-wrap items-center gap-3">
            <span className="inline-flex items-center rounded-full bg-[#4C6FFF]/10 px-3 py-1 text-xs font-bold text-[#4C6FFF]">
              {badge}
            </span>
            <span className="text-xs font-medium text-[#6B7280]">
              Last updated: {lastUpdated}
            </span>
          </div>
          <h1 className="mt-4 text-3xl font-extrabold tracking-tight text-[#030712] sm:text-4xl">
            {title}
          </h1>
          <p className="mt-3 max-w-3xl text-base leading-relaxed text-[#6B7280]">
            {subtitle}
          </p>

          <div className="mt-6 flex flex-wrap gap-2 border-t border-[#F1F5F9] pt-5">
            {LEGAL_NAV.map((item) => {
              const active = item.href === currentPath;
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  className={`rounded-xl px-3.5 py-2 text-xs font-semibold transition ${
                    active
                      ? "bg-[#4C6FFF] text-white"
                      : "bg-[#F8FAFC] text-[#4B5563] hover:bg-[#EEF2FF] hover:text-[#4C6FFF]"
                  }`}
                >
                  {item.label}
                </Link>
              );
            })}
          </div>
        </div>

        {/* Content Grid */}
        <div className="mt-8 grid gap-8 lg:grid-cols-[260px_1fr]">
          <aside className="hidden lg:block">
            <div className="sticky top-24 rounded-2xl border border-[#E2E8F0] bg-white p-5">
              <p className="text-xs font-bold uppercase tracking-wider text-[#9CA3AF]">
                On this page
              </p>
              <nav className="mt-3 flex flex-col gap-1.5" aria-label="Sections">
                {sections.map((section) => (
                  <a
                    key={section.id}
                    href={`#${section.id}`}
                    className="rounded-lg px-2.5 py-1.5 text-sm font-medium text-[#4B5563] transition hover:bg-[#F8FAFC] hover:text-[#4C6FFF]"
                  >
                    {section.title}
                  </a>
                ))}
              </nav>
            </div>
          </aside>

          <article className="rounded-3xl border border-[#E2E8F0] bg-white p-6 shadow-sm sm:p-10">
            <div className="space-y-8 text-[15px] leading-7 text-[#374151]">
              {children}
            </div>
          </article>
        </div>
      </div>
    </div>
  );
}
