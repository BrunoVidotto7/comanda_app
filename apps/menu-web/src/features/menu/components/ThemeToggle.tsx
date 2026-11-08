"use client";

import { MoonIcon, SunIcon } from "./icons";
import styles from "./menu.module.css";

function toggleTheme() {
  const next = document.documentElement.dataset.theme === "light" ? "dark" : "light";
  document.documentElement.dataset.theme = next;
  try {
    localStorage.setItem("comanda-theme", next);
  } catch {
    // Sem armazenamento disponível, o tema vale apenas para esta visita.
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
