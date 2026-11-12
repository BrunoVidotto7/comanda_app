import type { ReactNode } from "react";

import type { ViewMode } from "@/features/menu/domain/browse";

import { FeedIcon, GridIcon, ListIcon } from "./icons";
import styles from "./view-modes.module.css";

const MODES: { id: ViewMode; label: string; icon: ReactNode }[] = [
  { id: "grade", label: "Grade", icon: <GridIcon /> },
  { id: "feed", label: "Um por vez", icon: <FeedIcon /> },
  { id: "lista", label: "Lista", icon: <ListIcon /> },
];

interface Props {
  active: ViewMode;
  onSelect: (mode: ViewMode) => void;
  compact?: boolean;
}

export function ViewModeTabs({ active, onSelect, compact = false }: Props) {
  return (
    <div role="group" aria-label="Modo de visualização" className={compact ? styles.modesCompact : styles.modes}>
      {MODES.map((mode) => (
        <button
          key={mode.id}
          type="button"
          aria-label={mode.label}
          aria-pressed={active === mode.id}
          className={active === mode.id ? styles.modeActive : styles.mode}
          onClick={() => onSelect(mode.id)}
        >
          {mode.icon}
        </button>
      ))}
    </div>
  );
}
