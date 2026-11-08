# Comanda

Sistema de gerenciamento para vários restaurantes (nome provisório), composto por duas aplicações independentes neste monorepo.

| Aplicação | Público | Tecnologia | Pasta |
|:--|:--|:--|:--|
| Menu digital | Cliente, via QR Code | Next.js 16 e TypeScript | `apps/menu-web` |
| App do garçom e do caixa | Equipe do restaurante | Flutter 3.47 e Dart | `apps/waiter-mobile` |

**Estado atual:** Fase 3A concluída. O menu web já tem dados mock, conversão do cardápio e tema, mas ainda não tem telas; o app Flutter só tem a tela provisória. O backend é desenvolvido em outro projeto, e as aplicações usarão dados mockados até haver contratos confirmados.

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
# Menu digital (http://localhost:3000)
cd apps/menu-web
npm install
npm run dev

# App do garçom (com emulador ou aparelho conectado)
cd apps/waiter-mobile
flutter pub get
flutter run
```

## Validação

```bash
cd apps/menu-web && npm test && npm run lint && npx tsc --noEmit && npm run build
cd apps/waiter-mobile && flutter analyze && flutter test
```

Depois de alterar `contracts/fixtures/`, rode `node scripts/sync-fixtures.mjs` na raiz.

## Documentação

- [Arquitetura](docs/ARCHITECTURE.md)
- [Plano de desenvolvimento](docs/PROJECT_PLAN.md)
- [Registro do desenvolvimento](docs/PROJECT_LOG.md)
- [Integração com o backend](docs/BACKEND_INTEGRATION.md)
- [Decisões técnicas](docs/decisions/README.md)
