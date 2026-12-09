import type { Metadata } from "next";
import Link from "next/link";
import { SupportClient } from "@/components/SupportClient";

export const metadata: Metadata = {
  title: "Help Center & Support",
  description:
    "Search FAQs about Merkat AI video listings, seller analytics, boost packages, safety tools, and contact support.",
};

export default function SupportPage() {
  return (
    <div className="bg-[#F8FAFC] py-12 sm:py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="rounded-3xl border border-[#E2E8F0] bg-white p-6 shadow-sm sm:p-10">
          <span className="inline-flex rounded-full bg-[#4C6FFF]/10 px-3 py-1 text-xs font-bold text-[#4C6FFF]">
            Merkat Help Center
          </span>
          <h1 className="mt-4 text-3xl font-extrabold tracking-tight text-[#030712] sm:text-4xl">
            How can we help you today?
          </h1>
          <p className="mt-2 max-w-2xl text-base text-[#6B7280]">
            Browse answers on video listing creation, boost payments, ad
            approvals, or send a request directly to our support team.
          </p>
          <div className="mt-5 flex flex-wrap gap-3 text-xs font-semibold">
            <Link
              href="/privacy-policy"
              className="rounded-xl bg-[#F8FAFC] px-3.5 py-2 text-[#4B5563] border border-[#E2E8F0] hover:text-[#4C6FFF]"
            >
              Privacy Policy
            </Link>
            <Link
              href="/terms-and-conditions"
              className="rounded-xl bg-[#F8FAFC] px-3.5 py-2 text-[#4B5563] border border-[#E2E8F0] hover:text-[#4C6FFF]"
            >
              Terms &amp; Conditions
            </Link>
            <Link
              href="/disclaimer"
              className="rounded-xl bg-[#F8FAFC] px-3.5 py-2 text-[#4B5563] border border-[#E2E8F0] hover:text-[#4C6FFF]"
            >
              Disclaimer
            </Link>
          </div>
        </div>

        <div className="mt-8">
          <SupportClient />
        </div>
      </div>
    </div>
  );
}
