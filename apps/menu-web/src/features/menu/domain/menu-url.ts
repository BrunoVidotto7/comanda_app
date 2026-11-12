import type { MenuProduct } from "./menu.ts";
import { productSlug } from "./product-detail.ts";

/** Menu query parameters. They stay in Portuguese, since they are part of the public URL. */
export const MENU_PARAMS = {
  category: "categoria",
  view: "modo",
  search: "busca",
  fromMenu: "voltar",
} as const;

const PRESERVED_PARAMS = [MENU_PARAMS.category, MENU_PARAMS.view, MENU_PARAMS.search];

type Query = URLSearchParams | Record<string, string | string[] | undefined>;

function read(query: Query, key: string): string | null {
  if (query instanceof URLSearchParams) return query.get(key);
  const value = query[key];
  return typeof value === "string" ? value : null;
}

function withQuery(path: string, params: URLSearchParams): string {
  const query = params.toString();
  return query ? `${path}?${query}` : path;
}

/** Menu address that restores the category, view mode and search found in `query`. */
export function menuHref(restaurantId: string, query: Query): string {
  const params = new URLSearchParams();
  for (const key of PRESERVED_PARAMS) {
    const value = read(query, key);
    if (value) params.set(key, value);
  }
  return withQuery(`/${restaurantId}/menu`, params);
}

/** Product address that keeps the current filters, so going back restores the menu. */
export function productHref(
  restaurantId: string,
  product: Pick<MenuProduct, "id" | "type">,
  current: URLSearchParams,
): string {
  const params = new URLSearchParams(current);
  params.set(MENU_PARAMS.fromMenu, "1");
  return withQuery(`/${restaurantId}/menu/${encodeURIComponent(productSlug(product))}`, params);
}

/** True when the product page was opened from the menu, so history can be used to go back. */
export const cameFromMenu = (query: Query) => read(query, MENU_PARAMS.fromMenu) === "1";

/** Query string with `key` set to `value`, or removed when `value` is empty. */
export function withParam(search: string, key: string, value: string | null): string {
  const params = new URLSearchParams(search);
  if (value) params.set(key, value);
  else params.delete(key);
  return params.toString();
}
