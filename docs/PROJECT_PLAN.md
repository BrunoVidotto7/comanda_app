# Development plan

Each phase ends with validation, an update to `PROJECT_LOG.md` and approval before the next one.

| Phase | Deliverable | Validation | Status |
|:--|:--|:--|:--|
| 1. Analysis | Report and planning | Approval | Done |
| 2. Structure | Git, monorepo, initial projects, documentation | Lint, build, analysis, tests, run | Done |
| 3A. Web base | Per-restaurant fixtures, resolver, repository, theme | Graph tests with example 5.20 | Done |
| 3B. Menu | Presentation, identification, highlights, listing, three modes | Browser at mobile width | Done |
| 3C. Browsing | Search, detail, add-ons, states, refinement | Flows and responsiveness | Done |
| 4A. App base | Navigation, theme, login, home screen, table | Widget tests and Android run | Done |
| 4B. Ordering | Simulated catalog, item, review, submission and confirmation | Rule tests and full flow | Done |
| 4C. Management | Tables, checks, menu, closing, roles | Flow from order to closing | Done |
| 5. Refinement | Flow tests, errors, usability, mock consistency | Per-screen checklist | Done |
| 6. Integration | Mapping to confirmed contracts | Only with defined contracts | Blocked by the API |

## Dependencies

- The fixture and the graph resolver come before any menu screen.
- On the web, the listing comes before the three modes, which come before integrated search and the detail page.
- In the app, the order is login, table, catalog, item, order draft, review, submission and confirmation.
- Check, open tables and closing depend on the submission mock feeding the checks.
- Phase 6 depends on the definition of the applications' API.

## V1 scope

**Includes:** everything in the specification, with combos and sizes in the app, and closing the check available in the app and at the cashier.

**Does not include:** customer cart, swap sell, bill splitting, payment methods, discounts, fees and cancellations.

## Risks and external dependencies

| Risk | Effect | Mitigation |
|:--|:--|:--|
| Applications' API undefined | Blocks Phase 6 | Abstract repositories; the backend team has not answered yet |
| Table and check gaps in the Models | Provisional types may change | Isolated and listed in `BACKEND_INTEGRATION.md` |
| Restaurant identification undefined | Routes and session may change | Identifier treated as opaque text |
| No Mac available for iOS | No iOS validation | Validate on Android; test on iOS when a Mac is available |
| Android licenses not accepted | May affect future builds | Run `flutter doctor --android-licenses` |

## Menu visual reference (leadsfood, analyzed on 2026-11-08)

Patterns to adopt in Phase 3:

- **Presentation:** cover photo, round logo, opening status, name, short description and a button to open the menu.
- **Header:** back, search and a mode selector with three icons.
- **Highlights:** circles with the category photo and a colored ring on the active category. On scroll, they become a sticky bar of chips.
- **Grid:** three columns of photos, with almost no spacing, and the category name above each group.
- **Feed:** large photo, name, description truncated with "mais" ("more").
- **List:** photo on the left, name and description on the right.
- **Search:** the field replaces the header, keeps the current mode, shows only categories with results and reports the count, such as "12 itens para ..." ("12 items for ..."). It ignores accents.
- **Detail:** edge-to-edge photo at the top, category, name and description.

Differences from the reference, required by the specification:

- Prices and add-ons appear on the menu screens; the analyzed reference does not show them.
- Search matches the dish name and the category name; the reference also matches words in the description.
- The presentation page only has the start button; the reference's other links, such as delivery and e-commerce, are out of scope.

## Pending materials

- Document with the codes D1, P3, P4, P5 and Q9, cited in the prototype notes. The project owner does not have it yet; the known gaps are in `BACKEND_INTEGRATION.md`.
