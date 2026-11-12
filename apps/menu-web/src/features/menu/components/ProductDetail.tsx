import type { MenuOptionGroup, MenuProduct } from "@/features/menu/domain/menu";
import { groupHint, optionPriceLabel, productPriceLabel } from "@/features/menu/domain/product-detail";

import { BackLink } from "./BackLink";
import { ImageCarousel } from "./ImageCarousel";
import menuStyles from "./menu.module.css";
import styles from "./product.module.css";

interface Props {
  product: MenuProduct;
  categoryName: string | null;
  menuHref: string;
  cameFromMenu: boolean;
}

function OptionGroup({ group, nested = false }: { group: MenuOptionGroup; nested?: boolean }) {
  return (
    <section className={nested ? styles.nestedGroup : styles.group}>
      <div className={styles.groupHeader}>
        <h2>{group.name}</h2>
        <span className={styles.hint}>{groupHint(group)}</span>
      </div>
      <ul className={styles.options}>
        {group.options.map((option) => (
          <li key={option.id} className={styles.option}>
            <div className={styles.optionRow}>
              <span className={option.available ? undefined : styles.unavailable}>
                {option.name}
                {option.available && option.maxChoices > 1 && (
                  <span className={styles.hint}> (até {option.maxChoices})</span>
                )}
              </span>
              <span className={option.available ? styles.optionPrice : styles.soldOutBadge}>
                {optionPriceLabel(option, group)}
              </span>
            </div>
            {option.nestedGroups.map((nestedGroup) => (
              <OptionGroup key={nestedGroup.id} group={nestedGroup} nested />
            ))}
          </li>
        ))}
      </ul>
    </section>
  );
}

function RemovableIngredients({ group }: { group: MenuOptionGroup }) {
  return (
    <section className={styles.group}>
      <div className={styles.groupHeader}>
        <h2>{group.name}</h2>
        <span className={styles.hint}>podem ser retirados</span>
      </div>
      <p className={styles.ingredients}>{group.options.map((option) => option.name).join(", ")}</p>
    </section>
  );
}

export function ProductDetail({ product, categoryName, menuHref, cameFromMenu }: Props) {
  const hasTags =
    product.calories || product.ageRestriction || product.allergens.length > 0 || product.dietaryTags.length > 0;

  return (
    <article className={styles.page}>
      <header className={menuStyles.topBar}>
        <BackLink href={menuHref} cameFromMenu={cameFromMenu} />
        <span className={menuStyles.handle}>{categoryName ?? "Cardápio"}</span>
      </header>

      <ImageCarousel images={product.images} soldOut={!product.available} />

      <div className={styles.body}>
        <div className={styles.title}>
          <h1>{product.name}</h1>
          <span className={product.available ? styles.price : styles.soldOutPrice}>
            {product.available ? productPriceLabel(product) : "Esgotado"}
          </span>
        </div>

        {product.description && <p className={styles.description}>{product.description}</p>}

        {hasTags && (
          <ul className={styles.tags}>
            {product.ageRestriction && <li className={styles.tagWarning}>Maiores de {product.ageRestriction} anos</li>}
            {product.calories && <li className={styles.tag}>{product.calories} kcal</li>}
            {product.dietaryTags.map((tag) => <li key={tag} className={styles.tag}>{tag}</li>)}
            {product.allergens.map((tag) => <li key={tag} className={styles.tagWarning}>Contém {tag.toLowerCase()}</li>)}
          </ul>
        )}

        {product.groups.map((group) =>
          group.modifierType === "INGR" ? (
            <RemovableIngredients key={group.id} group={group} />
          ) : (
            <OptionGroup key={group.id} group={group} />
          ),
        )}

        <p className={styles.note}>Gostou? Peça ao garçom.</p>
      </div>
    </article>
  );
}
