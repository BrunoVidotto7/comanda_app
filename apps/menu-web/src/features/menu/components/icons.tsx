import type { ReactNode } from "react";

function Icon({ size = 22, children }: { size?: number; children: ReactNode }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      {children}
    </svg>
  );
}

export const ChevronLeftIcon = () => <Icon size={24}><path d="m15 18-6-6 6-6" /></Icon>;

export const SearchIcon = () => <Icon size={18}><circle cx="11" cy="11" r="7" /><path d="m20 20-3.5-3.5" /></Icon>;

export const CloseIcon = () => <Icon size={18}><path d="M6 6l12 12M18 6 6 18" /></Icon>;

export const GridIcon =() => <Icon><rect x="3" y="3" width="18" height="18" rx="1" /><path d="M9 3v18M15 3v18M3 9h18M3 15h18" /></Icon>;

export const FeedIcon = () => <Icon><rect x="4" y="3" width="16" height="18" rx="2" /></Icon>;

export const ListIcon = () => <Icon><rect x="3" y="4" width="5" height="5" rx="1" /><rect x="3" y="15" width="5" height="5" rx="1" /><path d="M11 6.5h10M11 17.5h10" /></Icon>;

export const SunIcon = () => <Icon size={24}><circle cx="12" cy="12" r="4" /><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4" /></Icon>;

export const MoonIcon = () => <Icon size={24}><path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z" /></Icon>;

export const PhotoIcon = ({ size }: { size: number }) => <Icon size={size}><rect x="3" y="5" width="18" height="14" rx="2" /><circle cx="9" cy="10" r="1.6" /><path d="m21 16-5-5-8 8" /></Icon>;

export const AllCategoriesIcon = () => <Icon size={24}><rect x="3" y="3" width="7" height="7" rx="1" /><rect x="14" y="3" width="7" height="7" rx="1" /><rect x="3" y="14" width="7" height="7" rx="1" /><rect x="14" y="14" width="7" height="7" rx="1" /></Icon>;
