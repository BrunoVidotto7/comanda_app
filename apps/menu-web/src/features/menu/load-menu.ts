import { cache } from "react";

import { menuRepository } from "@/data";
import { venueNow } from "@/features/menu/domain/restaurant";
import { resolveMenu } from "@/features/menu/domain/resolve-menu";

/**
 * Loaders shared by each page and its metadata. `cache` keeps a single query per request, so
 * generateMetadata and the page do not load the same data twice.
 */
export const loadRestaurant = cache((restaurantId: string) => menuRepository.getRestaurant(restaurantId));

/** Loads the profile and the menu already resolved at the restaurant's time. Returns `null` if it does not exist. */
export const loadMenu = cache(async (restaurantId: string) => {
  const [profile, response] = await Promise.all([
    loadRestaurant(restaurantId),
    menuRepository.getMenu(restaurantId),
  ]);
  if (!profile || !response) return null;
  return { profile, menu: resolveMenu(response, { now: venueNow(profile.presentation.timeZone) }) };
});
