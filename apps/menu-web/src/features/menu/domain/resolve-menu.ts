import type {
  DayOfWeek,
  IMenuResponse,
  IPosEntity,
  IPosEntityImage,
  IPosEntityItem,
  IPosEntityModifier,
  IPosEntitySection,
  IPosEntitySectionHours,
  PosEntityType,
} from "../../../data/contracts.ts";
import { classifyTags } from "./dietary-tags.ts";
import type { Menu, MenuCategory, MenuImage, MenuOption, MenuOptionGroup, MenuProduct } from "./menu.ts";

const PRODUCT_TYPES: PosEntityType[] = ["ITEM", "SIZED_ITEM", "COMBO_MEAL"];
const OPTION_TYPES: PosEntityType[] = ["ITEM", "SIZED_ITEM"];
const DAYS: DayOfWeek[] = ["SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY"];
const NOT_OFFERED = 0;

type Path = ReadonlySet<string>;

const entityKey = (type: PosEntityType, id: string) => `${type}:${id}`;
const toMinutes = (time: string) => {
  const [hours, minutes] = time.split(":").map(Number);
  return hours * 60 + minutes;
};

function isWithinWindow(window: IPosEntitySectionHours, now: Date): boolean {
  const today = DAYS[now.getDay()];
  const yesterday = DAYS[(now.getDay() + 6) % 7];
  const current = now.getHours() * 60 + now.getMinutes();
  const open = toMinutes(window.open);
  const close = toMinutes(window.close);

  if (open <= close) return window.dayOfWeek === today && current >= open && current < close;
  // A janela atravessa a meia-noite.
  return (window.dayOfWeek === today && current >= open) || (window.dayOfWeek === yesterday && current < close);
}

function isScheduledNow(hours: IPosEntitySectionHours[] | null | undefined, now: Date): boolean {
  return !hours?.length || hours.some((window) => isWithinWindow(window, now));
}

const dineInPrice = (item: IPosEntityItem) => item.dineInPriceOverride ?? item.price;

const sizeGroupsFirst = (groups: MenuOptionGroup[]) => [
  ...groups.filter((g) => g.modifierType === "SIZE"),
  ...groups.filter((g) => g.modifierType !== "SIZE"),
];

/** Converte o grafo do contrato (seção 5) na árvore usada pelas telas, para pedidos DINEIN. */
export function resolveMenu(response: IMenuResponse, { now }: { now: Date }): Menu {
  const entities = new Map(response.entities.map((e) => [entityKey(e.type, e.id), e]));

  function follow<T extends IPosEntity>(
    links: IPosEntity["links"],
    types: PosEntityType[],
    path: Path,
  ): { entity: T; path: Path }[] {
    return links.flatMap((link) => {
      const key = entityKey(link.type, link.id);
      const entity = entities.get(key);
      if (!entity || !types.includes(link.type) || path.has(key)) return [];
      return [{ entity: entity as T, path: new Set(path).add(key) }];
    });
  }

  function images(entity: IPosEntity): MenuImage[] {
    return follow<IPosEntityImage>(entity.links, ["IMAGE"], new Set()).map(({ entity: image }) => ({
      url: image.url,
      alt: image.altText ?? image.name,
    }));
  }

  function options(links: IPosEntity["links"], path: Path): MenuOption[] {
    return follow<IPosEntityItem>(links, OPTION_TYPES, path)
      .filter(({ entity }) => entity.dineinFlag !== NOT_OFFERED)
      .map(({ entity, path: optionPath }) => ({
        id: entity.id,
        name: entity.name,
        extraPrice: dineInPrice(entity),
        available: entity.available,
        defaultQuantity: entity.defaultQuantity ?? 0,
        minChoices: entity.minChoices ?? 0,
        maxChoices: entity.maxChoices ?? 1,
        nestedGroups: groups(entity, ["MODIFIERS"], optionPath),
      }));
  }

  function sizeGroup(entity: IPosEntity, path: Path): MenuOptionGroup[] {
    if (entity.type !== "SIZED_ITEM") return [];
    const sizes = options(entity.links, path);
    if (sizes.length === 0) return [];
    return [{ id: `${entity.id}-sizes`, name: "Escolha o tamanho", min: 1, max: 1, modifierType: "SIZE", options: sizes }];
  }

  function groups(entity: IPosEntity, types: PosEntityType[], path: Path): MenuOptionGroup[] {
    const linked = follow<IPosEntityModifier>(entity.links, types, path).flatMap(({ entity: group, path: groupPath }) => {
      const groupOptions = options(group.links, groupPath);
      if (groupOptions.length === 0) return [];
      return [{
        id: group.id,
        name: group.name,
        min: group.min,
        max: group.max,
        modifierType: group.modifierType ?? ("MODI" as const),
        options: groupOptions,
      }];
    });
    return sizeGroupsFirst([...sizeGroup(entity, path), ...linked]);
  }

  function fromPrice(sizes: MenuOption[]): number {
    const available = sizes.filter((s) => s.available);
    return Math.min(...(available.length ? available : sizes).map((s) => s.extraPrice));
  }

  function product({ entity, path }: { entity: IPosEntityItem; path: Path }): MenuProduct | null {
    if (entity.dineinFlag === NOT_OFFERED) return null;

    const productGroups = groups(entity, ["MODIFIERS", "COMBO_MAIN", "COMBO_SIDE"], path);
    const isSized = entity.type === "SIZED_ITEM";
    if (isSized && !productGroups.some((g) => g.id === `${entity.id}-sizes`)) return null;
    const sizes = productGroups.find((g) => g.id === `${entity.id}-sizes`)?.options ?? [];

    return {
      id: entity.id,
      name: entity.name,
      description: entity.description ?? null,
      price: isSized ? fromPrice(sizes) : dineInPrice(entity),
      priceIsFrom: isSized,
      available: entity.available,
      images: images(entity),
      plu: entity.plu ?? null,
      calories: entity.calories ?? null,
      alcoholic: entity.alcoholic ?? false,
      ageRestriction: entity.ageRestriction ?? null,
      ...classifyTags(entity.allergens),
      groups: productGroups,
    };
  }

  const products = (links: IPosEntity["links"], path: Path) =>
    follow<IPosEntityItem>(links, PRODUCT_TYPES, path).flatMap((linked) => product(linked) ?? []);

  function category({ entity, path }: { entity: IPosEntitySection; path: Path }): MenuCategory | null {
    if (entity.available === false || !isScheduledNow(entity.availableHours, now)) return null;

    const categoryProducts = products(entity.links, path);
    const subcategories = follow<IPosEntitySection>(entity.links, ["CATEGORY"], path).flatMap(
      (linked) => category(linked) ?? [],
    );
    if (categoryProducts.length === 0 && subcategories.length === 0) return null;

    return {
      id: entity.id,
      name: entity.name,
      description: entity.description ?? null,
      image: images(entity)[0] ?? null,
      products: categoryProducts,
      subcategories,
    };
  }

  return {
    categories: follow<IPosEntitySection>(response.root, ["CATEGORY"], new Set()).flatMap(
      (linked) => category(linked) ?? [],
    ),
    looseProducts: products(response.root, new Set()),
  };
}
