"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useEffect, useMemo, useRef, useState } from "react";

import { countProducts, parseCategoryId, parseViewMode, selectSections } from "@/features/menu/domain/browse";
import type { ViewMode } from "@/features/menu/domain/browse";
import type { Menu } from "@/features/menu/domain/menu";

import { CategoryChips, CategoryStories } from "./CategoryNavigation";
import { ChevronLeftIcon } from "./icons";
import styles from "./menu.module.css";
import { ProductFeed, ProductGrid, ProductList } from "./ProductViews";
import { RestaurantAvatar } from "./RestaurantAvatar";
import { ThemeToggle } from "./ThemeToggle";
import { ViewModeTabs } from "./ViewModeTabs";

export interface RestaurantSummary {
  id: string;
  name: string;
  handle: string;
  initials: string;
  tagline: string | null;
  logoUrl: string | null;
}

interface Props {
  menu: Menu;
  restaurant: RestaurantSummary;
}

function setSearchParam(key: string, value: string | null) {
  const params = new URLSearchParams(window.location.search);
  if (value) params.set(key, value);
  else params.delete(key);
  const query = params.toString();
  window.history.replaceState(null, "", query ? `?${query}` : window.location.pathname);
}

export function MenuBrowser({ menu, restaurant }: Props) {
  const searchParams = useSearchParams();
  const view = parseViewMode(searchParams.get("modo"));
  const categoryId = parseCategoryId(searchParams.get("categoria"), menu);
  const sections = useMemo(() => selectSections(menu, categoryId), [menu, categoryId]);

  const storiesRef = useRef<HTMLDivElement>(null);
  const contentRef = useRef<HTMLDivElement>(null);
  const [isCompact, setIsCompact] = useState(false);

  useEffect(() => {
    if (!storiesRef.current) return;
    const observer = new IntersectionObserver(([entry]) => setIsCompact(!entry.isIntersecting));
    observer.observe(storiesRef.current);
    return () => observer.disconnect();
  }, []);

  const selectCategory = (id: string | null) => setSearchParam("categoria", id);
  const selectFromCompactBar = (id: string | null) => {
    selectCategory(id);
    contentRef.current?.scrollIntoView();
  };
  const selectView = (mode: ViewMode) => setSearchParam("modo", mode === "grade" ? null : mode);

  const isEmpty = menu.categories.length === 0 && menu.looseProducts.length === 0;

  return (
    <div className={styles.page}>
      <header className={styles.topBar}>
        <Link href={`/${restaurant.id}`} className={styles.iconButton} aria-label="Voltar para a apresentação">
          <ChevronLeftIcon />
        </Link>
        <span className={styles.handle}>{restaurant.handle}</span>
        <ThemeToggle />
      </header>

      <section className={styles.profile}>
        <div className={styles.profileRow}>
          <RestaurantAvatar logoUrl={restaurant.logoUrl} initials={restaurant.initials} size={88} />
          <dl className={styles.stats}>
            <div>
              <dd>{countProducts(menu)}</dd>
              <dt>itens</dt>
            </div>
            <div>
              <dd>{menu.categories.length}</dd>
              <dt>categorias</dt>
            </div>
          </dl>
        </div>
        <div className={styles.bio}>
          <h1>{restaurant.name}</h1>
          {restaurant.tagline && <p className={styles.muted}>{restaurant.tagline}</p>}
          <p>Para pedir, chame o garçom.</p>
        </div>
      </section>

      {isEmpty ? (
        <p className={styles.empty}>Este cardápio ainda não tem itens disponíveis.</p>
      ) : (
        <>
          <div ref={storiesRef}>
            <CategoryStories categories={menu.categories} activeId={categoryId} onSelect={selectCategory} />
          </div>

          {isCompact && (
            <div className={styles.compactBar}>
              <CategoryChips categories={menu.categories} activeId={categoryId} onSelect={selectFromCompactBar} />
              <ViewModeTabs active={view} onSelect={selectView} compact />
            </div>
          )}

          <ViewModeTabs active={view} onSelect={selectView} />

          <div ref={contentRef} className={styles.content}>
            {view === "grade" && <ProductGrid sections={sections} />}
            {view === "feed" && <ProductFeed sections={sections} restaurant={restaurant} />}
            {view === "lista" && <ProductList sections={sections} />}
          </div>
        </>
      )}
    </div>
  );
}
