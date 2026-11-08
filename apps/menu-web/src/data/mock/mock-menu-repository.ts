import type { IMenuResponse } from "../contracts.ts";
import type { MenuRepository, RestaurantProfile } from "../menu-repository.ts";
import { fixtures } from "./fixtures.ts";

export interface MockOptions {
  /** Latência simulada, para exercitar os estados de carregamento. */
  delayMs?: number;
  /** Faz toda consulta falhar, para exercitar os estados de erro. */
  shouldFail?: boolean;
}

export function createMockMenuRepository({ delayMs = 0, shouldFail = false }: MockOptions = {}): MenuRepository {
  async function simulate<T>(read: () => T): Promise<T> {
    if (delayMs > 0) await new Promise((resolve) => setTimeout(resolve, delayMs));
    if (shouldFail) throw new Error("Falha simulada ao carregar os dados.");
    return read();
  }

  return {
    getRestaurant: (restaurantId) =>
      simulate(() => {
        const fixture = fixtures[restaurantId];
        return fixture ? ({ id: restaurantId, ...(fixture.profile as object) } as RestaurantProfile) : null;
      }),
    getMenu: (restaurantId) => simulate(() => (fixtures[restaurantId]?.menu as IMenuResponse | undefined) ?? null),
  };
}
