import type { Menu, MenuCategory, MenuOption, MenuOptionGroup, MenuProduct } from "./menu.ts";
import { formatPrice } from "./restaurant.ts";

/** Identifies the product in the URL. The contract identifies entities by type and id together. */
export const productSlug = (product: Pick<MenuProduct, "id" | "type">) =>
  `${product.type.toLowerCase()}-${product.id}`;

function findInCategory(category: MenuCategory, slug: string): { product: MenuProduct; categoryName: string } | null {
  const product = category.products.find((p) => productSlug(p) === slug);
  if (product) return { product, categoryName: category.name };
  for (const subcategory of category.subcategories) {
    const found = findInCategory(subcategory, slug);
    if (found) return found;
  }
  return null;
}

export function findProduct(menu: Menu, slug: string): { product: MenuProduct; categoryName: string | null } | null {
  for (const category of menu.categories) {
    const found = findInCategory(category, slug);
    if (found) return found;
  }
  const loose = menu.looseProducts.find((p) => productSlug(p) === slug);
  return loose ? { product: loose, categoryName: null } : null;
}

export function productPriceLabel(product: MenuProduct): string {
  const price = formatPrice(product.price);
  return product.priceIsFrom ? `a partir de ${price}` : price;
}

/** Price label, or "Esgotado" when the product is unavailable. */
export const productStatusLabel = (product: MenuProduct) =>
  product.available ? productPriceLabel(product) : "Esgotado";

export function groupHint(group: MenuOptionGroup): string {
  if (group.min === group.max) return `escolha ${group.min}`;
  return group.min > 0 ? `de ${group.min} a ${group.max}` : `até ${group.max}`;
}

export function optionPriceLabel(option: MenuOption, group: MenuOptionGroup): string {
  if (!option.available) return "Esgotado";
  if (group.modifierType === "SIZE") return formatPrice(option.extraPrice);
  if (option.extraPrice === 0) return group.isComboChoice ? "incluso" : "grátis";
  return `+ ${formatPrice(option.extraPrice)}`;
}

export interface ProductTag {
  label: string;
  /** Information the customer must not miss, such as allergens. */
  warning: boolean;
}

export function productTags(product: MenuProduct): ProductTag[] {
  return [
    ...(product.ageRestriction ? [{ label: `Maiores de ${product.ageRestriction} anos`, warning: true }] : []),
    ...(product.calories ? [{ label: `${product.calories} kcal`, warning: false }] : []),
    ...product.dietaryTags.map((tag) => ({ label: tag, warning: false })),
    ...product.allergens.map((tag) => ({ label: `Contém ${tag.toLowerCase()}`, warning: true })),
  ];
}
