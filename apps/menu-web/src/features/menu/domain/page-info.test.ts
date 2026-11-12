import assert from "node:assert/strict";
import { describe, test } from "node:test";

import { menuPageInfo, presentationPageInfo, productPageInfo } from "./page-info.ts";
import type { RestaurantSummary } from "./restaurant.ts";

const restaurant = (tagline: string | null = "Hambúrgueres artesanais"): RestaurantSummary => ({
  id: "chill-burger",
  name: "Chill Burger",
  handle: "chillburger",
  initials: "CB",
  tagline,
  logoUrl: null,
});

describe("presentationPageInfo", () => {
  test("uses the restaurant name and tagline", () => {
    assert.deepEqual(presentationPageInfo(restaurant()), {
      title: "Chill Burger",
      description: "Hambúrgueres artesanais",
    });
  });

  test("describes the menu when there is no tagline", () => {
    assert.equal(presentationPageInfo(restaurant(null)).description, "Cardápio digital de Chill Burger.");
  });
});

describe("menuPageInfo", () => {
  test("names the menu after the restaurant", () => {
    assert.deepEqual(menuPageInfo(restaurant()), {
      title: "Cardápio · Chill Burger",
      description: "Hambúrgueres artesanais",
    });
  });
});

describe("productPageInfo", () => {
  test("uses the product name and description", () => {
    assert.deepEqual(productPageInfo({ name: "Hambúrguer Clássico", description: "Pão e carne" }, restaurant()), {
      title: "Hambúrguer Clássico · Chill Burger",
      description: "Pão e carne",
    });
  });

  test("falls back to the restaurant description", () => {
    assert.equal(
      productPageInfo({ name: "Chope", description: null }, restaurant(null)).description,
      "Cardápio digital de Chill Burger.",
    );
  });
});
