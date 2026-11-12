export const stripAccents = (text: string) => text.normalize("NFD").replace(/[̀-ͯ]/g, "");

/** A count with the noun in the singular or the plural. */
export const countLabel = (count: number, singular: string, plural: string) =>
  count === 1 ? `1 ${singular}` : `${count} ${plural}`;
