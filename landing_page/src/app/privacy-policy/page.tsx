import type { Metadata } from "next";
import { LegalDocumentLayout } from "@/components/LegalDocumentLayout";
import { SITE_META } from "@/data/merkat-data";

export const metadata: Metadata = {
  title: "Privacy Policy",
  description:
    "How Merkat collects, uses, processes, and protects your personal, media, location, and transaction data.",
};

const SECTIONS = [
  { id: "overview", title: "1. Overview" },
  { id: "data-collected", title: "2. Information We Collect" },
  { id: "media-ai", title: "3. Video, Audio & AI Analysis" },
  { id: "how-we-use", title: "4. How We Use Your Data" },
  { id: "sharing", title: "5. Sharing & Third Parties" },
  { id: "retention-deletion", title: "6. Retention & Account Deletion" },
  { id: "rights-contact", title: "7. Your Rights & Contact" },
];

export default function PrivacyPolicyPage() {
  return (
    <LegalDocumentLayout
      badge="Legal · Privacy"
      title="Privacy Policy"
      subtitle="We respect your privacy and are committed to protecting your personal data when you use the Merkat mobile app and web services."
      sections={SECTIONS}
      currentPath="/privacy-policy"
    >
      <section id="overview" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">1. Overview</h2>
        <p>
          This Privacy Policy explains how <strong>{SITE_META.brandName}</strong>{" "}
          (package identifier{" "}
          <code className="rounded bg-[#F1F5F9] px-1.5 py-0.5 font-mono text-xs">
            {SITE_META.packageId}
          </code>
          ) collects, uses, stores, and protects information when you browse
          listings, create video ads, chat with buyers or sellers, or purchase
          listing boosts.
        </p>
      </section>

      <section id="data-collected" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          2. Information We Collect
        </h2>
        <ul className="list-disc space-y-2 pl-5">
          <li>
            <strong>Identity &amp; Account Data:</strong> Full name, profile
            photo, public profile details, and authentication identifiers when
            you sign up with email/password, Google Sign-In, or Sign in with
            Apple.
          </li>
          <li>
            <strong>Contact &amp; Address Data:</strong> Email address, phone
            number, saved addresses, and city/area preferences used to display
            local listings.
          </li>
          <li>
            <strong>Location Data:</strong> Approximate or precise device
            location (when permission is granted) to show local marketplace
            feeds and when you explicitly share a meetup location pin in chat.
          </li>
          <li>
            <strong>Chat &amp; Communications:</strong> Messages, images, voice
            notes, and support inquiries you send through in-app chat, the AI
            Chat Bot, or Help Center forms.
          </li>
          <li>
            <strong>Transaction &amp; Boost Data:</strong> Records of ad boost
            packages or extra ad-limit purchases made via supported payment
            providers (such as Easypaisa, JazzCash, or payment cards). Merkat
            does not store raw card numbers on your device.
          </li>
          <li>
            <strong>Device &amp; Notification Tokens:</strong> Firebase Cloud
            Messaging (FCM) push tokens, language preference (English or Urdu),
            and diagnostic error logs to deliver real-time chat/listing alerts.
          </li>
        </ul>
      </section>

      <section id="media-ai" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          3. Video, Audio &amp; AI Analysis
        </h2>
        <p>
          When you create a listing, Merkat requests access to your camera,
          microphone, or photo library at your discretion. Before uploading,
          Merkat processes your video locally on your device to compress media,
          capture evenly spaced thumbnail frames, and extract audio so uploads
          remain fast and reliable.
        </p>
        <p>
          Uploaded video frames, audio, and photos are analyzed by our backend AI
          service to suggest your listing title, brand, model, category,
          condition, description, and estimated market price. You can review and
          edit every AI-generated field before publishing.
        </p>
      </section>

      <section id="how-we-use" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          4. How We Use Your Data
        </h2>
        <p>
          We only use your personal data when permitted by law, including to:
        </p>
        <ul className="list-disc space-y-2 pl-5">
          <li>Create and maintain your Merkat account and public seller profile.</li>
          <li>Publish, index, and display your video listings to nearby buyers.</li>
          <li>Deliver real-time buyer–seller chat, voice messages, and push alerts.</li>
          <li>Process ad boosts, extra listing packs, and seller analytics.</li>
          <li>Detect spam, prohibited items, fraud, and policy violations.</li>
        </ul>
      </section>

      <section id="sharing" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          5. Sharing &amp; Third Parties
        </h2>
        <p>
          Information you publish in a listing or public profile (such as your
          display name, listing video, price, city, and public ads) is visible
          to other Merkat users. We also rely on vetted infrastructure partners
          for authentication and notifications (Firebase), map tiles
          (OpenStreetMap), and payment processing (Easypaisa, JazzCash, and card
          gateways). We do not sell your personal contact data to third-party
          data brokers.
        </p>
      </section>

      <section id="retention-deletion" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          6. Retention &amp; Account Deletion
        </h2>
        <p>
          You can edit your profile, delete individual listings, or permanently
          delete your Merkat account directly from{" "}
          <strong>Settings → Manage Account</strong> inside the app. Deleting
          your account permanently removes your profile access and triggers
          removal of associated personal data subject to legal and fraud-prevention
          record-keeping requirements.
        </p>
      </section>

      <section id="rights-contact" className="scroll-mt-24 space-y-3">
        <h2 className="text-xl font-extrabold text-[#030712]">
          7. Your Rights &amp; Contact
        </h2>
        <p>
          You may request access to, correction of, or deletion of your personal
          data at any time by emailing{" "}
          <a
            href={`mailto:${SITE_META.privacyEmail}`}
            className="font-bold text-[#4C6FFF] underline"
          >
            {SITE_META.privacyEmail}
          </a>{" "}
          or reaching out via the in-app Help Center.
        </p>
      </section>
    </LegalDocumentLayout>
  );
}
