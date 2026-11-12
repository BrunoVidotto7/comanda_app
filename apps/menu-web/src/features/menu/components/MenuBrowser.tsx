"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useDeferredValue, useEffect, useMemo, useRef, useState } from "react";

import {
  countProducts,
  countSectionProducts,
  parseCategoryId,
  parseViewMode,
  selectSections,
} from "@/features/menu/domain/browse";
import type { ViewMode } from "@/features/menu/domain/browse";
import type { Menu, MenuProduct } from "@/features/menu/domain/menu";
import { MENU_PARAMS, productHref as buildProductHref, withParam } from "@/features/menu/domain/menu-url";
import type { RestaurantSummary } from "@/features/menu/domain/restaurant";
import { filterMenu } from "@/features/menu/domain/search";
import { countLabel } from "@/features/menu/domain/text";

import { CategoryChips, CategoryStories } from "./CategoryNavigation";
import { ChevronLeftIcon } from "./icons";
import styles from "./menu.module.css";
import { ProductFeed, ProductGrid, ProductList } from "./ProductViews";
import { RestaurantAvatar } from "./RestaurantAvatar";
import { SearchBox } from "./SearchBox";
import { ThemeToggle } from "./ThemeToggle";
import topBarStyles from "./top-bar.module.css";
import { TopBar } from "./TopBar";
import { ViewModeTabs } from "./ViewModeTabs";

interface Props {
  menu: Menu;
  restaurant: RestaurantSummary;
}

/** Updates the URL without a new request; `useSearchParams` follows the change. */
function setSearchParam(key: string, value: string | null) {
  const query = withParam(window.location.search, key, value);
  window.history.replaceState(null, "", query ? `?${query}` : window.location.pathname);
}

export function MenuBrowser({ menu, restaurant }: Props) {
  const searchParams = useSearchParams();
  const [query, setQuery] = useState(() => searchParams.get(MENU_PARAMS.search) ?? "");
  const deferredQuery = useDeferredValue(query);

  const visibleMenu = useMemo(() => filterMenu(menu, deferredQuery), [menu, deferredQuery]);
  const view = parseViewMode(searchParams.get(MENU_PARAMS.view));
  const categoryId = parseCategoryId(searchParams.get(MENU_PARAMS.category), visibleMenu);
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

  const selectCategory = (id: string | null) => setSearchParam(MENU_PARAMS.category, id);
  const selectFromCompactBar = (id: string | null) => {
    selectCategory(id);
    contentRef.current?.scrollIntoView();
  };
  const selectView = (mode: ViewMode) => setSearchParam(MENU_PARAMS.view, mode === "grade" ? null : mode);
  const changeQuery = (value: string) => {
    setQuery(value);
    setSearchParam(MENU_PARAMS.search, value.trim() ? value : null);
  };

  const productHref = (product: MenuProduct) =>
    buildProductHref(restaurant.id, product, new URLSearchParams(searchParams));

  const isSearching = query.trim() !== "";
  const hasItems = menu.categories.length > 0 || menu.looseProducts.length > 0;
  const hasResults = sections.length > 0;

  return (
    <div className={styles.page}>
      <TopBar
        start={
          <Link href={`/${restaurant.id}`} className={topBarStyles.iconButton} aria-label="Voltar para a apresentação">
            <ChevronLeftIcon />
          </Link>
        }
        title={restaurant.handle}
        end={<ThemeToggle />}
      />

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
              {countLabel(countSectionProducts(sections), "item", "itens")} para “{query.trim()}”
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
