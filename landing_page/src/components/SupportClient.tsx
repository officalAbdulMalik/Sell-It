"use client";

import { useMemo, useState, type FormEvent } from "react";
import { FAQS, SITE_META, type FaqItem } from "@/data/merkat-data";

const FAQ_CATEGORIES: ("All" | FaqItem["category"])[] = [
  "All",
  "Selling",
  "AI & Video",
  "Payments & Boosts",
  "Safety",
];

export function SupportClient() {
  const [query, setQuery] = useState("");
  const [selectedCategory, setSelectedCategory] =
    useState<(typeof FAQ_CATEGORIES)[number]>("All");
  const [openIndex, setOpenIndex] = useState<number | null>(0);

  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [subject, setSubject] = useState("");
  const [message, setMessage] = useState("");
  const [submitted, setSubmitted] = useState(false);
  const [formError, setFormError] = useState("");

  const filteredFaqs = useMemo(() => {
    const q = query.trim().toLowerCase();
    return FAQS.filter((faq) => {
      const matchesCat =
        selectedCategory === "All" || faq.category === selectedCategory;
      const matchesQuery =
        !q ||
        faq.question.toLowerCase().includes(q) ||
        faq.answer.toLowerCase().includes(q) ||
        faq.category.toLowerCase().includes(q);
      return matchesCat && matchesQuery;
    });
  }, [query, selectedCategory]);

  function handleSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!email.trim() || !subject.trim() || !message.trim()) {
      setFormError("Please fill in your email, subject, and message.");
      return;
    }
    setFormError("");
    setSubmitted(true);
  }

  return (
    <div className="grid gap-10 lg:grid-cols-[1.25fr_0.95fr]">
      {/* FAQ Column */}
      <div className="rounded-3xl border border-[#E2E8F0] bg-white p-6 shadow-sm sm:p-8">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h2 className="text-2xl font-extrabold text-[#030712]">
              Frequently Asked Questions
            </h2>
            <p className="mt-1 text-sm text-[#6B7280]">
              Search topics across AI listings, boosts, safety, and seller tools.
            </p>
          </div>
          <span className="inline-flex w-fit rounded-full bg-[#F8FAFC] px-3 py-1 text-xs font-semibold text-[#6B7280] border border-[#E2E8F0]">
            {filteredFaqs.length} {filteredFaqs.length === 1 ? "topic" : "topics"}
          </span>
        </div>

        {/* Search Input */}
        <div className="mt-6">
          <label htmlFor="faq-search" className="sr-only">
            Search topics or FAQs
          </label>
          <input
            id="faq-search"
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search topics or FAQs (e.g. video, boost, Urdu, safety)..."
            className="w-full rounded-xl border border-[#E2E8F0] bg-[#F8FAFC] px-4 py-3 text-sm text-[#030712] placeholder-[#9CA3AF] outline-none transition focus:border-[#4C6FFF] focus:bg-white focus:ring-2 focus:ring-[#4C6FFF]/15"
          />
        </div>

        {/* Category Filter Pills */}
        <div className="mt-4 flex flex-wrap gap-2">
          {FAQ_CATEGORIES.map((category) => {
            const active = category === selectedCategory;
            return (
              <button
                key={category}
                type="button"
                onClick={() => {
                  setSelectedCategory(category);
                  setOpenIndex(0);
                }}
                className={`rounded-full px-3.5 py-1.5 text-xs font-bold transition ${
                  active
                    ? "bg-[#4C6FFF] text-white"
                    : "bg-[#F8FAFC] text-[#4B5563] border border-[#E2E8F0] hover:border-[#4C6FFF]/40"
                }`}
              >
                {category}
              </button>
            );
          })}
        </div>

        {/* Accordion */}
        <div className="mt-6 space-y-3">
          {filteredFaqs.length === 0 ? (
            <div className="rounded-2xl border border-dashed border-[#D9D9D9] bg-[#F8FAFC] p-8 text-center">
              <p className="text-base font-bold text-[#030712]">
                No results found
              </p>
              <p className="mt-1 text-sm text-[#6B7280]">
                We couldn&apos;t find any articles matching &ldquo;{query}&rdquo;.
                Try another keyword or submit a support request.
              </p>
            </div>
          ) : (
            filteredFaqs.map((faq, index) => {
              const isOpen = openIndex === index;
              return (
                <div
                  key={faq.question}
                  className="rounded-2xl border border-[#F1F5F9] bg-[#F8FAFC] transition hover:border-[#E2E8F0]"
                >
                  <button
                    type="button"
                    onClick={() => setOpenIndex(isOpen ? null : index)}
                    className="flex w-full items-center justify-between gap-4 px-5 py-4 text-left"
                    aria-expanded={isOpen}
                  >
                    <div>
                      <span className="inline-block text-[11px] font-bold uppercase tracking-wider text-[#4C6FFF]">
                        {faq.category}
                      </span>
                      <p className="mt-0.5 text-sm font-bold text-[#030712] sm:text-base">
                        {faq.question}
                      </p>
                    </div>
                    <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-white text-sm font-bold text-[#030712] border border-[#E2E8F0]">
                      {isOpen ? "−" : "+"}
                    </span>
                  </button>
                  {isOpen && (
                    <div className="border-t border-[#E2E8F0]/70 px-5 py-3.5 text-sm leading-relaxed text-[#4B5563]">
                      {faq.answer}
                    </div>
                  )}
                </div>
              );
            })
          )}
        </div>
      </div>

      {/* Contact Support Card */}
      <div className="space-y-6">
        <div className="rounded-3xl border border-[#E2E8F0] bg-white p-6 shadow-sm sm:p-8">
          <h2 className="text-2xl font-extrabold text-[#030712]">
            Contact Support
          </h2>
          <p className="mt-1 text-sm text-[#6B7280]">
            Need help with an ad review, boost payment, or account access? Send
            a message to our support team.
          </p>

          {submitted ? (
            <div className="mt-6 rounded-2xl border border-emerald-200 bg-emerald-50 p-6">
              <p className="text-base font-bold text-[#008B35]">
                Support request prepared!
              </p>
              <p className="mt-1.5 text-sm text-[#374151]">
                Thank you{name ? `, ${name}` : ""}. You can also email us directly
                at{" "}
                <a
                  href={`mailto:${SITE_META.supportEmail}?subject=${encodeURIComponent(
                    subject
                  )}&body=${encodeURIComponent(message)}`}
                  className="font-bold text-[#4C6FFF] underline"
                >
                  {SITE_META.supportEmail}
                </a>{" "}
                or open Help Center inside the Merkat app to attach screenshots.
              </p>
              <button
                type="button"
                onClick={() => {
                  setSubmitted(false);
                  setSubject("");
                  setMessage("");
                }}
                className="mt-4 rounded-xl bg-[#4C6FFF] px-4 py-2 text-xs font-bold text-white"
              >
                Send another inquiry
              </button>
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="mt-6 space-y-4">
              {formError && (
                <div className="rounded-xl border border-[#FECACA] bg-[#FEF2F2] px-4 py-2.5 text-xs font-semibold text-[#991B1B]">
                  {formError}
                </div>
              )}
              <div>
                <label
                  htmlFor="support-name"
                  className="block text-xs font-bold text-[#1F2937]"
                >
                  Full Name
                </label>
                <input
                  id="support-name"
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  placeholder="Your name"
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8F0] bg-[#F8FAFC] px-3.5 py-2.5 text-sm text-[#030712] outline-none focus:border-[#4C6FFF] focus:bg-white"
                />
              </div>
              <div>
                <label
                  htmlFor="support-email"
                  className="block text-xs font-bold text-[#1F2937]"
                >
                  Email Address *
                </label>
                <input
                  id="support-email"
                  type="email"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="alex@example.com"
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8F0] bg-[#F8FAFC] px-3.5 py-2.5 text-sm text-[#030712] outline-none focus:border-[#4C6FFF] focus:bg-white"
                />
              </div>
              <div>
                <label
                  htmlFor="support-subject"
                  className="block text-xs font-bold text-[#1F2937]"
                >
                  Subject *
                </label>
                <input
                  id="support-subject"
                  type="text"
                  required
                  value={subject}
                  onChange={(e) => setSubject(e.target.value)}
                  placeholder="Ad approval, boost payment, or account help"
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8F0] bg-[#F8FAFC] px-3.5 py-2.5 text-sm text-[#030712] outline-none focus:border-[#4C6FFF] focus:bg-white"
                />
              </div>
              <div>
                <label
                  htmlFor="support-message"
                  className="block text-xs font-bold text-[#1F2937]"
                >
                  Message *
                </label>
                <textarea
                  id="support-message"
                  rows={4}
                  required
                  value={message}
                  onChange={(e) => setMessage(e.target.value)}
                  placeholder="Describe your question or listing ID..."
                  className="mt-1.5 w-full rounded-xl border border-[#E2E8F0] bg-[#F8FAFC] px-3.5 py-2.5 text-sm text-[#030712] outline-none focus:border-[#4C6FFF] focus:bg-white"
                />
              </div>
              <button
                type="submit"
                className="w-full rounded-xl bg-[#4C6FFF] px-5 py-3 text-sm font-bold text-white shadow-sm shadow-[#4C6FFF]/25 transition hover:bg-[#3B5BDB]"
              >
                Submit Request
              </button>
            </form>
          )}
        </div>

        <div className="rounded-3xl border border-[#E2E8F0] bg-white p-6">
          <h3 className="text-sm font-extrabold text-[#030712]">
            Direct Channels
          </h3>
          <dl className="mt-3 space-y-2.5 text-sm text-[#4B5563]">
            <div className="flex justify-between gap-4">
              <dt className="font-medium text-[#6B7280]">General Support</dt>
              <dd className="font-semibold text-[#4C6FFF]">
                {SITE_META.supportEmail}
              </dd>
            </div>
            <div className="flex justify-between gap-4">
              <dt className="font-medium text-[#6B7280]">Privacy &amp; Data</dt>
              <dd className="font-semibold text-[#4C6FFF]">
                {SITE_META.privacyEmail}
              </dd>
            </div>
            <div className="flex justify-between gap-4">
              <dt className="font-medium text-[#6B7280]">Legal Notices</dt>
              <dd className="font-semibold text-[#4C6FFF]">
                {SITE_META.legalEmail}
              </dd>
            </div>
          </dl>
        </div>
      </div>
    </div>
  );
}
