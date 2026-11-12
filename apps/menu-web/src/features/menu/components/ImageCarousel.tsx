"use client";

import Image from "next/image";
import { useState } from "react";
import type { UIEvent } from "react";

import type { MenuImage } from "@/features/menu/domain/menu";

import { PhotoIcon } from "./icons";
import styles from "./product.module.css";
import { SoldOutOverlay } from "./SoldOutOverlay";

export function ImageCarousel({ images, soldOut }: { images: MenuImage[]; soldOut: boolean }) {
  const [current, setCurrent] = useState(0);

  function handleScroll(event: UIEvent<HTMLDivElement>) {
    const { scrollLeft, clientWidth } = event.currentTarget;
    setCurrent(Math.round(scrollLeft / clientWidth));
  }

  return (
    <div className={styles.carousel}>
      {images.length === 0 ? (
        <div className={styles.noPhoto}>
          <PhotoIcon size={44} />
        </div>
      ) : (
        <div className={styles.slides} onScroll={handleScroll} tabIndex={images.length > 1 ? 0 : undefined} aria-label={images.length > 1 ? "Fotos do produto" : undefined} role={images.length > 1 ? "group" : undefined}>
          {images.map((image, index) => (
            <div key={image.url + index} className={styles.slide}>
              <Image src={image.url} alt={image.alt} fill sizes="(max-width: 600px) 100vw, 600px" preload={index === 0} className={styles.slideImage} />
            </div>
          ))}
        </div>
      )}
      {images.length > 1 && (
        <span className={styles.counter} aria-hidden="true">
          {current + 1}/{images.length}
        </span>
      )}
      {soldOut && <SoldOutOverlay large />}
    </div>
  );
}
