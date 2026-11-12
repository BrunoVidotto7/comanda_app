import type { MenuRepository } from "./menu-repository.ts";
import { createMockMenuRepository } from "./mock/mock-menu-repository.ts";

// Single swap point: the real implementation will replace the mock here.
export const menuRepository: MenuRepository = createMockMenuRepository({
  delayMs: Number(process.env.MOCK_DELAY_MS ?? 0),
  shouldFail: process.env.MOCK_FAIL === "1",
});
