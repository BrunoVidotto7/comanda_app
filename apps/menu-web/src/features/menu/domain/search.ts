import type { Menu, MenuCategory, MenuProduct } from "./menu.ts";

const normalize = (text: string) =>
  text.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase().trim();

function filterCategory(category: MenuCategory, term: string): MenuCategory | null {
  if (normalize(category.name).includes(term)) return category;

  const products = filterProducts(category.products, term);
  const subcategories = category.subcategories.flatMap((sub) => filterCategory(sub, term) ?? []);
  return products.length || subcategories.length ? { ...category, products, subcategories } : null;
}

function filterProducts(products: MenuProduct[], term: string): MenuProduct[] {
  return products.filter((product) => normalize(product.name).includes(term));
}

/** Mantém o que corresponde à busca pelo nome do prato ou da categoria. */
export function filterMenu(menu: Menu, query: string): Menu {
  const term = normalize(query);
  if (!term) return menu;
  return {
    categories: menu.categories.flatMap((category) => filterCategory(category, term) ?? []),
    looseProducts: filterProducts(menu.looseProducts, term),
  };
}
