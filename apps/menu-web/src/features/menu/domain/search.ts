import type { Menu, MenuCategory, MenuProduct } from "./menu.ts";
import { stripAccents } from "./text.ts";

const normalize = (text: string) => stripAccents(text).toLowerCase().trim();

function filterCategory(category: MenuCategory, term: string): MenuCategory | null {
  if (normalize(category.name).includes(term)) return category;

  const products = filterProducts(category.products, term);
  const subcategories = category.subcategories.flatMap((sub) => filterCategory(sub, term) ?? []);
  return products.length || subcategories.length ? { ...category, products, subcategories } : null;
}

function filterProducts(products: MenuProduct[], term: string): MenuProduct[] {
  return products.filter((product) => normalize(product.name).includes(term));
}

/** Keeps what matches the search by dish or category name. */
export function filterMenu(menu: Menu, query: string): Menu {
  const term = normalize(query);
  if (!term) return menu;
  return {
    categories: menu.categories.flatMap((category) => filterCategory(category, term) ?? []),
    looseProducts: filterProducts(menu.looseProducts, term),
  };
}
