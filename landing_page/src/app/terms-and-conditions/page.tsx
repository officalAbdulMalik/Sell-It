import type { Metadata } from "next";
import { LegalDocumentLayout } from "@/components/LegalDocumentLayout";
import { SITE_META } from "@/data/merkat-data";

export const metadata: Metadata = {
  title: "Terms & Conditions",
  description:
    "Terms of Use governing access to Merkat, video listing rules, AI estimates, boost packages, and marketplace conduct.",
};

const SECTIONS = [
  { id: "acceptance", title: "1. Acceptance of Terms" },
  { id: "accounts", title: "2. Account Responsibilities" },
  { id: "listings-content", title: "3. Listings & Video Content Rules" },
  { id: "ai-estimates", title: "4. AI Suggestions & Price Estimates" },
  { id: "boosts-payments", title: "5. Boost Packages & Payments" },
  { id: "transactions", title: "6. Buyer & Seller Transactions" },
  { id: "moderation", title: "7. Moderation, Suspension & Contact" },
];

export default function TermsAndConditionsPage() {
  return (
    <LegalDocumentLayout
      badge="Legal · Terms"
      title="Terms & Conditions"
      subtitle="By accessing or using Merkat, you agree to be bound by these Terms of Use. If you disagree with any part of these terms, please do not use the service."
      sections={SECTIONS}
      currentPath="/terms-and-conditions"
    >
      <section id="acceptance" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          1. Acceptance of Terms
        </h2>
        <p>
          These Terms &amp; Conditions govern your use of the{" "}
          <strong>{SITE_META.brandName}</strong> mobile application, website,
          deep links, and related marketplace services. You must be legally
          capable of entering into binding agreements in your jurisdiction to
          create an account or publish listings.
        </p>
      </section>

      <section id="accounts" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          2. Account Responsibilities
        </h2>
        <p>
          You are responsible for safeguarding your login credentials (including
          email/password, Google, and Apple linked accounts) and for all
          activity that occurs under your account. You agree to provide accurate
          profile details and promptly update any changes.
        </p>
      </section>

      <section id="listings-content" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          3. Listings &amp; Video Content Rules
        </h2>
        <p>
          When uploading videos, thumbnails, photos, or descriptions to Merkat,
          you confirm that you own or have rights to the media and that the
          listing accurately represents the item or service offered. You agree
          not to post:
        </p>
        <ul className="list-disc space-y-2 pl-5">
          <li>Misleading, doctored, or unrelated photos or videos.</li>
          <li>Deceptive or intentionally wrong pricing.</li>
          <li>Items that are already sold, unavailable, or duplicate spam ads.</li>
          <li>Prohibited, counterfeit, stolen, or illegal goods or services.</li>
          <li>Harassing, abusive, or fraudulent messages in buyer–seller chat.</li>
        </ul>
        <p>
          You retain ownership of your original media while granting Merkat a
          non-exclusive, worldwide license to host, transcode, compress, display,
          and distribute your listing media to operate and promote the
          marketplace.
        </p>
      </section>

      <section id="ai-estimates" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          4. AI Suggestions &amp; Price Estimates
        </h2>
        <p>
          Merkat uses automated AI analysis of your video frames and audio to
          suggest titles, categories, condition tags, descriptions, and
          estimated market prices. These outputs are informational aids only.
          Sellers are solely responsible for reviewing, verifying, and editing
          all fields and final asking prices prior to publishing.
        </p>
      </section>

      <section id="boosts-payments" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          5. Boost Packages &amp; Payments
        </h2>
        <p>
          Optional paid features—such as Basic Boost, Standard Boost, Featured
          Listing, Spotlight, and extra ad-limit packs—increase visibility or
          posting quota for the stated period. Payments processed via Easypaisa,
          JazzCash, or supported cards are final once the promotional boost or
          ad-limit quota is activated on your account, except where required by
          applicable law.
        </p>
      </section>

      <section id="transactions" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          6. Buyer &amp; Seller Transactions
        </h2>
        <p>
          Merkat is a venue connecting independent buyers and sellers. Unless
          explicitly stated otherwise, Merkat is not a party to transactions
          between users and does not take custody of listed goods. Always inspect
          items in person in a safe public place before completing payment.
        </p>
      </section>

      <section id="moderation" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          7. Moderation, Suspension &amp; Contact
        </h2>
        <p>
          We may place listings under review, request edits for policy
          compliance, remove violating content, or suspend accounts that breach
          these terms or receive verified safety reports. For legal notices or
          questions, contact{" "}
          <a
            href={`mailto:${SITE_META.legalEmail}`}
            className="font-bold text-[#4C6FFF] underline"
          >
            {SITE_META.legalEmail}
          </a>
          .
        </p>
      </section>
    </LegalDocumentLayout>
  );
}
