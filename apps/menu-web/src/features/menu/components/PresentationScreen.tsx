import Image from "next/image";
import Link from "next/link";

import type { RestaurantProfile } from "@/data/menu-repository";
import type { OpeningStatus } from "@/features/menu/domain/restaurant";
import { restaurantInitials } from "@/features/menu/domain/restaurant";

import styles from "./presentation.module.css";
import { RestaurantAvatar } from "./RestaurantAvatar";

interface Props {
  profile: RestaurantProfile;
  status: OpeningStatus | null;
}

export function PresentationScreen({ profile, status }: Props) {
  const name = profile.store.locationName ?? "Cardápio";
  const { coverUrl, logoUrl, tagline } = profile.presentation;

  return (
    <main className={styles.screen}>
      <div className={styles.cover}>
        {coverUrl && <Image src={coverUrl} alt="" fill sizes="(max-width: 600px) 100vw, 600px" preload className={styles.coverImage} />}
      </div>

      <div className={styles.identity}>
        <RestaurantAvatar logoUrl={logoUrl} initials={restaurantInitials(name)} size={112} />
        {status && (
          <p className={styles.status}>
            <span className={status.open ? styles.dotOpen : styles.dotClosed} aria-hidden="true" />
            {status.open ? `Aberto agora, fecha às ${status.closesAt}` : "Fechado agora"}
          </p>
        )}
        <h1 className={styles.name}>{name}</h1>
        {tagline && <p className={styles.tagline}>{tagline}</p>}
      </div>

      <div className={styles.action}>
        <Link href={`/${profile.id}/menu`} className={styles.cta}>
          Ver cardápio
        </Link>
      </div>
    </main>
  );
}
