import styles from "@/features/menu/components/states.module.css";

export default function NotFound() {
  return (
    <main className={styles.message}>
      <h1>Página não encontrada</h1>
      <p>Confira o endereço ou leia novamente o QR Code da mesa.</p>
    </main>
  );
}
