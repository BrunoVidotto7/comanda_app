import type { Menu, MenuCategory, MenuProduct } from "./menu.ts";

export type ViewMode = "grade" | "feed" | "lista";

export interface MenuSection {
  id: string;
  name: string;
  products: MenuProduct[];
}

const VIEW_MODES: readonly string[] = ["grade", "feed", "lista"];

export function parseViewMode(value: string | null): ViewMode {
  return value && VIEW_MODES.includes(value) ? (value as ViewMode) : "grade";
}

export function parseCategoryId(value: string | null, menu: Menu): string | null {
  return menu.categories.some((category) => category.id === value) ? value : null;
}

function categorySections(category: MenuCategory): MenuSection[] {
  const own = category.products.length
    ? [{ id: category.id, name: category.name, products: category.products }]
    : [];
  return [...own, ...category.subcategories.flatMap(categorySections)];
}

/** Builds the sections shown for the selected category, or for the whole menu. */
export function selectSections(menu: Menu, categoryId: string | null): MenuSection[] {
  if (categoryId) {
    return menu.categories.filter((c) => c.id === categoryId).flatMap(categorySections);
  }
  const loose = menu.looseProducts.length
    ? [{ id: "loose", name: "Outros itens", products: menu.looseProducts }]
    : [];
  return [...menu.categories.flatMap(categorySections), ...loose];
}

/** Counts each product once, even when it appears in more than one section. */
export function countSectionProducts(sections: MenuSection[]): number {
  return new Set(sections.flatMap((section) => section.products.map((p) => p.id))).size;
}

export const countProducts = (menu: Menu) => countSectionProducts(selectSections(menu, null));
