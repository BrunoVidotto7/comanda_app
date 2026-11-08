"use client";

import { useRouter } from "next/navigation";
import { startTransition } from "react";

import styles from "@/features/menu/components/states.module.css";

export default function RestaurantError({ reset }: { reset: () => void }) {
  const router = useRouter();

  function retry() {
    startTransition(() => {
      router.refresh();
      reset();
    });
  }

  return (
    <main className={styles.message}>
      <h1>Não foi possível carregar o cardápio</h1>
      <p>Verifique sua conexão com a internet e tente de novo.</p>
      <button type="button" className={styles.action} onClick={retry}>
        Tentar novamente
      </button>
    </main>
  );
}
