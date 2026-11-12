import type { MenuProduct } from "./menu.ts";
import type { RestaurantSummary } from "./restaurant.ts";

/** Title and description shown in the browser tab and when a link is shared. */
export interface PageInfo {
  title: string;
  description: string;
}

const restaurantDescription = (restaurant: RestaurantSummary) =>
  restaurant.tagline ?? `Cardápio digital de ${restaurant.name}.`;

export const presentationPageInfo = (restaurant: RestaurantSummary): PageInfo => ({
  title: restaurant.name,
  description: restaurantDescription(restaurant),
});

export const menuPageInfo = (restaurant: RestaurantSummary): PageInfo => ({
  title: `Cardápio · ${restaurant.name}`,
  description: restaurantDescription(restaurant),
});

export const productPageInfo = (
  product: Pick<MenuProduct, "name" | "description">,
  restaurant: RestaurantSummary,
): PageInfo => ({
  title: `${product.name} · ${restaurant.name}`,
  description: product.description ?? restaurantDescription(restaurant),
});
