# Comanda

Sistema de gerenciamento para vários restaurantes (nome provisório), composto por duas aplicações independentes neste monorepo.

| Aplicação | Público | Tecnologia | Pasta |
|:--|:--|:--|:--|
| Menu digital | Cliente, via QR Code | Next.js 16 e TypeScript | `apps/menu-web` |
| App do garçom e do caixa | Equipe do restaurante | Flutter 3.47 e Dart | `apps/waiter-mobile` |

**Estado atual:** Fase 5 concluída. O menu web e o app Flutter estão completos e revisados com dados mock, do pedido ao fechamento da comanda. A Fase 6, de integração, depende da definição da API. O backend é desenvolvido em outro projeto, e as aplicações usarão dados mockados até haver contratos confirmados.

## Estrutura

```
apps/menu-web/         Cardápio do cliente
apps/waiter-mobile/    App do garçom e do caixa
contracts/MODELS.md    Cópia versionada da referência de modelos do backend
contracts/fixtures/    Dados mock por restaurante e fotos provisórias
scripts/               Sincronização dos dados mock
docs/                  Arquitetura, plano, registro, integração e decisões
```

## Como executar

Requisitos: Node 22, Flutter 3.47 e Android SDK. O build de iOS exige um Mac.

```bash
# Menu digital: http://localhost:3000/chill-burger ou /bar-da-praca
cd apps/menu-web
npm install
npm run dev

# App do garçom (com emulador ou aparelho conectado)
cd apps/waiter-mobile
flutter pub get
flutter run
```

Contas de demonstração do app: `garcom` e `caixa` (Chill Burger, mesas 1 a 20) e `garcom.praca` (Bar da Praça, mesas 1 a 8), todas com senha `1234`.

## Validação

```bash
cd apps/menu-web && npm test && npm run lint && npx tsc --noEmit && npm run build
cd apps/waiter-mobile && flutter analyze && flutter test
```

Depois de alterar `contracts/fixtures/`, rode `node scripts/sync-fixtures.mjs` na raiz.

## Branches

- `main`: branch de deploy. Recebe apenas o merge final de `develop`.
- `develop`: base do desenvolvimento.
- Branches de trabalho, como `feature/nome`: partem de `develop` e voltam para `develop` por merge.

## Documentação

- [Arquitetura](docs/ARCHITECTURE.md)
- [Plano de desenvolvimento](docs/PROJECT_PLAN.md)
- [Registro do desenvolvimento](docs/PROJECT_LOG.md)
- [Integração com o backend](docs/BACKEND_INTEGRATION.md)
- [Decisões técnicas](docs/decisions/README.md)
