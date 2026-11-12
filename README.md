# Comanda

Management system for multiple restaurants (working name), made of two independent applications in this monorepo.

| Application | Audience | Technology | Folder |
|:--|:--|:--|:--|
| Digital menu | Customers, via QR Code | Next.js 16 and TypeScript | `apps/menu-web` |
| Waiter and cashier app | Restaurant staff | Flutter 3.47 and Dart | `apps/waiter-mobile` |

**Current status:** Phase 5 complete. The web menu and the Flutter app are complete and reviewed with mock data, from ordering to closing the check. Phase 6, integration, depends on the API definition. The backend is developed in a separate project, and the applications will use mock data until contracts are confirmed.

## Structure

```
apps/menu-web/         Customer menu
apps/waiter-mobile/    Waiter and cashier app
contracts/MODELS.md    Versioned copy of the backend models reference
contracts/fixtures/    Mock data per restaurant and placeholder photos
scripts/               Mock data synchronization
docs/                  Architecture, plan, log, integration and decisions
```

## Running

Requirements: Node 22, Flutter 3.47 and the Android SDK. Building for iOS requires a Mac.

```bash
# Digital menu: http://localhost:3000/chill-burger or /bar-da-praca
cd apps/menu-web
npm install
npm run dev

# Waiter app (with an emulator or a connected device)
cd apps/waiter-mobile
flutter pub get
flutter run
```

Demo accounts in the app: `garcom` and `caixa` (Chill Burger, tables 1 to 20) and `garcom.praca` (Bar da Praça, tables 1 to 8), all with password `1234`.

## Validation

```bash
cd apps/menu-web && npm test && npm run lint && npx tsc --noEmit && npm run build
cd apps/waiter-mobile && flutter analyze && flutter test
```

After changing `contracts/fixtures/`, run `node scripts/sync-fixtures.mjs` from the repository root.

## Branches

- `main`: deploy branch. It only receives the final merge from `develop`.
- `develop`: development base.
- Work branches, such as `feature/name`: start from `develop` and are merged back into `develop`.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Development plan](docs/PROJECT_PLAN.md)
- [Development log](docs/PROJECT_LOG.md)
- [Backend integration](docs/BACKEND_INTEGRATION.md)
- [Technical decisions](docs/decisions/README.md)
