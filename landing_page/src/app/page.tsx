import Link from "next/link";
import { HeroAppShowcase } from "@/components/HeroAppShowcase";
import {
  AI_PIPELINE_STEPS,
  BOOST_PACKAGES,
  CATEGORIES,
  FAQS,
  SAFETY_TIPS,
} from "@/data/merkat-data";

export default function HomePage() {
  return (
    <div className="bg-[#F8FAFC]">
      {/* Hero Section */}
      <section className="relative overflow-hidden border-b border-[#E2E8F0] bg-white">
        <div
          className="pointer-events-none absolute inset-x-0 top-0 h-80 bg-gradient-to-b from-[#4C6FFF]/[0.06] to-transparent"
          aria-hidden="true"
        />
        <div className="relative mx-auto grid max-w-7xl items-center gap-12 px-4 py-16 sm:px-6 sm:py-20 lg:grid-cols-12 lg:px-8 lg:py-24">
          <div className="lg:col-span-7">
            <div className="inline-flex items-center gap-2 rounded-full border border-[#4C6FFF]/20 bg-[#4C6FFF]/10 px-3.5 py-1.5 text-xs font-bold text-[#4C6FFF]">
              <span>AI-Powered Video Marketplace</span>
              <span aria-hidden="true">·</span>
              <span>English &amp; اردو (RTL)</span>
            </div>

            <h1 className="mt-6 text-4xl font-extrabold tracking-tight text-[#030712] sm:text-5xl lg:text-[54px] lg:leading-[1.08]">
              Sell faster with{" "}
              <span className="text-[#4C6FFF]">short video</span> and{" "}
              <span className="text-[#4C6FFF]">AI pricing</span>.
            </h1>

            <p className="mt-5 max-w-2xl text-lg leading-relaxed text-[#6B7280]">
              Merkat turns a 60-second product clip into a complete marketplace
              listing—extracting frames, compressing on-device, writing specs,
              and estimating market price automatically. Buyers watch real video
              walkthroughs and chat in real time.
            </p>

            <div className="mt-8 flex flex-wrap items-center gap-4">
              <a
                href="#download"
                className="inline-flex items-center justify-center gap-2.5 rounded-2xl bg-[#4C6FFF] px-6 py-3.5 text-sm font-bold text-white shadow-lg shadow-[#4C6FFF]/25 transition hover:bg-[#3B5BDB]"
              >
                Download Merkat App
              </a>
              <a
                href="#features"
                className="inline-flex items-center justify-center rounded-2xl border border-[#E2E8F0] bg-white px-6 py-3.5 text-sm font-bold text-[#030712] transition hover:border-[#4C6FFF]/40 hover:bg-[#F8FAFC]"
              >
                Explore How It Works
              </a>
            </div>

            {/* Key App Metrics */}
            <dl className="mt-10 grid grid-cols-2 gap-4 border-t border-[#F1F5F9] pt-8 sm:grid-cols-4">
              <div>
                <dt className="text-xs font-semibold text-[#6B7280]">
                  Categories
                </dt>
                <dd className="mt-1 text-2xl font-extrabold text-[#030712]">
                  14+
                </dd>
              </div>
              <div>
                <dt className="text-xs font-semibold text-[#6B7280]">
                  Video Clips
                </dt>
                <dd className="mt-1 text-2xl font-extrabold text-[#030712]">
                  60s
                </dd>
              </div>
              <div>
                <dt className="text-xs font-semibold text-[#6B7280]">
                  Boost Reach
                </dt>
                <dd className="mt-1 text-2xl font-extrabold text-[#4C6FFF]">
                  25,000+
                </dd>
              </div>
              <div>
                <dt className="text-xs font-semibold text-[#6B7280]">
                  Languages
                </dt>
                <dd className="mt-1 text-2xl font-extrabold text-[#030712]">
                  EN / UR
                </dd>
              </div>
            </dl>
          </div>

          <div className="lg:col-span-5">
            <HeroAppShowcase />
          </div>
        </div>
      </section>

      {/* AI Video-to-Listing Pipeline */}
      <section id="features" className="py-16 sm:py-24">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="max-w-2xl">
            <p className="text-xs font-bold uppercase tracking-widest text-[#4C6FFF]">
              Create-Ad Media Pipeline
            </p>
            <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[#030712] sm:text-4xl">
              From camera roll to live listing in four automated steps
            </h2>
            <p className="mt-3 text-base text-[#6B7280]">
              No more blurry photos or typing long descriptions. Merkat processes
              video locally before upload and streams AI-detected fields into
              your listing form.
            </p>
          </div>

          <div className="mt-12 grid gap-6 md:grid-cols-2 lg:grid-cols-4">
            {AI_PIPELINE_STEPS.map((item) => (
              <div
                key={item.step}
                className="flex flex-col justify-between rounded-3xl border border-[#E2E8F0] bg-white p-6 shadow-sm transition hover:-translate-y-0.5 hover:shadow-md"
              >
                <div>
                  <span className="inline-flex h-10 w-10 items-center justify-center rounded-2xl bg-[#4C6FFF]/10 font-mono text-sm font-extrabold text-[#4C6FFF]">
                    {item.step}
                  </span>
                  <h3 className="mt-5 text-lg font-extrabold text-[#030712]">
                    {item.title}
                  </h3>
                  <p className="mt-2.5 text-sm leading-relaxed text-[#6B7280]">
                    {item.description}
                  </p>
                </div>
                <p className="mt-5 border-t border-[#F1F5F9] pt-4 text-xs font-semibold text-[#4C6FFF]">
                  {item.detail}
                </p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Complete Feature Bento */}
      <section className="border-y border-[#E2E8F0] bg-white py-16 sm:py-24">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="mx-auto max-w-2xl text-center">
            <p className="text-xs font-bold uppercase tracking-widest text-[#4C6FFF]">
              Built for Modern Buyers &amp; Sellers
            </p>
            <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[#030712] sm:text-4xl">
              Everything inside the Merkat app
            </h2>
          </div>

          <div className="mt-12 grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {[
              {
                tag: "Discovery",
                title: "Vertical Video Feed & Smart Filters",
                body: "Browse full-screen auto-playing video listings with mute toggle, instant favorites, deep-link sharing, and city-based discovery.",
              },
              {
                tag: "Messaging",
                title: "Real-Time Chat, Voice & Map Pins",
                body: "Negotiate directly with Socket.IO live chat, send voice recordings, share photos, and pin safe meetup locations on an interactive map.",
              },
              {
                tag: "Seller Suite",
                title: "My Ads Analytics & Lifecycle Control",
                body: "Track views, clicks, saves, and leads on interactive charts. Edit, pause, reactivate, duplicate, or mark items sold anytime.",
              },
              {
                tag: "Assistant",
                title: "Built-in AI Chat Bot & Help Center",
                body: "Instant guidance on listing rules, boost packages, and fees—backed by searchable FAQs and direct support tickets.",
              },
              {
                tag: "Localization",
                title: "Full English & Urdu (RTL) Experience",
                body: "Switch seamlessly between English and Urdu across every screen, category, notification, and date format.",
              },
              {
                tag: "Auth & Profiles",
                title: "Public Seller Profiles & Social Sign-In",
                body: "Sign in via Google, Apple, or email. Build buyer confidence with public seller profiles, ratings, and published ad history.",
              },
            ].map((feature) => (
              <div
                key={feature.title}
                className="rounded-3xl border border-[#F1F5F9] bg-[#F8FAFC] p-7"
              >
                <span className="inline-flex rounded-full bg-white px-3 py-1 text-xs font-bold text-[#4C6FFF] border border-[#E2E8F0]">
                  {feature.tag}
                </span>
                <h3 className="mt-4 text-lg font-extrabold text-[#030712]">
                  {feature.title}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-[#6B7280]">
                  {feature.body}
                </p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* 14 Categories */}
      <section id="categories" className="py-16 sm:py-24">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
            <div>
              <p className="text-xs font-bold uppercase tracking-widest text-[#4C6FFF]">
                Marketplace Categories
              </p>
              <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[#030712] sm:text-4xl">
                Buy &amp; sell across 14 categories
              </h2>
            </div>
            <p className="max-w-md text-sm text-[#6B7280]">
              From smartphones and inspected cars to property, services, and
              everyday essentials—filtered by your city and price range.
            </p>
          </div>

          <div className="mt-10 grid grid-cols-2 gap-3.5 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-7">
            {CATEGORIES.map((category) => (
              <div
                key={category.name}
                className="rounded-2xl border border-[#E2E8F0] bg-white p-4 text-center shadow-xs transition hover:border-[#4C6FFF]/40"
              >
                <div
                  className={`mx-auto flex h-11 w-11 items-center justify-center rounded-xl text-sm font-extrabold ${category.accent}`}
                >
                  {category.name.slice(0, 2).toUpperCase()}
                </div>
                <p className="mt-3 text-sm font-bold text-[#030712]">
                  {category.name}
                </p>
                <p className="mt-0.5 text-[11px] text-[#6B7280]">
                  {category.tagline}
                </p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Boost Packages & Local Payments */}
      <section
        id="boost-plans"
        className="border-y border-[#E2E8F0] bg-white py-16 sm:py-24"
      >
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="mx-auto max-w-2xl text-center">
            <p className="text-xs font-bold uppercase tracking-widest text-[#4C6FFF]">
              Promote Your Listings
            </p>
            <h2 className="mt-2 text-3xl font-extrabold tracking-tight text-[#030712] sm:text-4xl">
              Reach up to 25,000 local buyers
            </h2>
            <p className="mt-3 text-base text-[#6B7280]">
              List for free within your ad quota, upgrade anytime with 10 extra
              ads for Rs 1,000, or boost any ad with Easypaisa, JazzCash, or
              card.
            </p>
          </div>

          <div className="mt-12 grid gap-6 md:grid-cols-2 lg:grid-cols-4">
            {BOOST_PACKAGES.map((pkg) => (
              <div
                key={pkg.name}
                className={`relative flex flex-col justify-between rounded-3xl border p-6 ${pkg.accentClass}`}
              >
                <div>
                  <div className="flex items-center justify-between gap-2">
                    <span
                      className={`rounded-full px-3 py-1 text-xs font-bold ${pkg.badgeClass}`}
                    >
                      {pkg.duration}
                    </span>
                    {pkg.popular && (
                      <span className="rounded-full bg-[#4C6FFF] px-2.5 py-0.5 text-[10px] font-extrabold uppercase tracking-wide text-white">
                        Most Popular
                      </span>
                    )}
                  </div>

                  <h3 className="mt-4 text-xl font-extrabold text-[#030712]">
                    {pkg.name}
                  </h3>
                  <p className="mt-1 text-xs font-semibold text-[#6B7280]">
                    Estimated reach: {pkg.reach}
                  </p>

                  <p className="mt-5 text-3xl font-extrabold text-[#030712]">
                    {pkg.price}
                  </p>

                  <ul className="mt-5 space-y-2.5 border-t border-[#F1F5F9] pt-5 text-sm text-[#374151]">
                    {pkg.features.map((feat) => (
                      <li key={feat} className="flex items-start gap-2">
                        <span className="mt-0.5 text-[#17B26A] font-bold">
                          ✓
                        </span>
                        <span>{feat}</span>
                      </li>
                    ))}
                  </ul>
                </div>

                <a
                  href="#download"
                  className={`mt-6 inline-flex w-full items-center justify-center rounded-xl px-4 py-2.5 text-sm font-bold transition ${
                    pkg.popular
                      ? "bg-[#4C6FFF] text-white hover:bg-[#3B5BDB]"
                      : "bg-[#F8FAFC] text-[#030712] border border-[#E2E8F0] hover:border-[#4C6FFF]"
                  }`}
                >
                  Promote in App
                </a>
              </div>
            ))}
          </div>

          {/* Payment Strip */}
          <div className="mt-10 flex flex-wrap items-center justify-center gap-3 rounded-2xl border border-[#E2E8F0] bg-[#F8FAFC] px-6 py-4 text-sm font-semibold text-[#374151]">
            <span className="text-[#6B7280]">Supported payment methods:</span>
            <span className="rounded-lg bg-white px-3 py-1 border border-[#E2E8F0]">
              Easypaisa
            </span>
            <span className="rounded-lg bg-white px-3 py-1 border border-[#E2E8F0]">
              JazzCash
            </span>
            <span className="rounded-lg bg-white px-3 py-1 border border-[#E2E8F0]">
              Visa / Mastercard
            </span>
            <span className="rounded-lg bg-white px-3 py-1 border border-[#E2E8F0]">
              10 Extra Ads Pack · Rs 1,000
            </span>
          </div>
        </div>
      </section>

      {/* Safety & FAQ Preview */}
      <section className="py-16 sm:py-24">
        <div className="mx-auto grid max-w-7xl gap-8 px-4 sm:px-6 lg:grid-cols-2 lg:px-8">
          {/* Safety Card */}
          <div className="rounded-3xl border border-[#E2E8F0] bg-white p-7 sm:p-9">
            <span className="inline-flex rounded-full bg-[#FEF2F2] px-3 py-1 text-xs font-bold text-[#D4533A]">
              Trust &amp; Safety
            </span>
            <h2 className="mt-4 text-2xl font-extrabold text-[#030712]">
              Built-in protection for every meetup
            </h2>
            <p className="mt-2 text-sm text-[#6B7280]">
              Every ad screen highlights safety guidelines alongside one-tap
              reporting and user blocking.
            </p>
            <ul className="mt-6 space-y-3.5">
              {SAFETY_TIPS.map((tip) => (
                <li
                  key={tip.title}
                  className="rounded-2xl bg-[#F8FAFC] p-4 border border-[#F1F5F9]"
                >
                  <p className="text-sm font-bold text-[#030712]">{tip.title}</p>
                  <p className="mt-1 text-xs leading-relaxed text-[#6B7280]">
                    {tip.description}
                  </p>
                </li>
              ))}
            </ul>
            <Link
              href="/support"
              className="mt-6 inline-flex text-sm font-bold text-[#4C6FFF] hover:underline"
            >
              Get Help &amp; Report Issues →
            </Link>
          </div>

          {/* FAQ Preview Card */}
          <div className="rounded-3xl border border-[#E2E8F0] bg-white p-7 sm:p-9">
            <span className="inline-flex rounded-full bg-[#4C6FFF]/10 px-3 py-1 text-xs font-bold text-[#4C6FFF]">
              Help Center
            </span>
            <h2 className="mt-4 text-2xl font-extrabold text-[#030712]">
              Quick answers before you start
            </h2>
            <p className="mt-2 text-sm text-[#6B7280]">
              Explore common questions about AI video listings, seller metrics,
              and local payments.
            </p>
            <div className="mt-6 space-y-3.5">
              {FAQS.slice(0, 4).map((faq) => (
                <div
                  key={faq.question}
                  className="rounded-2xl bg-[#F8FAFC] p-4 border border-[#F1F5F9]"
                >
                  <p className="text-sm font-bold text-[#030712]">
                    {faq.question}
                  </p>
                  <p className="mt-1.5 text-xs leading-relaxed text-[#6B7280]">
                    {faq.answer}
                  </p>
                </div>
              ))}
            </div>
            <div className="mt-6 flex flex-wrap gap-4">
              <Link
                href="/support"
                className="text-sm font-bold text-[#4C6FFF] hover:underline"
              >
                Visit Help Center &amp; Contact Support →
              </Link>
              <Link
                href="/privacy-policy"
                className="text-sm font-semibold text-[#6B7280] hover:text-[#030712]"
              >
                Privacy Policy
              </Link>
              <Link
                href="/terms-and-conditions"
                className="text-sm font-semibold text-[#6B7280] hover:text-[#030712]"
              >
                Terms &amp; Conditions
              </Link>
            </div>
          </div>
        </div>
      </section>

      {/* Download CTA Banner */}
      <section id="download" className="pb-20">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="relative overflow-hidden rounded-[32px] bg-[#161722] px-6 py-12 text-white shadow-xl sm:px-12 sm:py-16">
            <div
              className="pointer-events-none absolute -right-24 -top-24 h-72 w-72 rounded-full bg-[#4C6FFF]/30 blur-3xl"
              aria-hidden="true"
            />
            <div className="relative flex flex-col items-start justify-between gap-8 lg:flex-row lg:items-center">
              <div className="max-w-2xl">
                <span className="inline-flex rounded-full bg-white/10 px-3 py-1 text-xs font-bold text-[#D5E9FF]">
                  Available on iOS &amp; Android
                </span>
                <h2 className="mt-4 text-3xl font-extrabold tracking-tight sm:text-4xl">
                  Ready to buy and sell through video on Merkat?
                </h2>
                <p className="mt-3 text-base text-white/75">
                  Download the mobile app to shoot 60-second product clips,
                  preview AI market price estimates, and chat directly with
                  verified local buyers and sellers.
                </p>
              </div>
              <div className="flex flex-wrap gap-3">
                <a
                  href="#download"
                  className="inline-flex items-center gap-2.5 rounded-2xl bg-[#4C6FFF] px-6 py-3.5 text-sm font-bold text-white transition hover:bg-[#3B5BDB]"
                >
                  Get it on Google Play
                </a>
                <a
                  href="#download"
                  className="inline-flex items-center gap-2.5 rounded-2xl bg-white px-6 py-3.5 text-sm font-bold text-[#030712] transition hover:bg-white/90"
                >
                  Download on App Store
                </a>
              </div>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
