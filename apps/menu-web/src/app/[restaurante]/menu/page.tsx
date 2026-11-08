import { notFound } from "next/navigation";

import { menuRepository } from "@/data";
import { MenuBrowser } from "@/features/menu/components/MenuBrowser";
import { restaurantHandle, restaurantInitials, venueNow } from "@/features/menu/domain/restaurant";
import { resolveMenu } from "@/features/menu/domain/resolve-menu";

export const dynamic = "force-dynamic";

export default async function MenuPage({ params }: PageProps<"/[restaurante]/menu">) {
  const { restaurante } = await params;
  const [profile, response] = await Promise.all([
    menuRepository.getRestaurant(restaurante),
    menuRepository.getMenu(restaurante),
  ]);
  if (!profile || !response) notFound();

  const name = profile.store.locationName ?? "Cardápio";

  return (
    <MenuBrowser
      menu={resolveMenu(response, { now: venueNow(profile.presentation.timeZone) })}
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
