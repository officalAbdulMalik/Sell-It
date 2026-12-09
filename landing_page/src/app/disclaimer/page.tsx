import type { Metadata } from "next";
import { LegalDocumentLayout } from "@/components/LegalDocumentLayout";
import { SITE_META } from "@/data/merkat-data";

export const metadata: Metadata = {
  title: "Disclaimer",
  description:
    "Marketplace disclaimer regarding user-generated listings, AI valuation estimates, and buyer-seller transactions on Merkat.",
};

const SECTIONS = [
  { id: "marketplace-role", title: "1. Marketplace Guidance & Role" },
  { id: "no-warranties", title: "2. Item Quality, Safety & Legality" },
  { id: "ai-valuation", title: "3. AI Price & Spec Accuracy" },
  { id: "external-services", title: "4. Third-Party Services & Links" },
];

export default function DisclaimerPage() {
  return (
    <LegalDocumentLayout
      badge="Legal · Disclaimer"
      title="Marketplace Disclaimer"
      subtitle="Important disclosures regarding user-generated video listings, AI-generated suggestions, and peer-to-peer transactions on Merkat."
      sections={SECTIONS}
      currentPath="/disclaimer"
    >
      <section id="marketplace-role" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          1. Marketplace Guidance &amp; Role
        </h2>
        <p>
          The information provided by <strong>{SITE_META.brandName}</strong> is
          for general guidance and marketplace interaction only. While we
          endeavor to keep the platform secure, moderated, and reliable, all
          transactions and agreements between buyers and sellers are conducted
          at their own discretion and risk.
        </p>
      </section>

      <section id="no-warranties" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          2. Item Quality, Safety &amp; Legality
        </h2>
        <p>
          Merkat does not guarantee the quality, authenticity, condition,
          safety, or legality of items advertised by third-party sellers, nor the
          ability of sellers to complete a sale or buyers to complete a payment.
          Always inspect items carefully in a safe public place before paying.
        </p>
      </section>

      <section id="ai-valuation" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          3. AI Price &amp; Spec Accuracy
        </h2>
        <p>
          Automated product titles, category classifications, condition labels,
          and estimated market prices generated from uploaded videos are provided
          solely for convenience and do not constitute an appraisal, warranty, or
          guaranteed resale value.
        </p>
      </section>

      <section id="external-services" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          4. Third-Party Services &amp; Links
        </h2>
        <p>
          Merkat integrates third-party services such as map displays, push
          notifications, social sign-in providers, and payment gateways
          (Easypaisa, JazzCash, and card processors). We are not responsible for
          outages, policies, or content on external third-party platforms.
        </p>
      </section>
    </LegalDocumentLayout>
  );
}
