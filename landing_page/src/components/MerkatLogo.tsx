import Link from "next/link";

interface MerkatLogoProps {
  href?: string;
}

export function MerkatLogo({ href = "/" }: MerkatLogoProps) {
  return (
    <Link href={href} className="inline-flex items-center gap-2.5 group">
      <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-[#4C6FFF] text-white shadow-sm shadow-[#4C6FFF]/30 transition-transform group-hover:scale-105">
        <svg
          width="18"
          height="18"
          viewBox="0 0 24 24"
          fill="none"
          aria-hidden="true"
        >
          <path
            d="M4 6.5C4 5.11929 5.11929 4 6.5 4H14.5C15.8807 4 17 5.11929 17 6.5V17.5C17 18.8807 15.8807 20 14.5 20H6.5C5.11929 20 4 18.8807 4 17.5V6.5Z"
            stroke="currentColor"
            strokeWidth="2"
          />
          <path
            d="M17 9.5L21 7V17L17 14.5V9.5Z"
            fill="currentColor"
            fillOpacity="0.9"
          />
          <path
            d="M9 9.5L13 12L9 14.5V9.5Z"
            fill="currentColor"
          />
        </svg>
      </span>
      <span className="text-xl font-extrabold tracking-tight text-[#030712]">
        Mer<span className="text-[#4C6FFF]">kat</span>
      </span>
    </Link>
  );
}
