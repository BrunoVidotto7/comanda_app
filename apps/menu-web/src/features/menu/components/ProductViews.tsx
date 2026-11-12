"use client";

import Image from "next/image";
import Link from "next/link";
import type { ReactNode } from "react";
import { useState } from "react";

import type { MenuSection } from "@/features/menu/domain/browse";
import type { MenuImage, MenuProduct } from "@/features/menu/domain/menu";
import { productPriceLabel, productStatusLabel } from "@/features/menu/domain/product-detail";
import type { RestaurantSummary } from "@/features/menu/domain/restaurant";

import { PhotoIcon } from "./icons";
import styles from "./product-views.module.css";
import { RestaurantAvatar } from "./RestaurantAvatar";
import { SoldOutOverlay } from "./SoldOutOverlay";

const EAGER_IMAGES = 6;
const EAGER_FEED_IMAGES = 2;
const LONG_DESCRIPTION = 80;

interface ViewProps {
  sections: MenuSection[];
  productHref: (product: MenuProduct) => string;
}

/** Pairs each section with the position of its first product across all sections. */
function withPositions(sections: MenuSection[]) {
  let start = 0;
  return sections.map((section) => {
    const entry = { section, start };
    start += section.products.length;
    return entry;
  });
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

function ProductPrice({ product }: { product: MenuProduct }) {
  return <span className={product.available ? styles.price : styles.soldOutLabel}>{productStatusLabel(product)}</span>;
}

/** Sections with a title and a list of products, shared by the grid and list modes. */
function ProductSections({
  sections,
  mode,
  listClassName,
  renderItem,
}: {
  sections: MenuSection[];
  mode: string;
  listClassName: string;
  renderItem: (product: MenuProduct, position: number) => ReactNode;
}) {
  return withPositions(sections).map(({ section, start }) => (
    <section key={section.id} aria-labelledby={`${mode}-${section.id}`}>
      <h2 id={`${mode}-${section.id}`} className={styles.sectionTitle}>{section.name}</h2>
      <ul className={listClassName}>{section.products.map((product, index) => renderItem(product, start + index))}</ul>
    </section>
  ));
}

export function ProductGrid({ sections, productHref }: ViewProps) {
  return (
    <ProductSections
      sections={sections}
      mode="grade"
      listClassName={styles.grid}
      renderItem={(product, position) => (
        <li key={product.id} className={styles.gridItem}>
          <Link href={productHref(product)} className={styles.gridLink}>
            <ProductPhoto
              image={product.images[0]}
              sizes="(max-width: 600px) 34vw, 200px"
              eager={position < EAGER_IMAGES}
              iconSize={26}
            />
            <div className={styles.gridCaption}>
              <span className={styles.gridName}>{product.name}</span>
              <span className={styles.gridPrice}>{productPriceLabel(product)}</span>
            </div>
            {!product.available && <SoldOutOverlay />}
          </Link>
        </li>
      )}
    />
  );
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
  return (
    <div className={styles.feed}>
      {withPositions(sections).flatMap(({ section, start }) =>
        section.products.map((product, index) => (
          <article key={`${section.id}-${product.id}`} className={styles.post}>
            <div className={styles.postHeader}>
              <RestaurantAvatar logoUrl={restaurant.logoUrl} initials={restaurant.initials} size={36} />
              <span className={styles.postMeta}>
                <strong>{restaurant.handle}</strong>
                <span className={styles.muted}>{section.name}</span>
              </span>
            </div>
            <Link href={productHref(product)} className={styles.postPhoto} aria-label={`Ver detalhes de ${product.name}`}>
              <ProductPhoto
                image={product.images[0]}
                sizes="(max-width: 600px) 100vw, 600px"
                eager={start + index < EAGER_FEED_IMAGES}
                iconSize={40}
              />
              {!product.available && <SoldOutOverlay />}
            </Link>
            <div className={styles.postBody}>
              <div className={styles.postTitle}>
                <h2>{product.name}</h2>
                <ProductPrice product={product} />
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
  return (
    <ProductSections
      sections={sections}
      mode="lista"
      listClassName={styles.list}
      renderItem={(product, position) => (
        <li key={product.id} className={styles.listItem}>
          <Link href={productHref(product)} className={styles.listLink}>
            <div className={styles.listPhoto}>
              <ProductPhoto image={product.images[0]} sizes="72px" eager={position < EAGER_IMAGES} iconSize={22} />
            </div>
            <div className={styles.listBody}>
              <h3>{product.name}</h3>
              {product.description && <p className={styles.listDescription}>{product.description}</p>}
              <ProductPrice product={product} />
            </div>
          </Link>
        </li>
      )}
    />
  );
}
