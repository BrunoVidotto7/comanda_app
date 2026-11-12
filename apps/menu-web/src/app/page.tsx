import styles from "@/features/menu/components/states.module.css";

export default function Home() {
  return (
    <main className={styles.message}>
      <h1>Comanda</h1>
      <p>Para ver o cardápio, leia o QR Code disponível na mesa do restaurante.</p>
    </main>
  );
}
