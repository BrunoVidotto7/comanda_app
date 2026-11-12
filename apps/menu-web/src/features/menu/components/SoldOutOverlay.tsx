import styles from "./sold-out.module.css";

/** "Esgotado" over a product photo. */
export function SoldOutOverlay({ large = false }: { large?: boolean }) {
  return <span className={large ? `${styles.overlay} ${styles.large}` : styles.overlay}>Esgotado</span>;
}
