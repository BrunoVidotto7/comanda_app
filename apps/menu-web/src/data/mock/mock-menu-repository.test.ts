import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";
import { describe, test } from "node:test";

import type { IMenuResponse, IPosEntity, PosEntityLink } from "../contracts.ts";
import { createMockMenuRepository } from "./mock-menu-repository.ts";

const repository = createMockMenuRepository();
const sourceDir = "../../contracts/fixtures/restaurants";
const restaurantIds = readdirSync(sourceDir);

function assertLinksExist(links: PosEntityLink[], known: Set<string>, where: string) {
  for (const link of links) {
    assert.ok(known.has(`${link.type}:${link.id}`), `${where}: link ${link.type}:${link.id} inexistente`);
  }
}

describe("MockMenuRepository", () => {
  test("isola o cardápio de cada restaurante", async () => {
    const first = await repository.getMenu("chill-burger");
    const second = await repository.getMenu("bar-da-praca");
    assert.ok(first && second);
    assert.notDeepEqual(first.root, second.root);
  });

  test("retorna null para restaurante desconhecido", async () => {
    assert.equal(await repository.getMenu("nao-existe"), null);
    assert.equal(await repository.getRestaurant("nao-existe"), null);
  });

  test("retorna o perfil do restaurante", async () => {
    const profile = await repository.getRestaurant("chill-burger");
    assert.equal(profile?.id, "chill-burger");
    assert.equal(profile?.store.locationName, "Chill Burger");
  });

  test("simula falha quando configurado", async () => {
    const failing = createMockMenuRepository({ shouldFail: true });
    await assert.rejects(failing.getMenu("chill-burger"));
  });
});

describe("fixtures seguem o checklist da seção 10 do MODELS.md", () => {
  test("existem pelo menos dois restaurantes", () => {
    assert.ok(restaurantIds.length >= 2);
  });

  for (const id of restaurantIds) {
    const menu = JSON.parse(readFileSync(`${sourceDir}/${id}/menu.json`, "utf8")) as IMenuResponse;
    const known = new Set(menu.entities.map((e) => `${e.type}:${e.id}`));
    const asItem = (e: IPosEntity) => e as IPosEntity & { price?: number; available?: boolean };

    test(`${id}: type + id são únicos`, () => {
      assert.equal(known.size, menu.entities.length);
    });

    test(`${id}: ids não contêm ::`, () => {
      assert.ok(menu.entities.every((e) => !e.id.includes("::")));
    });

    test(`${id}: todos os links apontam para entidades existentes`, () => {
      assertLinksExist(menu.root, known, "root");
      for (const entity of menu.entities) assertLinksExist(entity.links, known, entity.id);
    });

    test(`${id}: grupos e swap sells têm opções`, () => {
      const groups = menu.entities.filter((e) =>
        ["MODIFIERS", "COMBO_MAIN", "COMBO_SIDE", "SWAP_SELL"].includes(e.type),
      );
      assert.ok(groups.every((g) => g.links.some((l) => l.type === "ITEM" || l.type === "SIZED_ITEM")));
    });

    test(`${id}: itens têm preço e disponibilidade`, () => {
      const items = menu.entities.filter((e) => ["ITEM", "SIZED_ITEM", "COMBO_MEAL"].includes(e.type));
      assert.ok(items.every((e) => typeof asItem(e).price === "number" && typeof asItem(e).available === "boolean"));
    });

    test(`${id}: a cópia usada pela aplicação está sincronizada`, () => {
      for (const file of ["menu.json", "profile.json"]) {
        assert.equal(
          readFileSync(`src/data/mock/fixtures/restaurants/${id}/${file}`, "utf8"),
          readFileSync(`${sourceDir}/${id}/${file}`, "utf8"),
          `${file} desatualizado: rode node scripts/sync-fixtures.mjs`,
        );
      }
    });

    test(`${id}: as imagens citadas existem em public`, () => {
      const profile = JSON.parse(readFileSync(`${sourceDir}/${id}/profile.json`, "utf8"));
      const urls = [
        ...menu.entities.filter((e) => e.type === "IMAGE").map((e) => (e as IPosEntity & { url: string }).url),
        ...[profile.presentation.logoUrl, profile.presentation.coverUrl].filter(Boolean),
      ];
      for (const url of urls) assert.ok(readFileSync(`public${url}`).length > 0, url);
    });
  }
});
