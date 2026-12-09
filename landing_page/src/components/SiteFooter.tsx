import Link from "next/link";
import { SITE_META } from "@/data/merkat-data";
import { MerkatLogo } from "./MerkatLogo";

export function SiteFooter() {
  return (
    <footer className="border-t border-[#E2E8F0] bg-white">
      <div className="mx-auto max-w-7xl px-4 py-14 sm:px-6 lg:px-8">
        <div className="grid gap-10 md:grid-cols-2 lg:grid-cols-4">
          <div className="space-y-4">
            <MerkatLogo />
            <p className="max-w-xs text-sm leading-relaxed text-[#6B7280]">
              {SITE_META.tagline}. Record a short product clip, let AI populate
              listing details and market price, and connect with local buyers in
              English or Urdu.
            </p>
            <div className="flex flex-wrap items-center gap-2 text-xs font-semibold text-[#4B5563]">
              <span className="rounded-full bg-[#F8FAFC] px-3 py-1 border border-[#E2E8F0]">
                iOS &amp; Android
              </span>
              <span className="rounded-full bg-[#F8FAFC] px-3 py-1 border border-[#E2E8F0]">
                English · اردو
              </span>
            </div>
          </div>

          <div>
            <h3 className="text-xs font-bold uppercase tracking-wider text-[#030712]">
              Marketplace
            </h3>
            <ul className="mt-4 space-y-2.5 text-sm text-[#6B7280]">
              <li>
                <Link href="/#features" className="hover:text-[#4C6FFF]">
                  AI Video Listings
                </Link>
              </li>
              <li>
                <Link href="/#categories" className="hover:text-[#4C6FFF]">
                  All 14 Categories
                </Link>
              </li>
              <li>
                <Link href="/#boost-plans" className="hover:text-[#4C6FFF]">
                  Boost Packages
                </Link>
              </li>
              <li>
                <Link href="/#download" className="hover:text-[#4C6FFF]">
                  Download Merkat
                </Link>
              </li>
            </ul>
          </div>

          <div>
            <h3 className="text-xs font-bold uppercase tracking-wider text-[#030712]">
              Trust &amp; Support
            </h3>
            <ul className="mt-4 space-y-2.5 text-sm text-[#6B7280]">
              <li>
                <Link href="/support" className="hover:text-[#4C6FFF]">
                  Help Center &amp; FAQs
                </Link>
              </li>
              <li>
                <a
                  href={`mailto:${SITE_META.supportEmail}`}
                  className="hover:text-[#4C6FFF]"
                >
                  {SITE_META.supportEmail}
                </a>
              </li>
            </ul>
          </div>

          <div>
            <h3 className="text-xs font-bold uppercase tracking-wider text-[#030712]">
              Legal
            </h3>
            <ul className="mt-4 space-y-2.5 text-sm text-[#6B7280]">
              <li>
                <Link href="/privacy-policy" className="hover:text-[#4C6FFF]">
                  Privacy Policy
                </Link>
              </li>
              <li>
                <Link
                  href="/terms-and-conditions"
                  className="hover:text-[#4C6FFF]"
                >
                  Terms &amp; Conditions
                </Link>
              </li>
              <li>
                <Link href="/disclaimer" className="hover:text-[#4C6FFF]">
                  Disclaimer
                </Link>
              </li>
            </ul>
          </div>
        </div>

        <div className="mt-12 flex flex-col items-start justify-between gap-4 border-t border-[#F1F5F9] pt-8 text-xs text-[#6B7280] sm:flex-row sm:items-center">
          <p>
            © 2026 {SITE_META.brandName}. All rights reserved.
          </p>
          <p className="font-mono text-[11px] text-[#9CA3AF]">
            App ID: {SITE_META.packageId}
          </p>
        </div>
      </div>
    </footer>
  );
}
