import { notFound } from "next/navigation";

import { ProductDetail } from "@/features/menu/components/ProductDetail";
import { findProduct } from "@/features/menu/domain/product-detail";
import { loadMenu } from "@/features/menu/load-menu";

export const dynamic = "force-dynamic";

const PRESERVED_PARAMS = ["categoria", "modo", "busca"];

export default async function ProductPage({ params, searchParams }: PageProps<"/[restaurante]/menu/[produto]">) {
  const [{ restaurante, produto }, query] = await Promise.all([params, searchParams]);
  const loaded = await loadMenu(restaurante);
  const found = loaded && findProduct(loaded.menu, decodeURIComponent(produto));
  if (!found) notFound();

  const back = new URLSearchParams();
  for (const key of PRESERVED_PARAMS) {
    const value = query[key];
    if (typeof value === "string") back.set(key, value);
  }
  const backQuery = back.toString();

  return (
    <ProductDetail
      product={found.product}
      categoryName={found.categoryName}
      menuHref={`/${restaurante}/menu${backQuery ? `?${backQuery}` : ""}`}
      cameFromMenu={query.voltar === "1"}
    />
  );
}
