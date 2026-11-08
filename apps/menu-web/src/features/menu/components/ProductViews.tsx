"use client";

import Image from "next/image";
import { useState } from "react";

import type { MenuSection } from "@/features/menu/domain/browse";
import type { MenuImage, MenuProduct } from "@/features/menu/domain/menu";
import { formatPrice } from "@/features/menu/domain/restaurant";

import { PhotoIcon } from "./icons";
import type { RestaurantSummary } from "./MenuBrowser";
import styles from "./menu.module.css";
import { RestaurantAvatar } from "./RestaurantAvatar";

const EAGER_IMAGES = 6;
const LONG_DESCRIPTION = 80;

function priceLabel(product: MenuProduct): string {
  const price = formatPrice(product.price);
  return product.priceIsFrom ? `a partir de ${price}` : price;
}

function ProductPhoto({ image, sizes, eager, iconSize }: { image?: MenuImage; sizes: string; eager?: boolean; iconSize: number }) {
  if (!image) {
    return (
      <span className={styles.photoPlaceholder}>
        <PhotoIcon size={iconSize} />
      </span>
    );
  }
  return <Image src={image.url} alt={image.alt} fill sizes={sizes} loading={eager ? "eager" : "lazy"} className={styles.cover} />;
}

const SoldOutOverlay = () => <span className={styles.soldOut}>Esgotado</span>;

export function ProductGrid({ sections }: { sections: MenuSection[] }) {
  let position = 0;
  return sections.map((section) => (
    <section key={section.id} aria-labelledby={`grade-${section.id}`}>
      <h2 id={`grade-${section.id}`} className={styles.sectionTitle}>{section.name}</h2>
      <ul className={styles.grid}>
        {section.products.map((product) => (
          <li key={product.id} className={styles.gridItem}>
            <ProductPhoto
              image={product.images[0]}
              sizes="(max-width: 600px) 34vw, 200px"
              eager={position++ < EAGER_IMAGES}
              iconSize={26}
            />
            <div className={styles.gridCaption}>
              <span className={styles.gridName}>{product.name}</span>
              <span className={styles.gridPrice}>{priceLabel(product)}</span>
            </div>
            {!product.available && <SoldOutOverlay />}
          </li>
        ))}
      </ul>
    </section>
  ));
}

function FeedDescription({ text }: { text: string }) {
  const [expanded, setExpanded] = useState(false);
  const isLong = text.length > LONG_DESCRIPTION;
  return (
    <p className={styles.feedDescription}>
      {isLong && !expanded ? `${text.slice(0, LONG_DESCRIPTION).trimEnd()}...` : text}
      {isLong && !expanded && (
        <button type="button" className={styles.moreButton} onClick={() => setExpanded(true)}>
          mais
        </button>
      )}
    </p>
  );
}

export function ProductFeed({ sections, restaurant }: { sections: MenuSection[]; restaurant: RestaurantSummary }) {
  let position = 0;
  return (
    <div className={styles.feed}>
      {sections.flatMap((section) =>
        section.products.map((product) => (
          <article key={`${section.id}-${product.id}`} className={styles.post}>
            <div className={styles.postHeader}>
              <RestaurantAvatar logoUrl={restaurant.logoUrl} initials={restaurant.initials} size={36} />
              <span className={styles.postMeta}>
                <strong>{restaurant.handle}</strong>
                <span className={styles.muted}>{section.name}</span>
              </span>
            </div>
            <div className={styles.postPhoto}>
              <ProductPhoto image={product.images[0]} sizes="(max-width: 600px) 100vw, 600px" eager={position++ < 2} iconSize={40} />
              {!product.available && <SoldOutOverlay />}
            </div>
            <div className={styles.postBody}>
              <div className={styles.postTitle}>
                <h2>{product.name}</h2>
                <span className={styles.price}>{product.available ? priceLabel(product) : "Esgotado"}</span>
              </div>
              {product.description && <FeedDescription text={product.description} />}
            </div>
          </article>
        )),
      )}
    </div>
  );
}

export function ProductList({ sections }: { sections: MenuSection[] }) {
  let position = 0;
  return sections.map((section) => (
    <section key={section.id} aria-labelledby={`lista-${section.id}`}>
      <h2 id={`lista-${section.id}`} className={styles.sectionTitle}>{section.name}</h2>
      <ul className={styles.list}>
        {section.products.map((product) => (
          <li key={product.id} className={styles.listItem}>
            <div className={styles.listPhoto}>
              <ProductPhoto image={product.images[0]} sizes="72px" eager={position++ < EAGER_IMAGES} iconSize={22} />
            </div>
            <div className={styles.listBody}>
              <h3>{product.name}</h3>
              {product.description && <p className={styles.listDescription}>{product.description}</p>}
              <span className={product.available ? styles.price : styles.soldOutLabel}>
                {product.available ? priceLabel(product) : "Esgotado"}
              </span>
            </div>
          </li>
        ))}
      </ul>
    </section>
  ));
}
