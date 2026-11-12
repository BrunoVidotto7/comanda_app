import { notFound } from "next/navigation";

import { ProductDetail } from "@/features/menu/components/ProductDetail";
import { cameFromMenu, menuHref } from "@/features/menu/domain/menu-url";
import { findProduct } from "@/features/menu/domain/product-detail";
import { loadMenu } from "@/features/menu/load-menu";

export const dynamic = "force-dynamic";

export default async function ProductPage({ params, searchParams }: PageProps<"/[restaurante]/menu/[produto]">) {
  const [{ restaurante, produto }, query] = await Promise.all([params, searchParams]);
  const loaded = await loadMenu(restaurante);
  const found = loaded && findProduct(loaded.menu, decodeURIComponent(produto));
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
