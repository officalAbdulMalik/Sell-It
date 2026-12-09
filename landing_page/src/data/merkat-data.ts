export interface CategoryItem {
  name: string;
  tagline: string;
  accent: string;
}

export interface PipelineStep {
  step: string;
  title: string;
  description: string;
  detail: string;
}

export interface BoostPackage {
  name: string;
  duration: string;
  reach: string;
  price: string;
  popular?: boolean;
  accentClass: string;
  badgeClass: string;
  features: string[];
}

export interface FaqItem {
  category: "Selling" | "AI & Video" | "Payments & Boosts" | "Safety";
  question: string;
  answer: string;
}

export const SITE_META = {
  brandName: "Merkat",
  tagline: "Buy & Sell Through Short Video, Powered by AI",
  supportEmail: "support@merkat.app",
  legalEmail: "legal@merkat.app",
  privacyEmail: "privacy@merkat.app",
  effectiveDate: "January 2026",
  appVersion: "1.0.0",
  packageId: "com.buy.sell.video.marketplace",
};

export const CATEGORIES: CategoryItem[] = [
  { name: "Phones", tagline: "Smartphones & accessories", accent: "bg-blue-50 text-[#4C6FFF]" },
  { name: "Cars", tagline: "Inspected local vehicles", accent: "bg-indigo-50 text-indigo-600" },
  { name: "Buy Property", tagline: "Homes, plots & commercial", accent: "bg-emerald-50 text-emerald-700" },
  { name: "For Rent", tagline: "Apartments & workspaces", accent: "bg-teal-50 text-teal-700" },
  { name: "Electronics", tagline: "Laptops, TVs & cameras", accent: "bg-sky-50 text-sky-700" },
  { name: "Bikes", tagline: "Motorcycles & scooters", accent: "bg-amber-50 text-amber-700" },
  { name: "Business", tagline: "Equipment & inventory", accent: "bg-violet-50 text-violet-700" },
  { name: "Services", tagline: "Local experts & repairs", accent: "bg-cyan-50 text-cyan-700" },
  { name: "Pets", tagline: "Pets & pet care essentials", accent: "bg-orange-50 text-orange-700" },
  { name: "Furniture", tagline: "Home & office decor", accent: "bg-stone-100 text-stone-700" },
  { name: "Fashion", tagline: "Apparel, watches & shoes", accent: "bg-rose-50 text-rose-700" },
  { name: "Sports", tagline: "Fitness & outdoor gear", accent: "bg-lime-50 text-lime-700" },
  { name: "Kids", tagline: "Toys, strollers & gear", accent: "bg-pink-50 text-pink-700" },
  { name: "Other", tagline: "Everything else nearby", accent: "bg-slate-100 text-slate-700" },
];

export const AI_PIPELINE_STEPS: PipelineStep[] = [
  {
    step: "01",
    title: "Record or pick a 60s video",
    description:
      "Capture a quick walkthrough of your item and add optional gallery photos. Buyers see real condition before messaging.",
    detail: "Camera or gallery · Up to 60s clip + multi-photo support",
  },
  {
    step: "02",
    title: "Smart on-device optimization",
    description:
      "Merkat probes resolution, compresses large clips without visible quality loss, captures 8 crisp frames, and extracts clear audio.",
    detail: "1080p CRF 20 · Fast-start MP4 · Up to 85% lighter uploads",
  },
  {
    step: "03",
    title: "Live AI listing & price detection",
    description:
      "Watch your ad fill itself in real time—brand, model, category, condition, description, and an estimated market price.",
    detail: "Real-time Socket.IO field streaming · Fully editable",
  },
  {
    step: "04",
    title: "Publish, chat & boost locally",
    description:
      "Go live in your city feed and vertical video reel, chat with voice notes and map pins, and boost reach anytime.",
    detail: "Analytics dashboard · Easypaisa, JazzCash & cards",
  },
];

export const BOOST_PACKAGES: BoostPackage[] = [
  {
    name: "Basic Boost",
    duration: "3 days",
    reach: "~2,000 users",
    price: "Rs 299",
    accentClass: "border-emerald-200 bg-white",
    badgeClass: "bg-[#CDFAD8] text-[#008B35]",
    features: [
      "Search ranking boost",
      "Featured badge on listing",
      "Email notifications",
    ],
  },
  {
    name: "Standard Boost",
    duration: "7 days",
    reach: "~5,000 users",
    price: "Rs 549",
    popular: true,
    accentClass: "border-[#4C6FFF] bg-white ring-2 ring-[#4C6FFF]/15 shadow-lg shadow-[#4C6FFF]/10",
    badgeClass: "bg-[#D5E9FF] text-[#4C6FFF]",
    features: [
      "Everything in Basic",
      "Homepage exposure",
      "Priority listing placement",
    ],
  },
  {
    name: "Featured Listing",
    duration: "14 days",
    reach: "~12,000 users",
    price: "Rs 999",
    accentClass: "border-orange-200 bg-white",
    badgeClass: "bg-[#FFE4C9] text-[#ED6E12]",
    features: [
      "Everything in Standard",
      "Top search placement",
      "Category Spotlight placement",
    ],
  },
  {
    name: "Spotlight",
    duration: "30 days",
    reach: "~25,000 users",
    price: "Rs 1,499",
    accentClass: "border-purple-200 bg-white",
    badgeClass: "bg-[#EDE1FF] text-[#6F41C1]",
    features: [
      "Everything in Featured",
      "10 extra listings to post",
      "Dedicated seller support",
    ],
  },
];

export const SAFETY_TIPS = [
  {
    title: "Meet in a safe, public place to inspect",
    description:
      "Choose well-lit, busy public spots such as shopping centers, cafés, or bank lobbies during daylight hours.",
  },
  {
    title: "Never go alone to meet a buyer or seller",
    description:
      "Bring a friend or family member along and share your live location or meeting details with someone you trust.",
  },
  {
    title: "Never pay without seeing the item first",
    description:
      "Inspect the product thoroughly—check serial numbers, battery health, and video accuracy—before handing over cash or sending funds.",
  },
  {
    title: "Avoid wire transfers — use secure payment",
    description:
      "Be cautious of advance deposits, urgent payment requests, or unfamiliar external links. Keep conversations inside Merkat chat.",
  },
];

export const REPORT_REASONS = [
  "Misleading or inaccurate photos / video",
  "Wrong or deceptive price listed",
  "Item already sold",
  "Spam or duplicate listing",
  "Prohibited or illegal item",
];

export const FAQS: FaqItem[] = [
  {
    category: "Selling",
    question: "How fast can I start selling on Merkat?",
    answer:
      "Most sellers set up their profile and publish their first video listing in minutes. Simply record or select a short product video, review the AI-filled details and price estimate, and tap Publish.",
  },
  {
    category: "AI & Video",
    question: "How does AI video listing creation work?",
    answer:
      "Merkat optimizes your video on-device, captures key frames and spoken product notes, and analyzes them to suggest the title, brand, model, category, condition, description, and an estimated market price—all editable before you publish.",
  },
  {
    category: "Selling",
    question: "Can I track my ad views, clicks, and buyer leads?",
    answer:
      "Yes. Your My Ads dashboard includes live status management (Active, Draft, Paused, Sold, Under Review) plus analytics charts for views, clicks, saves, and chat leads.",
  },
  {
    category: "Selling",
    question: "What happens if my ad is not approved?",
    answer:
      "If a listing triggers a policy review, you will receive clear feedback on what needs to be adjusted. You can edit the listing details or media and resubmit it directly from My Ads.",
  },
  {
    category: "Payments & Boosts",
    question: "How do ad boosts and extra listing packs work?",
    answer:
      "You can promote any active ad using Basic Boost (3 days), Standard Boost (7 days), Featured Listing (14 days), or Spotlight (30 days), or purchase 10 extra ad slots for Rs 1,000 using Easypaisa, JazzCash, or supported cards.",
  },
  {
    category: "Payments & Boosts",
    question: "What support do I get as a buyer or seller?",
    answer:
      "Merkat provides an in-app Help Center, AI Chat Bot assistance, and direct ticket submission with attachments for account, listing, or payment support.",
  },
  {
    category: "Safety",
    question: "How can I report a suspicious listing or block a user?",
    answer:
      "Every listing and chat thread includes Report Ad and Block User controls. Reported listings are reviewed for misleading photos, wrong pricing, spam, sold items, or prohibited goods.",
  },
  {
    category: "AI & Video",
    question: "Does Merkat support both English and Urdu?",
    answer:
      "Yes. Merkat supports full bilingual English and Urdu (RTL) interfaces across feeds, search, chat, notifications, and seller management, switchable anytime in Settings.",
  },
];
