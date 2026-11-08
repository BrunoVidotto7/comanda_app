import type { IMenuResponse, IStoreConfigurationResponse } from "./contracts.ts";

/**
 * PROVISÓRIO: identificação e dados visuais não existem nos Models.
 * Ver lacunas em docs/BACKEND_INTEGRATION.md.
 */
export interface RestaurantPresentation {
  tagline: string | null;
  logoUrl: string | null;
  coverUrl: string | null;
  /** Fuso IANA do restaurante, como "America/Sao_Paulo". */
  timeZone: string | null;
}

export interface RestaurantProfile {
  id: string;
  store: IStoreConfigurationResponse;
  presentation: RestaurantPresentation;
}

/** Acesso aos dados do cardápio. Retorna `null` quando o restaurante não existe e rejeita em caso de falha. */
export interface MenuRepository {
  getRestaurant(restaurantId: string): Promise<RestaurantProfile | null>;
  getMenu(restaurantId: string): Promise<IMenuResponse | null>;
}
