# Architecture

This document separates what already exists from what is planned. Only the "Current state" section describes implemented code.

## Current state

- Monorepo with `apps/menu-web` (Next.js 16.4.5, App Router, TypeScript, no Tailwind) and `apps/waiter-mobile` (Flutter 3.47.5, Android and iOS).
- The web app has the routes `/[restaurante]` (presentation), `/[restaurante]/menu` (identification, highlights, search and three view modes) and `/[restaurante]/menu/[produto]` (detail with add-ons), with loading, error and not-found screens. The Flutter app has login, route protection, a home screen with a table keypad and three tabs, the order flow (menu with search, customization, review, simulated submission and confirmation), open tables, the table check, closing the check and a read-only menu.
- The web app has no dependencies beyond those generated with the project. The app uses `go_router`, `flutter_riverpod` and `flutter_localizations`.
- In the app, `lib/app/providers.dart` is the single place to swap mocks for real implementations.
- `contracts/MODELS.md` is the versioned copy of the models reference.
- `contracts/fixtures/` holds the mocks for two restaurants (`chill-burger` and `bar-da-praca`) and the optimized photos. `scripts/sync-fixtures.mjs` copies these files to the web app and to the mobile app, and a test in each application flags outdated copies.
- The web app already has:
  - `src/data/`: Models types, the `MenuRepository` interface, the mock and the single swap point in `index.ts`.
  - `src/features/menu/domain/`: `resolveMenu`, which turns the contract graph into the tree used by the screens.
  - `src/styles/tokens.css`: tokens for the light and dark themes.
- Web tests use Node's built-in test runner (`npm test`).

## Principles

- The applications are independent and share no code, since they use different technologies.
- The only shared data is the mock menu, so both apps show the same products.
- Screens never access data directly. They depend on abstract repositories, with a mock implementation now and a real one once there is a contract.
- Libraries are added only in the phase where they are used.

## Communication with the backend

The applications do not talk to each other. Each one will talk to the backend through an API that **has not been defined yet**.

`MODELS.md` describes the communication between the ordering platform and the POS integration. Those endpoints are internal and carry credentials in `config`, so the website and the app will never call them. Details in [BACKEND_INTEGRATION.md](BACKEND_INTEGRATION.md).

## Multiple restaurants

The system will serve multiple restaurants, and every data query receives the restaurant identifier.

- **Web (planned):** routes under `/[restaurante]`, with the identifier coming from the QR Code. The URL does not identify the table.
- **App:** the restaurant is part of the user session, and table queries receive that identifier.
- **Mocks (planned):** one folder per restaurant in `contracts/fixtures/restaurants/<id>/`, with at least two restaurants to prove data isolation.
- The final identifier format depends on the backend. The Models only mention `venueId` in `RegistrationRequest`.

## Planned layout: menu-web

```
src/
├─ app/[restaurante]/   Presentation, menu and product, with loading and error
├─ features/menu/
│  ├─ components/       Highlights, search, view modes, detail
│  └─ domain/           Graph resolver, search, availability
├─ data/                Types, MenuRepository, mock and single swap point
└─ styles/              Theme tokens
```

Category, view mode and search live in the URL (`categoria`, `modo` and `busca`). The product detail is identified by type and id (for example, `item-1001`), as the contract requires. The page loads the data on the server and hands the ready menu to the `MenuBrowser` component, which switches filters and modes in the browser without a new request.

## Planned layout: waiter-mobile

```
lib/
├─ app/                 Routes, theme and dependency injection
├─ core/                Money, theme tokens, labels and shared widgets
└─ features/{auth,tables,catalog,order,checks}/
   ├─ data/             Mock implementations and DTOs
   ├─ domain/           Entities, rules and repository interfaces
   └─ presentation/     Screens, controllers and state
```

Roles: the session carries the user's role, and `canPerform` in `features/auth/domain/access_policy.dart` is the single access check, which allows everything in V1. No permission matrix will be created without a definition.
