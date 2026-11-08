// Copia os dados mock de contracts/fixtures para as aplicações.
// Uso, na raiz do repositório: node scripts/sync-fixtures.mjs
import { cpSync, rmSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const copies = [
  ["contracts/fixtures/restaurants", "apps/menu-web/src/data/mock/fixtures/restaurants"],
  ["contracts/fixtures/images", "apps/menu-web/public/mock"],
  ["contracts/fixtures/restaurants", "apps/waiter-mobile/assets/mock/restaurants"],
];

for (const [source, target] of copies) {
  rmSync(join(root, target), { recursive: true, force: true });
  cpSync(join(root, source), join(root, target), { recursive: true });
  console.log(`${source} -> ${target}`);
}
