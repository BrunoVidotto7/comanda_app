import { menuRepository } from "@/data";
import { venueNow } from "@/features/menu/domain/restaurant";
import { resolveMenu } from "@/features/menu/domain/resolve-menu";

/** Carrega o perfil e o cardápio já resolvido no horário do restaurante. Retorna `null` se ele não existir. */
export async function loadMenu(restaurantId: string) {
  const [profile, response] = await Promise.all([
    menuRepository.getRestaurant(restaurantId),
    menuRepository.getMenu(restaurantId),
  ]);
  if (!profile || !response) return null;
  return { profile, menu: resolveMenu(response, { now: venueNow(profile.presentation.timeZone) }) };
}
