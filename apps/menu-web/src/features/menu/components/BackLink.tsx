"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import type { MouseEvent } from "react";

import { ChevronLeftIcon } from "./icons";
import styles from "./menu.module.css";

/** Volta pelo histórico quando veio do menu, para manter a posição da rolagem. */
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
