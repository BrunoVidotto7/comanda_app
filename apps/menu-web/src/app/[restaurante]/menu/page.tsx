import { notFound } from "next/navigation";

import { MenuBrowser } from "@/features/menu/components/MenuBrowser";
import { restaurantHandle, restaurantInitials } from "@/features/menu/domain/restaurant";
import { loadMenu } from "@/features/menu/load-menu";

export const dynamic = "force-dynamic";

export default async function MenuPage({ params }: PageProps<"/[restaurante]/menu">) {
  const { restaurante } = await params;
  const loaded = await loadMenu(restaurante);
  if (!loaded) notFound();

  const { profile, menu } = loaded;
  const name = profile.store.locationName ?? "Cardápio";

  return (
    <MenuBrowser
      menu={menu}
      restaurant={{
        id: profile.id,
        name,
        handle: restaurantHandle(name),
        initials: restaurantInitials(name),
        tagline: profile.presentation.tagline,
        logoUrl: profile.presentation.logoUrl,
      }}
    />
  );
}
