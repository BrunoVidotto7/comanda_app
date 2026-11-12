import type { ReactNode } from "react";

import styles from "./top-bar.module.css";

interface Props {
  /** Usually the back button. */
  start: ReactNode;
  title: string;
  end?: ReactNode;
}

export function TopBar({ start, title, end }: Props) {
  return (
    <header className={styles.topBar}>
      {start}
      <span className={styles.handle}>{title}</span>
      {end}
    </header>
  );
}
