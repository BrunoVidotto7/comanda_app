"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import type { MouseEvent } from "react";

import { ChevronLeftIcon } from "./icons";
import styles from "./top-bar.module.css";

/** Goes back through history when coming from the menu, to keep the scroll position. */
export function BackLink({ href, cameFromMenu }: { href: string; cameFromMenu: boolean }) {
  const router = useRouter();

  function handleClick(event: MouseEvent) {
    if (cameFromMenu && window.history.length > 1) {
      event.preventDefault();
      router.back();
    }
  }

  return (
    <Link href={href} className={styles.iconButton} aria-label="Voltar ao cardápio" onClick={handleClick}>
      <ChevronLeftIcon />
    </Link>
  );
}
