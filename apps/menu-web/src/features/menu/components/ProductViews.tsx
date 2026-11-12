"use client";

import Image from "next/image";
import Link from "next/link";
import { useState } from "react";

import type { MenuSection } from "@/features/menu/domain/browse";
import type { MenuImage, MenuProduct } from "@/features/menu/domain/menu";
import { productPriceLabel } from "@/features/menu/domain/product-detail";
import type { RestaurantSummary } from "@/features/menu/domain/restaurant";

import { PhotoIcon } from "./icons";
import styles from "./menu.module.css";
import { RestaurantAvatar } from "./RestaurantAvatar";

const EAGER_IMAGES = 6;
const LONG_DESCRIPTION = 80;

interface ViewProps {
  sections: MenuSection[];
  productHref: (product: MenuProduct) => string;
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

export function ProductGrid({ sections, productHref }: ViewProps) {
  let position = 0;
  return sections.map((section) => (
    <section key={section.id} aria-labelledby={`grade-${section.id}`}>
      <h2 id={`grade-${section.id}`} className={styles.sectionTitle}>{section.name}</h2>
      <ul className={styles.grid}>
        {section.products.map((product) => (
          <li key={product.id} className={styles.gridItem}>
            <Link href={productHref(product)} className={styles.gridLink}>
              <ProductPhoto
                image={product.images[0]}
                sizes="(max-width: 600px) 34vw, 200px"
                eager={position++ < EAGER_IMAGES}
                iconSize={26}
              />
              <div className={styles.gridCaption}>
                <span className={styles.gridName}>{product.name}</span>
                <span className={styles.gridPrice}>{productPriceLabel(product)}</span>
              </div>
              {!product.available && <SoldOutOverlay />}
            </Link>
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

export function ProductFeed({ sections, productHref, restaurant }: ViewProps & { restaurant: RestaurantSummary }) {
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
            <Link href={productHref(product)} className={styles.postPhoto} aria-label={`Ver detalhes de ${product.name}`}>
              <ProductPhoto image={product.images[0]} sizes="(max-width: 600px) 100vw, 600px" eager={position++ < 2} iconSize={40} />
              {!product.available && <SoldOutOverlay />}
            </Link>
            <div className={styles.postBody}>
              <div className={styles.postTitle}>
                <h2>{product.name}</h2>
                <span className={product.available ? styles.price : styles.soldOutLabel}>
                  {product.available ? productPriceLabel(product) : "Esgotado"}
                </span>
              </div>
              {product.description && <FeedDescription text={product.description} />}
              <Link href={productHref(product)} className={styles.detailsLink}>
                {product.groups.length > 0 ? "Ver adicionais e detalhes" : "Ver detalhes"}
              </Link>
            </div>
          </article>
        )),
      )}
    </div>
  );
}

export function ProductList({ sections, productHref }: ViewProps) {
  let position = 0;
  return sections.map((section) => (
    <section key={section.id} aria-labelledby={`lista-${section.id}`}>
      <h2 id={`lista-${section.id}`} className={styles.sectionTitle}>{section.name}</h2>
      <ul className={styles.list}>
        {section.products.map((product) => (
          <li key={product.id} className={styles.listItem}>
            <Link href={productHref(product)} className={styles.listLink}>
              <div className={styles.listPhoto}>
                <ProductPhoto image={product.images[0]} sizes="72px" eager={position++ < EAGER_IMAGES} iconSize={22} />
              </div>
              <div className={styles.listBody}>
                <h3>{product.name}</h3>
                {product.description && <p className={styles.listDescription}>{product.description}</p>}
                <span className={product.available ? styles.price : styles.soldOutLabel}>
                  {product.available ? productPriceLabel(product) : "Esgotado"}
                </span>
              </div>
            </Link>
          </li>
        ))}
      </ul>
    </section>
  ));
}
