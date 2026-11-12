import Image from "next/image";

import styles from "./avatar.module.css";

interface Props {
  logoUrl: string | null;
  initials: string;
  size: number;
}

/** Restaurant logo with a highlight ring, or the initials when there is no logo. */
export function RestaurantAvatar({ logoUrl, initials, size }: Props) {
  return (
    <div className={styles.ring} style={{ width: size, height: size }}>
      <div className={styles.inner} style={{ fontSize: size * 0.3 }}>
        {logoUrl ? (
          <Image src={logoUrl} alt="" fill sizes={`${size}px`} className={styles.logo} />
        ) : (
          <span aria-hidden="true">{initials}</span>
        )}
      </div>
    </div>
  );
}
