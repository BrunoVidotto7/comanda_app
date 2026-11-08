import styles from "./states.module.css";

export function MenuSkeleton() {
  return (
    <div className={styles.page} role="status" aria-label="Carregando o cardápio">
      <div className={styles.profile}>
        <div className={styles.circle} style={{ width: 88, height: 88 }} />
        <div className={styles.bar} style={{ width: "40%" }} />
        <div className={styles.bar} style={{ width: "65%" }} />
      </div>
      <div className={styles.stories}>
        {[0, 1, 2, 3].map((i) => (
          <div key={i} className={styles.circle} style={{ width: 66, height: 66 }} />
        ))}
      </div>
      <div className={styles.grid}>
        {[0, 1, 2, 3, 4, 5].map((i) => (
          <div key={i} className={styles.gridCell} />
        ))}
      </div>
    </div>
  );
}

export function ProductSkeleton() {
  return (
    <div className={styles.page} role="status" aria-label="Carregando o produto">
      <div className={styles.photo} />
      <div className={styles.body}>
        <div className={styles.bar} style={{ width: "60%", height: 22 }} />
        <div className={styles.bar} style={{ width: "90%" }} />
        <div className={styles.bar} style={{ width: "75%" }} />
      </div>
    </div>
  );
}

export function PresentationSkeleton() {
  return (
    <div className={styles.center} role="status" aria-label="Carregando">
      <div className={styles.circle} style={{ width: 112, height: 112 }} />
    </div>
  );
}
