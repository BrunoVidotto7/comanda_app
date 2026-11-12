import type { IMenuResponse, IStoreConfigurationResponse } from "./contracts.ts";

/**
 * PROVISIONAL: identification and visual data do not exist in the Models.
 * See the gaps in docs/BACKEND_INTEGRATION.md.
 */
export interface RestaurantPresentation {
  tagline: string | null;
  logoUrl: string | null;
  coverUrl: string | null;
  /** The restaurant's IANA time zone, such as "America/Sao_Paulo". */
  timeZone: string | null;
}

export interface RestaurantProfile {
  id: string;
  store: IStoreConfigurationResponse;
  presentation: RestaurantPresentation;
}

/** Access to the menu data. Returns `null` when the restaurant does not exist and rejects on failure. */
export interface MenuRepository {
  getRestaurant(restaurantId: string): Promise<RestaurantProfile | null>;
  getMenu(restaurantId: string): Promise<IMenuResponse | null>;
}
