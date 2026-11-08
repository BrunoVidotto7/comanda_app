import barDaPracaMenu from "./fixtures/restaurants/bar-da-praca/menu.json" with { type: "json" };
import barDaPracaProfile from "./fixtures/restaurants/bar-da-praca/profile.json" with { type: "json" };
import chillBurgerMenu from "./fixtures/restaurants/chill-burger/menu.json" with { type: "json" };
import chillBurgerProfile from "./fixtures/restaurants/chill-burger/profile.json" with { type: "json" };

// Arquivos gerados por scripts/sync-fixtures.mjs a partir de contracts/fixtures.
export const fixtures: Record<string, { menu: unknown; profile: unknown }> = {
  "bar-da-praca": { menu: barDaPracaMenu, profile: barDaPracaProfile },
  "chill-burger": { menu: chillBurgerMenu, profile: chillBurgerProfile },
};
