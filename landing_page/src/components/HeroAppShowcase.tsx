"use client";

import { useState } from "react";

type ShowcaseTab = "ai" | "feed" | "chat";

const TABS: { id: ShowcaseTab; label: string }[] = [
  { id: "ai", label: "AI Video Scan" },
  { id: "feed", label: "Video Feed" },
  { id: "chat", label: "Live Chat" },
];

export function HeroAppShowcase() {
  const [activeTab, setActiveTab] = useState<ShowcaseTab>("ai");

  return (
    <div className="relative mx-auto w-full max-w-[390px]">
      {/* Soft ambient glow */}
      <div
        className="pointer-events-none absolute -inset-6 rounded-[40px] bg-gradient-to-tr from-[#4C6FFF]/20 via-[#8B5CF6]/10 to-transparent blur-2xl"
        aria-hidden="true"
      />

      <div className="relative overflow-hidden rounded-[32px] border border-[#E2E8F0] bg-white p-4 shadow-2xl shadow-[#030712]/10">
        {/* Top Mode Switcher */}
        <div className="flex items-center justify-between gap-2 rounded-2xl bg-[#F8FAFC] p-1.5 border border-[#F1F5F9]">
          {TABS.map((tab) => {
            const isActive = tab.id === activeTab;
            return (
              <button
                key={tab.id}
                type="button"
                onClick={() => setActiveTab(tab.id)}
                className={`flex-1 rounded-xl px-2.5 py-2 text-xs font-bold transition ${
                  isActive
                    ? "bg-[#4C6FFF] text-white shadow-sm"
                    : "text-[#6B7280] hover:text-[#030712]"
                }`}
              >
                {tab.label}
              </button>
            );
          })}
        </div>

        {/* Phone Screen Body */}
        <div className="mt-4 min-h-[395px] rounded-2xl bg-[#F8FAFC] p-4 border border-[#F1F5F9]">
          {activeTab === "ai" && (
            <div className="space-y-3.5">
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-[11px] font-bold uppercase tracking-wider text-[#4C6FFF]">
                    AI Video Analyzer
                  </p>
                  <p className="text-sm font-bold text-[#030712]">
                    Uploading media files (92%)
                  </p>
                </div>
                <span className="rounded-full bg-[#CDFAD8] px-2.5 py-1 text-[11px] font-bold text-[#008B35]">
                  Ready
                </span>
              </div>

              <div className="h-2 w-full overflow-hidden rounded-full bg-[#E2E8F0]">
                <div className="h-full w-[92%] rounded-full bg-[#4C6FFF]" />
              </div>

              <div className="grid grid-cols-4 gap-2">
                {["Frame 1", "Frame 3", "Frame 5", "Frame 8"].map((frame) => (
                  <div
                    key={frame}
                    className="flex h-14 flex-col items-center justify-center rounded-xl border border-[#E2E8F0] bg-white text-[10px] font-semibold text-[#6B7280]"
                  >
                    <span className="mb-1 h-2 w-2 rounded-full bg-[#4C6FFF]" />
                    {frame}
                  </div>
                ))}
              </div>

              <div className="space-y-2 rounded-2xl border border-[#E2E8F0] bg-white p-3.5">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-medium text-[#6B7280]">Detected Title</span>
                  <span className="font-bold text-[#030712]">iPhone 15 Pro 256GB</span>
                </div>
                <div className="flex items-center justify-between text-xs">
                  <span className="font-medium text-[#6B7280]">Category</span>
                  <span className="font-semibold text-[#111827]">Phones · Apple</span>
                </div>
                <div className="flex items-center justify-between text-xs">
                  <span className="font-medium text-[#6B7280]">Condition</span>
                  <span className="rounded-md bg-blue-50 px-2 py-0.5 font-bold text-[#4C6FFF]">
                    Like New
                  </span>
                </div>
                <div className="flex items-center justify-between border-t border-[#F1F5F9] pt-2 text-xs">
                  <span className="font-medium text-[#6B7280]">
                    AI Estimated Price
                  </span>
                  <span className="text-sm font-extrabold text-[#008B35]">
                    Rs 245,000
                  </span>
                </div>
              </div>

              <div className="flex items-center justify-between rounded-xl bg-[#4C6FFF] px-4 py-2.5 text-xs font-bold text-white">
                <span>Publish Video Listing</span>
                <span>1080p · Audio Extracted</span>
              </div>
            </div>
          )}

          {activeTab === "feed" && (
            <div className="flex h-[363px] flex-col justify-between rounded-2xl bg-gradient-to-b from-[#161722] via-[#1E2235] to-[#0B0B0F] p-4 text-white">
              <div className="flex items-center justify-between">
                <span className="rounded-full bg-white/15 px-3 py-1 text-[11px] font-bold backdrop-blur-sm">
                  Video Feed · Lahore
                </span>
                <span className="rounded-full bg-[#22C55E]/20 px-2.5 py-1 text-[11px] font-bold text-[#34C98A]">
                  Verified Seller
                </span>
              </div>

              <div className="my-auto flex flex-col items-center justify-center text-center">
                <div className="flex h-14 w-14 items-center justify-center rounded-full bg-white/15 ring-4 ring-white/10">
                  <svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor">
                    <path d="M8 5v14l11-7z" />
                  </svg>
                </div>
                <p className="mt-3 text-xs font-medium text-white/75">
                  Full-screen auto-play product walkthrough
                </p>
              </div>

              <div className="space-y-2.5 border-t border-white/10 pt-3">
                <div className="flex items-end justify-between gap-2">
                  <div>
                    <p className="text-sm font-extrabold">Honda Civic RS Turbo</p>
                    <p className="text-xs text-white/70">
                      Model 2023 · Gulberg III, Lahore
                    </p>
                  </div>
                  <span className="rounded-lg bg-[#4C6FFF] px-2.5 py-1 text-xs font-extrabold">
                    Rs 8,950,000
                  </span>
                </div>
                <div className="flex items-center gap-2 text-[11px] font-semibold">
                  <span className="rounded-lg bg-white/10 px-2.5 py-1.5">
                    Save Ad
                  </span>
                  <span className="rounded-lg bg-white/10 px-2.5 py-1.5">
                    Share Link
                  </span>
                  <span className="ml-auto rounded-lg bg-white px-3 py-1.5 font-bold text-[#030712]">
                    Chat Seller
                  </span>
                </div>
              </div>
            </div>
          )}

          {activeTab === "chat" && (
            <div className="flex h-[363px] flex-col justify-between space-y-3">
              <div className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-white px-3 py-2.5">
                <div>
                  <p className="text-xs font-bold text-[#030712]">
                    MacBook Pro M3 · 14&quot;
                  </p>
                  <p className="text-[11px] font-semibold text-[#4C6FFF]">
                    Rs 380,000 · Active Listing
                  </p>
                </div>
                <span className="rounded-full bg-[#CDFAD8] px-2 py-0.5 text-[10px] font-bold text-[#008B35]">
                  Online
                </span>
              </div>

              <div className="space-y-2.5 text-xs">
                <div className="max-w-[82%] rounded-2xl rounded-tl-sm border border-[#E2E8F0] bg-white px-3.5 py-2.5 text-[#111827]">
                  Salam! Is the battery cycle count shown in the video?
                </div>
                <div className="ml-auto max-w-[82%] rounded-2xl rounded-tr-sm bg-[#4C6FFF] px-3.5 py-2.5 text-white">
                  Yes, 18 cycles only. Sending voice note &amp; meetup pin!
                </div>
                <div className="ml-auto flex w-[75%] items-center gap-2 rounded-2xl bg-[#4C6FFF]/10 px-3 py-2 text-[#4C6FFF]">
                  <span className="flex h-6 w-6 items-center justify-center rounded-full bg-[#4C6FFF] text-white text-[10px]">
                    ▶
                  </span>
                  <div className="h-1.5 flex-1 rounded-full bg-[#4C6FFF]/25">
                    <div className="h-full w-2/3 rounded-full bg-[#4C6FFF]" />
                  </div>
                  <span className="font-mono text-[10px] font-bold">0:14</span>
                </div>
                <div className="rounded-xl border border-[#E2E8F0] bg-white p-2.5 flex items-center justify-between">
                  <span className="text-[11px] font-semibold text-[#374151]">
                    📍 Shared Location · DHA Phase 5
                  </span>
                  <span className="text-[11px] font-bold text-[#4C6FFF]">
                    Open Map
                  </span>
                </div>
              </div>

              <div className="flex items-center gap-2 rounded-xl border border-[#E2E8F0] bg-white px-3 py-2 text-xs text-[#9CA3AF]">
                <span>Type message, record audio, or attach photo...</span>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
