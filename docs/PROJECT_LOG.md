# Development log

## 2026-11-08 — Phase 1: analysis and planning

**Stage:** analysis of the prototype (13 screens), of `MODELS.md` and of the environment. No files created.

**Conclusions:**
- `MODELS.md` is the contract between the platform and the POS, not the applications' API.
- The Models lack user, table, preparation status, restaurant visual data and other items listed in `BACKEND_INTEGRATION.md`.

**Problems found:** the leadsfood reference page came back empty when read automatically. The prototype notes cite codes from a document that was not received.

**Project owner's decisions:** closing in the app and at the cashier; check as a single list; `DINEIN` for table orders; `included` ignored; multiple restaurants; only the "check open" state; combos and sizes in V1; placeholder photos in `Downloads\photos`.

**Pending:** definition of the applications' API (no answer); screenshots of the leadsfood reference; document with the codes D1, P3, P4, P5 and Q9.

## 2026-11-08 — Phase 2: initial monorepo structure

**Stage:** creation of the repository, the two applications and the documentation. No business features.

**Files created:**
- `README.md`, `.gitignore`, `contracts/MODELS.md`
- `docs/ARCHITECTURE.md`, `docs/PROJECT_PLAN.md`, `docs/PROJECT_LOG.md`, `docs/BACKEND_INTEGRATION.md`, `docs/decisions/README.md`
- `apps/menu-web/` (`create-next-app` 16.4.5, empty template)
- `apps/waiter-mobile/` (`flutter create`, Android and iOS)

**Files changed from the generated ones:** the web's `layout.tsx` and `page.tsx`, Flutter's `lib/main.dart` and `test/widget_test.dart`, and the application READMEs, to remove the sample content.

**Features implemented:** none, by definition of the phase. The applications show a placeholder screen.

**Technical decisions:** see `docs/decisions/README.md`. The multiple-restaurant requirement was built into the architecture.

**Validation performed:**

| Command | Result |
|:--|:--|
| `npm run lint` | No errors |
| `npx tsc --noEmit` | No errors |
| `npm run build` | Success |
| `next start` and a request to `/` | HTTP 200, content and `lang="pt-BR"` checked |
| `npm audit --omit=dev` | 0 production vulnerabilities |
| `flutter analyze` | No issues |
| `flutter test` | 1 test passed |
| `flutter run` on the Android emulator (API 37) | APK built and installed; after a clean launch, the screenshot shows the "Comanda" screen |

**Problems found:**
- `npm install` reported 8 moderate vulnerabilities, all in development dependencies; `npm audit --omit=dev` returned 0. Nothing was changed.
- `eslint@9` shows as deprecated, since it is the version that ships with `eslint-config-next` 16.4.5.
- `next build` warns about a `package-lock.json` in the `02_Projects` folder, outside this repository. The file is ignored and does not affect the build.

- On the emulator, with another Flutter app (`com.bjjtrack.bjj_class_track`) open, the screenshots showed that app's image, even though Android reported Comanda in focus and the accessibility tree contained "Comanda". The APK contains no text from the other app. After stopping the other app, without clearing data, the screenshot was correct. The exact cause was not identified; in future visual checks, other apps should be closed on the emulator.

**Not validated:** iOS build and run, which require a Mac.

**Pending:**
- Accept the Android licenses (`flutter doctor --android-licenses`). The debug build worked anyway.
- `flutter doctor` reports two `adb` binaries (SDK and Chocolatey), which may cause conflicts.
- No commit was made.

## 2026-11-08 — Analysis of the menu visual reference

**Stage:** analysis of the leadsfood page, with the project owner's permission, in a separate headless Chrome instance. Screens viewed: entry, grid, feed, list, search and the detail of one product.

**Files changed:** `docs/PROJECT_PLAN.md`, `docs/PROJECT_LOG.md`.

**Features implemented:** none.

**Technical decisions:** patterns and differences recorded in `PROJECT_PLAN.md`.

**Problems found:** the Claude in Chrome extension was not available in the session; the separate instance solved it.

**Not verified:** the reference for products with add-ons, since only one product was opened.

**Pending:** the project owner still does not have the document with the codes D1, P3, P4, P5 and Q9.

## 2026-11-08 — Phase 3A: web menu base

**Stage:** mock data, menu conversion, repository and theme. No new screens.

**Files created:**
- `contracts/fixtures/restaurants/{chill-burger,bar-da-praca}/{menu,profile}.json`, `contracts/fixtures/images/*`
- `scripts/sync-fixtures.mjs`
- `apps/menu-web/src/data/`: `contracts.ts`, `menu-repository.ts`, `index.ts`, `mock/` and synchronized copies
- `apps/menu-web/src/features/menu/domain/`: `menu.ts`, `dietary-tags.ts`, `resolve-menu.ts` and tests
- `apps/menu-web/src/styles/tokens.css`, `apps/menu-web/public/mock/*`

**Files changed:** `layout.tsx` (font, tokens and theme), `package.json` (`test` and `"type": "module"`), `tsconfig.json` (`allowImportingTsExtensions`) and the documentation.

**Features implemented:** conversion of the contract graph (categories, subcategories, hours, sizes, combos, nested groups, unavailability, loop protection), allergen classification, a mock repository isolated per restaurant, with simulated latency and failure, and tokens for both themes.

**Technical decisions:** 008 to 010 in `docs/decisions/README.md`. The mock restaurant is called Chill Burger to match the sign in the provided photo.

**Validation performed:**

| Command | Result |
|:--|:--|
| `npm test` | 50 tests passed, including example 5.20 read from `MODELS.md` and the section 10 checklist on the mocks |
| `npm run lint` | No errors |
| `npx tsc --noEmit` | No errors |
| `npm run build` | Success |
| Temporary route with repository, resolver and themes | HTTP 200; data from both restaurants and the light and dark themes checked by screenshot; route removed |

**Problems found:**
- Node warned about the module type in the tests. Solved with `"type": "module"`.
- The first crop of the logo would cut the letters inside the circle. The crop was redone.
- `tsc` failed once because of types generated for the temporary route. It passed after the next build.

**Pending:**
- The `refrigerante.jpg` photo shows a real brand; replace it before any public use.

**Commit:** Phases 1, 2 and 3A recorded in the initial commit `cab9148`, at the project owner's request.

## 2026-11-08 — Phase 3B: main menu screens

**Stage:** presentation, restaurant identification, highlights, listing and three modes.

**Files created:**
- `apps/menu-web/src/app/[restaurante]/page.tsx`, `apps/menu-web/src/app/[restaurante]/menu/page.tsx`, `apps/menu-web/src/app/icon.svg`
- `apps/menu-web/src/features/menu/components/`: `PresentationScreen`, `MenuBrowser`, `CategoryNavigation`, `ViewModeTabs`, `ProductViews`, `RestaurantAvatar`, `ThemeToggle`, `icons` and styles
- `apps/menu-web/src/features/menu/domain/`: `browse.ts`, `restaurant.ts`, `time-window.ts` and tests

**Files changed:** `resolve-menu.ts` (hours rule reused), `menu-repository.ts` and mock profiles (`timeZone`), `layout.tsx` (saved theme), the root `page.tsx`, `tokens.css` and the documentation.

**Features implemented:** presentation screen with opening status; profile-style header; category highlights with an "All" option; sticky category bar on scroll; grid, one-at-a-time and list modes; sold-out items marked; placeholder image for products without a photo; light and dark theme saved in the browser; category and mode kept in the URL.

**Technical decisions:** 011 to 013 in `docs/decisions/README.md`.

**Validation performed:**

| Check | Result |
|:--|:--|
| `npm test` | 73 tests passed |
| `npm run lint`, `npx tsc --noEmit`, `npm run build` | No errors |
| Script in headless Chrome, against the production server | Mode and category switches, page reload, theme, invalid parameters and both restaurants checked; no console errors |
| Widths of 320, 390 and 1280 px | No horizontal scrolling |
| Nonexistent restaurant | HTTP 404 |

**Problems found and solutions:**
- The name "Hambúrgueres" was cut off in the highlight. The highlight was made wider.
- The browser reported a missing favicon. `icon.svg` was created.

**Not validated:** Safari and a physical device. Validation used Chrome at phone width.

**Pending for Phase 3C:** search, product detail, add-ons, loading and error states, and a 404 page in Portuguese. For now, tapping a product opens nothing.

**Commit:** recorded on the `feature/menu-telas-principais` branch, merged into `develop`, following the flow defined in decision 014.

## 2026-11-08 — Phase 3C: search, detail and states

**Stage:** completion of the customer application.

**Files created:**
- `apps/menu-web/src/app/[restaurante]/menu/[produto]/`: `page.tsx` and `loading.tsx`
- `apps/menu-web/src/app/[restaurante]/`: `loading.tsx`, `error.tsx`, `menu/loading.tsx`
- `apps/menu-web/src/app/not-found.tsx`
- `apps/menu-web/src/features/menu/`: `load-menu.ts`, `domain/search.ts`, `domain/product-detail.ts` and tests
- `apps/menu-web/src/features/menu/components/`: `SearchBox`, `ProductDetail`, `ImageCarousel`, `BackLink`, `Skeletons` and styles

**Files changed:** `MenuBrowser`, `ProductViews`, `menu.ts`, `resolve-menu.ts`, `icons.tsx`, `menu.module.css`, the menu page and the documentation.

**Features implemented:** search by dish and category, accent-insensitive, kept in the URL and across modes; result count and an empty state; product detail with a carousel, price, description, calories, allergens, age restriction, removable ingredients, sizes, combos, add-ons with individual prices, unavailable add-ons visible but not selectable, and nested groups; loading screens, an error screen with retry and a not-found page in Portuguese.

**Technical decisions:** 015 and 016 in `docs/decisions/README.md`.

**Validation performed:**

| Check | Result |
|:--|:--|
| `npm test` | 97 tests passed |
| `npm run lint`, `npx tsc --noEmit`, `npm run build` | No errors |
| `npm audit --omit=dev` | 0 production vulnerabilities |
| Search in headless Chrome, against the production server | Name, category, without accents, no results, clear, mode switch and restore from the URL checked |
| Detail | Item with add-ons, sizes, combo, sold out and without a photo checked |
| Back from the detail | Filters and scroll position kept (520 px before and after) |
| Widths of 320 and 1280 px, on the detail and on search | No horizontal scrolling |
| Loading with `MOCK_DELAY_MS=3000` | Skeleton shown and replaced by the content |
| Failure with `MOCK_FAIL=1` | Error screen shown; the console only shows the simulated failure |

**Not validated:** recovery after a successful retry, since the simulated failure is permanent; Safari and a physical device; images from real domains.

**Pending:** no pending features in the customer application at this stage. Contract points remain in `BACKEND_INTEGRATION.md`.

**Commit:** recorded on the `feature/menu-busca-detalhe` branch, merged into `develop`, following the flow defined in decision 014.

## 2026-11-08 — Phase 4A: waiter app base

**Stage:** structure and navigation, login, home screen and table identification.

**Files created in `apps/waiter-mobile`:**

- `lib/app/`: `app.dart`, `router.dart`, `auth_redirect.dart`, `main_shell.dart`, `pending_tab_screen.dart`, `providers.dart`, `theme.dart`.
- `lib/features/auth/`: `domain/{user_session,auth_repository}.dart`, `data/{mock_users,mock_auth_repository}.dart`, `presentation/{session_controller,login_screen}.dart`.
- `lib/features/tables/`: `domain/{table_number,table_repository}.dart`, `data/{mock_tables,mock_table_repository}.dart`, `presentation/{table_entry_screen,table_keypad,table_screen}.dart`.
- `test/app/auth_redirect_test.dart`, `test/features/auth/mock_auth_repository_test.dart`, `test/features/tables/{table_number,mock_table_repository}_test.dart`.

**Files changed:** `lib/main.dart`, `test/widget_test.dart`, `pubspec.yaml`, `pubspec.lock`, `AndroidManifest.xml` and `Info.plist` (display name "Comanda"), plus `README.md` and the documents in `docs/`.

**Features:**

- Login with demo accounts, errors for empty fields, credentials and communication, and sign-out.
- Route protection based on the session, which carries the user's restaurant.
- Home screen with a numeric keypad, a four-digit limit, delete, clear and three tabs.
- Table identification in the session's restaurant, with warnings for a nonexistent table and for a failed query.
- Empty table screen. "Mesas abertas" ("Open tables") and "Cardápio" ("Menu") are placeholder tabs, and "Adicionar itens" ("Add items") stays disabled until 4B.

**Technical decisions:** see decisions 017 to 020. `go_router`, `flutter_riverpod` and `flutter_localizations` (from the SDK itself) were added. `intl` comes in when there are prices, in 4B. Copying the fixtures into the app also moves to 4B, since the menu is not used yet.

**Validation:**

- `flutter test`: 33 passed, 0 failures. `flutter analyze`: no issues.
- Android emulator (API 37): wrong and correct login, nonexistent table 99, deleting digits, opening table 12, going back with a cleared keypad, switching tabs and signing out, checked by screenshot with the app in the foreground.
- 320 x 568 widths and the phone keyboard open: covered by widget tests. The emulator uses a physical keyboard, so the virtual keyboard did not appear on it.

**Not verified:** iOS (no Mac), a physical device and the orientation lock in real use.

**Problems and solutions:** a test looked for "Trocar de mesa" ("Change table") as an accessibility label, but the button exposes it as a tooltip; the test now uses `find.byTooltip`. The numeric keypad was aligned to the bottom so it is within thumb reach.

**Pending:** authentication and table contracts; the app's final font; feedback on the prototype message "A comanda é aberta no caixa quando o pedido for enviado" ("The check is opened at the cashier when the order is sent"), omitted because there is no confirmed rule.

**Commit:** recorded on the `feature/app-base` branch, merged into `develop`, following the flow defined in decision 014.

## 2026-11-08 — Phase 4B: placing orders

**Stage:** product listing and search, customization, review, simulated submission and confirmation.

**Files created in `apps/waiter-mobile`:**

- `assets/mock/restaurants/`: copy of the mock menus.
- `lib/core/`: `money.dart`, `widgets/{bottom_action_bar,button_spinner,quantity_stepper,sold_out_badge}.dart`.
- `lib/features/catalog/`: `domain/{catalog,catalog_repository,catalog_search}.dart`, `data/{pos_menu_dto,resolve_catalog,mock_catalog_repository}.dart`, `presentation/catalog_screen.dart`.
- `lib/features/order/`: `domain/{item_configuration,order_draft,order_repository}.dart`, `data/mock_order_repository.dart`, `presentation/{order_draft_controller,item_screen,option_group_section,review_screen,order_sent_screen}.dart`.
- `test/core/money_test.dart`, `test/features/catalog/*`, `test/features/order/*`, `test/order_flow_test.dart`.

**Files changed:** `lib/app/{auth_redirect,providers,router,theme}.dart`, the login, keypad and table screens, `pubspec.yaml`, `scripts/sync-fixtures.mjs` and the documents in `docs/`.

**Features:**

- Menu grouped by category, with code, price and sold-out products marked. Search by name, accent-insensitive, or by the start of the code.
- Customization with quantity, ingredient removal, add-ons, nested sauces, sizes, combos and a note. The button shows what is still missing.
- Review with quantity changes, editing, removal with "Desfazer" ("Undo"), adding more items and a total.
- Simulated submission, with failure handling that keeps the order, and a confirmation with the table, order number and summary.
- Draft kept per table, preserved when leaving and coming back.

**Technical decisions:** see decisions 021 to 025. The `intl` package, planned in the previous stage, was not needed.

**Validation:**

- `flutter test`: 118 passed, 0 failures. `flutter analyze`: no issues. `npm test` on the web: 97 passed, 0 failures.
- Android emulator (API 37): menu, customization with a removed ingredient, an add-on and a required sauce, summary, submission, confirmation and return to the keypad, checked by screenshot.
- Search, editing, removal, undo, submission failure, menu error, 320 x 568 screen: covered by widget tests, without a manual pass on the emulator.

**Not verified:** iOS (no Mac), a physical device and the virtual keyboard on the emulator.

**Problems and solutions:**

- The command used to record the 4A commit saved this file with corrupted accents, and the wrong version went into commit `26a60be`. The encoding was reverted, and a comparison with the previous version confirmed that nothing was lost.
- Cached reads of the mock files hung the following tests; the mock now reads without cache.
- The tests showed width and height overflow with long text in the summary bar, the total and the quantity, and the components now adapt.
- The "adicionado" ("added") message stayed visible outside the menu and covered buttons; it is now dismissed when leaving the screen.
- Ingredients took a full row each; they are side by side again, as in the prototype.

**Pending:** submitted orders do not yet appear on the table, which is left for 4C. The submission contract, ingredient removal in `OrderItem` and totals calculation remain undefined.

**Commit:** recorded on the `feature/app-pedido` branch, merged into `develop`, following the flow defined in decision 014.

## 2026-11-08 — Phase 4C: tables, checks and closing

**Stage:** viewing open tables and checks, read-only menu, closing and groundwork for roles.

**Files created in `apps/waiter-mobile`:**

- `lib/core/time.dart` and `lib/core/widgets/{choice_pills,load_error_view,search_field,surface_card}.dart`.
- `lib/features/checks/`: `domain/{table_check,check_repository}.dart`, `data/{mock_checks,mock_check_store,mock_check_repository}.dart`, `presentation/{check_providers,check_widgets,open_tables_screen,close_check_screen}.dart`.
- `lib/features/catalog/presentation/{menu_consult_screen,catalog_widgets}.dart`.
- `lib/features/auth/domain/access_policy.dart`.
- `test/checks_flow_test.dart`, `test/core/time_test.dart`, `test/features/checks/*`, `test/features/catalog/catalog_labels_test.dart`, `test/features/auth/access_policy_test.dart`.

**Files removed:** `lib/app/pending_tab_screen.dart`, the placeholder tab.

**Files changed:** `lib/app/{auth_redirect,providers,router,theme}.dart`, the session and mock accounts, the orders mock, the menu, options, review, confirmation and table screens, existing tests and the documents in `docs/`.

**Features:**

- Open tables for the whole restaurant, with total, origin, items and time, search by table, filter by origin and pull-to-refresh.
- Table check as a single list, fed by submitted orders, including on a check that is already open.
- Confirmation with a shortcut to the table's check.
- Closing with a review of what was consumed, a warning about unsent items and failure handling.
- Read-only menu, with search, category filter and expandable details.
- Session with a role, a demo cashier account and a single access check, which allows everything in V1.

**Technical decisions:** see decisions 026 to 029.

**Validation:**

- `flutter test`: 156 passed, 0 failures. `flutter analyze`: no issues. The web app was not changed in this stage.
- Android emulator (API 37): open tables, menu details, an open check and closing with the cashier account, checked by screenshot.
- A submitted order appearing on the check, adding to an open check, filters, searches, errors, a closing failure, discarding unsent items and the 320 x 568 screen: covered by widget tests, without a manual pass on the emulator.

**Not verified:** iOS (no Mac), a physical device and the virtual keyboard on the emulator.

**Problems and solutions:**

- The closing message covered the table keypad button for 4 seconds; it now lasts 2.
- The filters were centered when they fit on screen; they are now left-aligned.
- A test ended with the check still reloading under the confirmation, which left a pending timer; the test now completes the navigation.

**Pending:** permission matrix, payment rules, bill splitting, discounts, fees and cancellations; the waiter's name on the check (the Models only have `employeeId`); a contract for reading and closing checks from the app.

**Commit:** recorded on the `feature/app-comandas` branch, merged into `develop`, following the flow defined in decision 014.

## 2026-11-08 — Phase 5: testing and refinement

**Stage:** verification of flows, states, accessibility, usability and mock consistency.

**Files created:** `apps/waiter-mobile/test/quality_test.dart` and `apps/waiter-mobile/test/mock_consistency_test.dart`.

**Files changed:** `table_entry_screen.dart`, `option_group_section.dart`, `test/widget_test.dart`, `test/order_flow_test.dart` and the documents in `docs/`.

**Per-screen checklist for the app** (widget tests, 390 x 844):

| Screen | Tap targets and contrast | Text scaled 1.3x and 1.6x |
|:--|:--|:--|
| Login, table keypad | Passed | Passed |
| Open tables, read-only menu | Passed | Passed |
| Check, closing | Passed | Passed |
| Catalog, customization, review, confirmation | Passed | Passed |

**Also verified:**

- Mocks: unique identifiers, valid links, group limits, the ingredient rule, checks with consistent tables, products and totals.
- The system back button on the confirmation and during submission.
- Repeated taps on login, submission and closing produce a single operation.
- Loading indicator on open tables, the menu and the check.
- Android emulator: search by code and a submitted order appearing on the check.
- Web: recovery after a temporary failure, with a simulation removed at the end, confirmed on the product page. The presentation and menu pages use the same error component, but the server was still starting during those two attempts.

**Problems and solutions:**

- The dash on the keypad with no number had insufficient contrast; it now uses a darker color.
- The button to add a sauce had no label for screen readers; it has one now.
- The option group hint overflowed the width with scaled text; it now wraps.
- "Sair" ("Sign out") discarded unsent orders without warning; it now asks for confirmation (decision 030).

**Final validation:**

- App: `flutter test` with 188 passed and 0 failures; `flutter analyze` with no issues.
- Web: `npm test` with 97 passed and 0 failures; lint, TypeScript and build with no errors; `npm audit --omit=dev` with no vulnerabilities.

**Not verified:** iOS (no Mac), a physical device, Safari and the full virtual keyboard. The emulator only shows a floating bar, and the behavior with the keyboard open is covered by a widget test.

**Pending:** definition of the applications' API, contracts for authentication, tables, orders and checks, payment and permission rules, the app's final identifier, the final font and the final photos (`refrigerante.jpg` shows a real brand).

**Commit:** recorded on the `feature/refinamento` branch, merged into `develop`, following the flow defined in decision 014.

## 2026-11-12 — Waiter app refactoring

**Stage:** code review of `apps/waiter-mobile`, followed by bug fixes and refactoring. No new features.

**Bugs fixed:**

- The read-only menu tab kept the result of its first load, so sections with hours (such as Happy Hour) never opened or closed while the app stayed open. The menu is now resolved again at every minute change, without a new query (`clockProvider`, `currentMinuteProvider`).
- The product and confirmation routes crashed when opened without `extra`, as in a direct link; they now redirect to the previous screen of the flow.
- An expanded product on the read-only menu collapsed when the menu was rebuilt; it is now tracked by id.

**Refactoring:**

- Test helpers shared in `test/helpers/` instead of copies in each flow test.
- Shared widgets in `lib/core/widgets/` (`BackChevronButton`, `InlineErrorText`, `EmptyMessage`, `StatusTag`, `LineSummary`, `DividedCard`, `TotalCard`, `SearchFilterBar`).
- Colors and repeated text styles moved to `lib/core/theme/`, so `core` no longer depends on `app`.
- Order submission and check closing moved to `SubmitOrderController` and `CloseCheckController`; `restaurantIdProvider` replaces the repeated session checks.
- `AppRoutes` moved to `lib/app/routes.dart`, with `state.tableNumber` and a `tableRoute` helper. The table flow stays nested in the Mesa tab, so going straight to a table keeps the keypad below it.

**Validation:** `flutter test` with 198 passed and 0 failures (188 before); `flutter analyze` with no issues. Each regression test was checked to fail without its fix.

**Commit:** recorded on the `feature/refatoracao` branch, merged into `develop`.

## 2026-11-12 — Documentation and code comments in English

**Stage:** the documentation, code comments and test descriptions were translated to English. UI text, mock data and proper names stay in Portuguese. From now on, branch names and commit messages are also written in English.

**Commits:** `feature/docs-ingles` and `feature/english-comments`, merged into `develop`.

## 2026-11-12 — Web menu refactoring

**Stage:** code review of `apps/menu-web`, followed by a bug fix, refactoring and per-page metadata.

**Bug fixed:** the product page rendered a stray "0" when the age restriction was zero. The product tags now come from `productTags()` in the domain.

**Refactoring:**

- `domain/menu-url.ts` holds the query parameter names and builds the menu and product links.
- `domain/text.ts` shares `stripAccents` and `countLabel`; `countSectionProducts` and `restaurantSummary` replace logic repeated in components.
- Shared components `TopBar` and `SoldOutOverlay`; the grid and list modes share their section markup.
- `menu.module.css` (576 lines, 6 components) split into one module per component.
- Presentation, menu and product pages set their own title and description (`domain/page-info.ts`). `loadRestaurant` and `loadMenu` use React `cache()`, so each page still makes 1 or 2 queries.

**Validation:**

| Check | Result |
|:--|:--|
| `npm test` | 119 passed, 0 failures (97 before) |
| `npm run lint`, `npx tsc --noEmit`, `npm run build` | No errors |
| Screenshots of 10 pages at 390 px, before and after | Identical, except the home page (intended) and a sub-pixel kerning change in the product tags |
| Production server | Titles checked on every page; repository queries counted per request |

**Not fixed:** a product link with a malformed encoding (such as `%E0%A4%A`) returns HTTP 500. Next.js rejects it in every dynamic route before the page code runs; fixing it would require a middleware, which is not worth it for a URL nobody types. Not-found pages answer HTTP 200 with `noindex`, which is Next.js behavior when a route has a loading screen.

**Commit:** recorded on the `feature/menu-web-refactor` branch, merged into `develop`.
