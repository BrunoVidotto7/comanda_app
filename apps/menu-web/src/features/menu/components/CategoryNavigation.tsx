import Image from "next/image";

import type { MenuCategory, MenuImage } from "@/features/menu/domain/menu";

import { AllCategoriesIcon, PhotoIcon } from "./icons";
import styles from "./categories.module.css";

interface Props {
  categories: MenuCategory[];
  activeId: string | null;
  onSelect: (id: string | null) => void;
}

function Story({
  label,
  image,
  active,
  isAll,
  onClick,
}: {
  label: string;
  image: MenuImage | null;
  active: boolean;
  isAll?: boolean;
  onClick: () => void;
}) {
  return (
    <button type="button" className={styles.story} aria-pressed={active} onClick={onClick}>
      <span className={active ? styles.storyRingActive : styles.storyRing}>
        <span className={styles.storyInner}>
          {image ? (
            <Image src={image.url} alt="" fill sizes="66px" className={styles.cover} />
          ) : isAll ? (
            <AllCategoriesIcon />
          ) : (
            <PhotoIcon size={22} />
          )}
        </span>
      </span>
      <span className={active ? styles.storyLabelActive : styles.storyLabel}>{label}</span>
    </button>
  );
}

export function CategoryStories({ categories, activeId, onSelect }: Props) {
  return (
    <nav aria-label="Categorias" className={styles.stories}>
      <Story label="Todos" image={null} isAll active={activeId === null} onClick={() => onSelect(null)} />
      {categories.map((category) => (
        <Story
          key={category.id}
          label={category.name}
          image={category.image}
          active={activeId === category.id}
          onClick={() => onSelect(category.id)}
        />
      ))}
    </nav>
  );
}

export function CategoryChips({ categories, activeId, onSelect }: Props) {
  const chips = [{ id: null, name: "Todos" }, ...categories];
  return (
    <nav aria-label="Categorias" className={styles.chips}>
      {chips.map((chip) => (
        <button
          key={chip.id ?? "todos"}
          type="button"
          aria-pressed={activeId === chip.id}
          className={activeId === chip.id ? styles.chipActive : styles.chip}
          onClick={() => onSelect(chip.id)}
        >
          {chip.name}
        </button>
      ))}
    </nav>
  );
}
