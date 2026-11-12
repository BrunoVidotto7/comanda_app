"use client";

import { MoonIcon, SunIcon } from "./icons";
import styles from "./top-bar.module.css";

function toggleTheme() {
  const next = document.documentElement.dataset.theme === "light" ? "dark" : "light";
  document.documentElement.dataset.theme = next;
  try {
    localStorage.setItem("comanda-theme", next);
  } catch {
    // Without available storage, the theme only applies to this visit.
  }
}

export function ThemeToggle() {
  return (
    <button type="button" className={styles.iconButton} aria-label="Alternar tema claro e escuro" onClick={toggleTheme}>
      <span className={styles.showInDark}><SunIcon /></span>
      <span className={styles.showInLight}><MoonIcon /></span>
    </button>
  );
}
