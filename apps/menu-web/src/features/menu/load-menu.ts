import { menuRepository } from "@/data";
import { venueNow } from "@/features/menu/domain/restaurant";
import { resolveMenu } from "@/features/menu/domain/resolve-menu";

/** Loads the profile and the menu already resolved at the restaurant's time. Returns `null` if it does not exist. */
export async function loadMenu(restaurantId: string) {
  const [profile, response] = await Promise.all([
    menuRepository.getRestaurant(restaurantId),
    menuRepository.getMenu(restaurantId),
  ]);
  if (!profile || !response) return null;
  return { profile, menu: resolveMenu(response, { now: venueNow(profile.presentation.timeZone) }) };
}
