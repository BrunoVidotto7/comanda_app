"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useDeferredValue, useEffect, useMemo, useRef, useState } from "react";

import { countProducts, parseCategoryId, parseViewMode, selectSections } from "@/features/menu/domain/browse";
import type { ViewMode } from "@/features/menu/domain/browse";
import type { Menu, MenuProduct } from "@/features/menu/domain/menu";
import { productSlug } from "@/features/menu/domain/product-detail";
import { filterMenu } from "@/features/menu/domain/search";

import { CategoryChips, CategoryStories } from "./CategoryNavigation";
import { ChevronLeftIcon } from "./icons";
import styles from "./menu.module.css";
import { ProductFeed, ProductGrid, ProductList } from "./ProductViews";
import { RestaurantAvatar } from "./RestaurantAvatar";
import { SearchBox } from "./SearchBox";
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
  const [query, setQuery] = useState(() => searchParams.get("busca") ?? "");
  const deferredQuery = useDeferredValue(query);

  const visibleMenu = useMemo(() => filterMenu(menu, deferredQuery), [menu, deferredQuery]);
  const view = parseViewMode(searchParams.get("modo"));
  const categoryId = parseCategoryId(searchParams.get("categoria"), visibleMenu);
  const sections = useMemo(() => selectSections(visibleMenu, categoryId), [visibleMenu, categoryId]);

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
  const changeQuery = (value: string) => {
    setQuery(value);
    setSearchParam("busca", value.trim() ? value : null);
  };

  const productHref = (product: MenuProduct) => {
    const params = new URLSearchParams(searchParams);
    params.set("voltar", "1");
    return `/${restaurant.id}/menu/${encodeURIComponent(productSlug(product))}?${params}`;
  };

  const isSearching = query.trim() !== "";
  const hasItems = menu.categories.length > 0 || menu.looseProducts.length > 0;
  const hasResults = sections.length > 0;
  const resultCount = new Set(sections.flatMap((section) => section.products.map((product) => product.id))).size;

  return (
    <div className={styles.page}>
      <header className={styles.topBar}>
        <Link href={`/${restaurant.id}`} className={styles.iconButton} aria-label="Voltar para a apresentação">
          <ChevronLeftIcon />
        </Link>
        <span className={styles.handle}>{restaurant.handle}</span>
        <ThemeToggle />
      </header>

      {!isSearching && (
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
      )}

      {!hasItems && <p className={styles.empty}>Este cardápio ainda não tem itens disponíveis.</p>}

      {hasItems && <SearchBox value={query} onChange={changeQuery} />}

      <div ref={storiesRef}>
        {hasResults && <CategoryStories categories={visibleMenu.categories} activeId={categoryId} onSelect={selectCategory} />}
      </div>

      {hasItems && !hasResults && (
        <div className={styles.empty}>
          <p>Nenhum item encontrado para “{query.trim()}”. Tente outro nome.</p>
          <button type="button" className={styles.clearButton} onClick={() => changeQuery("")}>
            Limpar busca
          </button>
        </div>
      )}

      {hasResults && (
        <>
          {isCompact && (
            <div className={styles.compactBar}>
              <CategoryChips categories={visibleMenu.categories} activeId={categoryId} onSelect={selectFromCompactBar} />
              <ViewModeTabs active={view} onSelect={selectView} compact />
            </div>
          )}

          <ViewModeTabs active={view} onSelect={selectView} />

          {isSearching && (
            <p className={styles.resultCount} role="status">
              {resultCount === 1 ? "1 item" : `${resultCount} itens`} para “{query.trim()}”
            </p>
          )}

          <div ref={contentRef} className={styles.content}>
            {view === "grade" && <ProductGrid sections={sections} productHref={productHref} />}
            {view === "feed" && <ProductFeed sections={sections} productHref={productHref} restaurant={restaurant} />}
            {view === "lista" && <ProductList sections={sections} productHref={productHref} />}
          </div>
        </>
      )}
    </div>
  );
}
