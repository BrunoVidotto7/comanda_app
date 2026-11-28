# comanda_app: integration with the Core API

Date: 2026-11-28. Status: draft, waiting for approval.

Related designs, one per repository and owner:

- This file: QR menu and waiter app changes (Luiz).
- `../core-api/specs/2026-11-28-waiter-app-design.md`: Core API changes and the waiter contract (Bruno).
- `../totem-comanda/docs/specs/2026-11-28-waiter-app-support-design.md`: shared contract, kitchen and back office changes (Kai).

## 1. Intent

Phase 6 was blocked on one question: which API the apps use. The answer is the Core API (`../core-api`), the back end the totem already runs on. The apps serve one store, the same as the totem. This design replaces the mocks with real implementations at the swap points that already exist, so the screens barely change.

- `apps/menu-web`: the guest opens the QR code and sees the real menu.
- `apps/waiter-mobile`: the waiter or cashier signs in, sees every table (free or occupied), sends orders to a table's open check, and closes the check by picking how it was paid. The orders reach the totem's kitchen screen.

## 2. Goals, non-goals, anti-goals

Goals:

- menu-web reads the store and the active menu from the Core API.
- The QR menu shows allergen traces ("Pode conter") and says when allergens were not declared, so an empty list never reads as safe.
- Every waiter-mobile repository gets an HTTP implementation, and the screens keep working with it.
- Two visible changes in the app: a grid of every table, free or occupied; and a payment method choice when closing a check.
- The review screen and the check show totals priced by the API.
- The mocks stay, for tests and for running without the API.

Non-goals:

- Several restaurants. The apps serve one store.
- Ordering by the guest.
- Charging money, split payment, bill splitting, cancelling sent orders or lines.
- Staff management.
- Keeping the session after the app closes (decision 018 stays).
- Offline mode.

Anti-goals:

- The app as the source of a price or a total.
- Screens that call HTTP directly. Only repositories do.
- A BFF between the app and the API.

## 3. Constraints

- Waiter contract: `../core-api/contract/waiter.yaml` (owned by Bruno and Luiz). It reuses schemas from the shared contract, `../totem-comanda/contract/openapi.yaml`.
- menu-web uses three operations of the shared contract: `authenticateDevice`, `getDeviceConfig` and `getActiveMenu`.
- DTOs are written by hand (decision 005), in both apps.
- Libraries only when used (decision 006). The app adds `http`. The web uses `fetch`, with no library.
- The API sends money as BRL with 2 decimals. The app keeps `int` cents inside and converts at the DTO, `(value * 100).round()`.
- Errors are `application/problem+json`; switch on `code`.
- Branch flow of decision 014.

## 4. Approaches considered

Decided with Bruno; the backend design has the full table.

| Decision | Options | Picked |
|:--|:--|:--|
| Where the waiter operations live | (A) a waiter contract in the Core API repository; (B) the totem's shared contract | (A): Bruno and Luiz own it, so app changes do not need Kai's approval |
| How the QR menu reads the menu | (a) the website's server signs in as a device and uses existing operations; (b) a new public endpoint | (a): no API change |
| How the app reaches the API | (a) directly, with a staff token; (b) through a BFF | (a): a BFF adds a service with no gain |

## 5. menu-web

- A new `MenuRepository` implementation over the Core API, picked in `src/data/index.ts` when `CORE_API_URL` is set. Without it, the mock stays. (My call: development, tests and screenshots keep working without the API.)
- Server-only environment variables: `CORE_API_URL`, `CORE_API_DEVICE_ID`, `CORE_API_DEVICE_SECRET` and `RESTAURANT_SLUG`. The token and the secret never reach the browser: the repository runs only in server code.
- Sign-in: `POST /v2/devices/auth`. Keep the token in memory on the server. On `401`, sign in again once and retry.
- `getRestaurant(slug)`: a slug other than `RESTAURANT_SLUG` returns `null` (the not-found page). Otherwise `GET /v2/devices/me/config` builds the profile:
  - `store` from `config.store` (`locationName`, `phone`, `email`, `liveFlag`, `hours`).
  - `presentation.logoUrl` from `store.logo`, and `presentation.timeZone` from `store.timezone`.
  - `presentation.tagline` and `presentation.coverUrl` are `null`, because the API has no such fields. The presentation screen must look right without them.
- `getMenu(slug)`: `GET /v2/menus/active?language=pt-BR`. Extra fields (`menuId`, `validUntil`, `badges`, `displayPrice`) are ignored. `404 NO_ACTIVE_MENU` means the store is closed now: the page shows that state, not an error or the not-found page. The builder picks how (an empty menu with the existing opening status is one way).
- No HTTP cache: `fetch` with `cache: "no-store"`, so an item the kitchen marks "Acabou" shows at once. React `cache()` per request stays.
- Pictures: `IMAGE.url` and `store.logo` are paths like `/media/<file>` on the API. A route handler at `src/app/media/[...path]/route.ts` reads `CORE_API_URL` at run time and passes the request on, as the totem does (`../totem-comanda/apps/web/src/app/media/[...path]/route.ts`). A `next.config.ts` rewrite is fixed at build time, so one build could not serve two environments. Relative paths keep working with `next/image`, as in decision 010.
- The API already resolves text to pt-BR and sends sections outside their hours with `available: false`. `resolveMenu` handles both, so it does not change.
- Allergens: show `allergenTraces` as "Pode conter: ...", and when `allergensDeclared` is `false`, show "Alergênicos não informados" instead of an empty list. Add both fields to `src/data/contracts.ts`.
- Tests: mapping tests for the new repository with a fake `fetch` (`node:test`), including the `401` retry, `NO_ACTIVE_MENU` and the allergen states.

## 6. waiter-mobile

### 6.1 Wiring

- `--dart-define=CORE_API_URL=...` selects the real repositories in `lib/app/providers.dart`. Without it, the mocks stay (same reason as the web).
- A small API client in `lib/core/api/`: base URL, bearer token from the session, JSON, and problem+json turned into one exception with `status` and `code`. It uses `http`.
- `401` on any call signs the user out and returns to login. There is no refresh; the token lasts 12 hours.
- `loginHintProvider` returns `null` with the real API.

### 6.2 Repositories

| Interface | Operation | Notes |
|:--|:--|:--|
| `AuthRepository.signIn` | `staffLogin` | `UserSession`: `userId` = `staff.id`, `displayName`, `role` (`WAITER` → waiter, `CASHIER` → cashier), `restaurantName` = `store.locationName`, `restaurantId` = a fixed opaque value (one store). `401 INVALID_CREDENTIALS` → `InvalidCredentialsException`. |
| `AuthRepository.signOut` | none | Drops the token. |
| `TableRepository.tableExists` | `listWaiterTables` | True when the number is in the list. |
| `TableRepository.listTables` (new) | `listWaiterTables` | Every table, with its open check summary when occupied. |
| `CatalogRepository.getMenu` | `getWaiterMenu` | `PosMenuDto` already reads this shape, and `resolveAt` does not change. `404 NO_ACTIVE_MENU` gets its own message. |
| `OrderRepository.priceOrder` (new) | `priceTableOrder` | Totals for the review screen. |
| `OrderRepository.submitOrder` | `sendTableOrder` | One `Idempotency-Key` per send, reused when the same send is retried. Answers `SubmittedOrder`. |
| `CheckRepository.getOpenChecks` | `listOpenChecks` | |
| `CheckRepository.getCheck` | `getTableCheck` | `404 CHECK_NOT_FOUND` → `null`. |
| `CheckRepository.closeCheck` | `closeTableCheck` | Takes the payment method and the total shown. `409 CHECK_CHANGED` reloads the check and tells the user to check the new total. `404 CHECK_NOT_FOUND` → `CheckNotFoundException`. |

No active menu is `404 NO_ACTIVE_MENU` on `getWaiterMenu` and `422 NO_ACTIVE_MENU` on pricing and sending. All three show the same message.

### 6.3 From an order line to the API

- Each `OrderLine` becomes one `OrderItem` with its full quantity. (The kiosk sends one line per unit; one line per `OrderLine` is simpler, the API multiplies by the quantity, and large tables stay under the 50-line limit.) Its options become lines in `modifiers`, linked by `uniqueId` and `parentId`, as in the kiosk's `toOrderItems` (`../totem-comanda/apps/web/src/lib/kiosk/basket.ts`).
- Ingredients: neither the default ingredients that stay nor the removed ones are sent. Only extras are sent as option lines. The line's `specialNotes` starts with "sem Tomate, sem Cebola", followed by the waiter's note, 140 characters at most (the contract limit). (My call: the check then lists only extras, not every default ingredient.) Check early with `priceTableOrder` that no ingredient group has a minimum above zero. If one does, send the kept ingredients and leave them out of the check's details by comparing with the menu.
- No price is sent. The API ignores them.

### 6.4 From the API to the screens

- `TableCheck` lines come from the check's orders: each product `CheckItem` becomes a `CheckLine`, its `modifiers` (the extras) become `details`, `specialNotes` ("sem Tomate" and the waiter's note) becomes `notes`, and totals become cents.
- `openedByPos` and the origin filter on the open tables screen go away, because this API has no POS. (My call.)
- A new `PaymentMethod` with the pt-BR labels "Dinheiro", "Pix", "Cartão de crédito" and "Cartão de débito".
- Prices on screen: the item screen and the catalog's cart bar keep a local estimate, only for display. The review screen shows the API's price. The "Pedido enviado" screen shows the check total from the send answer, because the answer has no order total. (My call.)
- `UserRole` and `canPerform` do not change: everything is allowed in V1.

### 6.5 Screens

- Tables: the "Mesas abertas" tab becomes "Mesas", a grid of every table. A free table looks neutral. An occupied one shows its total and how long it has been open. Tapping a free table starts an order; tapping an occupied one opens its check. The number search stays, and the filter becomes "Todas", "Ocupadas" and "Livres". The keypad stays the home screen (decision 017). (My call on the layout; adjust freely.)
- Review screen: calls `priceTableOrder` when it opens and after every change. "Enviar para a cozinha" stays disabled while the price loads or when it failed, so nothing is sent before the API priced it.
- Closing a check: the user must pick a payment method, with the existing choice pills widget, before "Fechar comanda".
- Messages in pt-BR for the problem codes: item sold out (`ITEM_UNAVAILABLE`), menu unavailable now (`NO_ACTIVE_MENU`), unknown table (`TABLE_NOT_FOUND`), check changed (`CHECK_CHANGED`), and no connection.

### 6.6 Tests

- Mapping tests for each real repository with `http`'s `MockClient`: the requests sent, the answers read, the problem codes and `401`.
- The existing widget and flow tests keep using the mocks. The mocks grow to match the new interfaces (tables list, payment method, pricing).
- `flutter analyze` and `flutter test` pass.

## 7. Documentation

Update `BACKEND_INTEGRATION.md` (the gaps this answers), `ARCHITECTURE.md`, `PROJECT_PLAN.md` (Phase 6 unblocked) and `PROJECT_LOG.md`. Add decisions: the Core API is the apps' API, one store, the `http` library, and table orders paid at closing.

## 8. Order of work

1. Start as soon as `../core-api/contract/waiter.yaml` exists: run a Prism mock of it (`npx @stoplight/prism-cli mock ../core-api/contract/waiter.yaml`) and build the app against it.
2. menu-web needs nothing new from the API beyond the seeded device `MENU-QR-001`.
3. Test both apps against the real API once Bruno's work lands.

## 9. Left to the builder

- File names and layout inside `data/` and `lib/core/api/`.
- The exact look of the tables grid and of the payment choice.
- Message wording.
- How the closed state shows on menu-web.

## 10. Open, not blocking

- The Core API's public address for phones and for the deployed menu-web. Production deploy is outside the Core API's current scope. Plain HTTP to a local network address is only for tests on a device, and needs Android's cleartext setting in debug builds only.
