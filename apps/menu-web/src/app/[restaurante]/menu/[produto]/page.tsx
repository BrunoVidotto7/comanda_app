import type { Metadata } from "next";
import { notFound } from "next/navigation";

import { ProductDetail } from "@/features/menu/components/ProductDetail";
import { cameFromMenu, menuHref } from "@/features/menu/domain/menu-url";
import { productPageInfo } from "@/features/menu/domain/page-info";
import { findProduct } from "@/features/menu/domain/product-detail";
import { restaurantSummary } from "@/features/menu/domain/restaurant";
import { loadMenu } from "@/features/menu/load-menu";

export const dynamic = "force-dynamic";

async function loadProduct(restaurantId: string, slug: string) {
  const loaded = await loadMenu(restaurantId);
  const found = loaded && findProduct(loaded.menu, decodeURIComponent(slug));
  return found ? { ...found, profile: loaded.profile } : null;
}

export async function generateMetadata({ params }: PageProps<"/[restaurante]/menu/[produto]">): Promise<Metadata> {
  const { restaurante, produto } = await params;
  const found = await loadProduct(restaurante, produto);
  return found ? productPageInfo(found.product, restaurantSummary(found.profile)) : {};
}

export default async function ProductPage({ params, searchParams }: PageProps<"/[restaurante]/menu/[produto]">) {
  const [{ restaurante, produto }, query] = await Promise.all([params, searchParams]);
  const found = await loadProduct(restaurante, produto);
  if (!found) notFound();

  return (
    <ProductDetail
      product={found.product}
      categoryName={found.categoryName}
      menuHref={menuHref(restaurante, query)}
      cameFromMenu={cameFromMenu(query)}
    />
  );
}
