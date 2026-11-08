# Registro do desenvolvimento

## 2026-11-08 â€” Fase 1: anÃ¡lise e planejamento

**Etapa:** anÃ¡lise do protÃ³tipo (13 telas), do `MODELS.md` e do ambiente. Sem arquivos criados.

**ConclusÃµes:**
- O `MODELS.md` Ã© o contrato entre plataforma e POS, nÃ£o a API das aplicaÃ§Ãµes.
- Faltam nos Models usuÃ¡rio, mesa, status de preparo, dados visuais do restaurante e outros itens listados em `BACKEND_INTEGRATION.md`.

**Problemas encontrados:** a pÃ¡gina de referÃªncia leadsfood veio vazia na leitura automÃ¡tica. As notas do protÃ³tipo citam cÃ³digos de um documento nÃ£o recebido.

**DecisÃµes do responsÃ¡vel:** fechamento no app e no caixa; comanda em lista Ãºnica; `DINEIN` para pedidos Ã  mesa; `included` ignorado; vÃ¡rios restaurantes; somente o estado "comanda aberta"; combos e tamanhos na V1; fotos provisÃ³rias em `Downloads\photos`.

**PendÃªncias:** definiÃ§Ã£o da API das aplicaÃ§Ãµes (sem resposta); prints da referÃªncia leadsfood; documento dos cÃ³digos D1, P3, P4, P5 e Q9.

## 2026-11-08 â€” Fase 2: estrutura inicial do monorepo

**Etapa:** criaÃ§Ã£o do repositÃ³rio, das duas aplicaÃ§Ãµes e da documentaÃ§Ã£o. Sem funcionalidades de negÃ³cio.

**Arquivos criados:**
- `README.md`, `.gitignore`, `contracts/MODELS.md`
- `docs/ARCHITECTURE.md`, `docs/PROJECT_PLAN.md`, `docs/PROJECT_LOG.md`, `docs/BACKEND_INTEGRATION.md`, `docs/decisions/README.md`
- `apps/menu-web/` (`create-next-app` 16.4.5, modelo vazio)
- `apps/waiter-mobile/` (`flutter create`, Android e iOS)

**Arquivos modificados em relaÃ§Ã£o ao gerado:** `layout.tsx` e `page.tsx` da web, `lib/main.dart` e `test/widget_test.dart` do Flutter, e os READMEs das aplicaÃ§Ãµes, para retirar o conteÃºdo de exemplo.

**Funcionalidades implementadas:** nenhuma, por definiÃ§Ã£o da fase. As aplicaÃ§Ãµes exibem uma tela provisÃ³ria.

**DecisÃµes tÃ©cnicas:** ver `docs/decisions/README.md`. A exigÃªncia de vÃ¡rios restaurantes foi incorporada Ã  arquitetura.

**ValidaÃ§Ã£o executada:**

| Comando | Resultado |
|:--|:--|
| `npm run lint` | Sem erros |
| `npx tsc --noEmit` | Sem erros |
| `npm run build` | Sucesso |
| `next start` e requisiÃ§Ã£o a `/` | HTTP 200, conteÃºdo e `lang="pt-BR"` conferidos |
| `npm audit --omit=dev` | 0 vulnerabilidades em produÃ§Ã£o |
| `flutter analyze` | Sem problemas |
| `flutter test` | 1 teste aprovado |
| `flutter run` no emulador Android (API 37) | APK gerado e instalado; apÃ³s abertura limpa, a captura de tela mostra a tela "Comanda" |

**Problemas encontrados:**
- `npm install` relatou 8 vulnerabilidades moderadas, todas em dependÃªncias de desenvolvimento; `npm audit --omit=dev` retornou 0. Nada foi alterado.
- `eslint@9` aparece como descontinuado, por ser a versÃ£o que acompanha o `eslint-config-next` 16.4.5.
- O `next build` avisa sobre um `package-lock.json` na pasta `02_Projects`, fora deste repositÃ³rio. O arquivo Ã© ignorado e nÃ£o afeta o build.

- No emulador, com outro app Flutter (`com.bjjtrack.bjj_class_track`) aberto, as capturas mostraram a imagem desse app, embora o Android indicasse o Comanda em foco e a Ã¡rvore de acessibilidade contivesse "Comanda". O APK nÃ£o contÃ©m textos do outro app. Depois de parar o outro app, sem apagar dados, a captura ficou correta. A causa exata nÃ£o foi identificada; em validaÃ§Ãµes visuais futuras, convÃ©m fechar outros apps no emulador.

**NÃ£o validado:** build e execuÃ§Ã£o em iOS, que exigem um Mac.

**PendÃªncias:**
- Aceitar as licenÃ§as do Android (`flutter doctor --android-licenses`). O build de depuraÃ§Ã£o funcionou mesmo assim.
- `flutter doctor` aponta dois binÃ¡rios `adb` (SDK e Chocolatey), o que pode causar conflitos.
- Nenhum commit foi feito.

## 2026-11-08 â€” AnÃ¡lise da referÃªncia visual do menu

**Etapa:** anÃ¡lise da pÃ¡gina leadsfood, com autorizaÃ§Ã£o do responsÃ¡vel, em uma instÃ¢ncia separada do Chrome sem interface. Telas vistas: entrada, grade, feed, lista, busca e detalhe de um produto.

**Arquivos modificados:** `docs/PROJECT_PLAN.md`, `docs/PROJECT_LOG.md`.

**Funcionalidades implementadas:** nenhuma.

**DecisÃµes tÃ©cnicas:** padrÃµes e diferenÃ§as registrados em `PROJECT_PLAN.md`.

**Problemas encontrados:** a extensÃ£o Claude in Chrome nÃ£o estava disponÃ­vel na sessÃ£o; a instÃ¢ncia separada resolveu.

**NÃ£o verificado:** a referÃªncia em produtos com adicionais, pois sÃ³ um produto foi aberto.

**PendÃªncias:** o responsÃ¡vel ainda nÃ£o tem o documento com os cÃ³digos D1, P3, P4, P5 e Q9.

## 2026-11-08 â€” Fase 3A: base do menu web

**Etapa:** dados mock, conversÃ£o do cardÃ¡pio, repositÃ³rio e tema. Sem telas novas.

**Arquivos criados:**
- `contracts/fixtures/restaurants/{chill-burger,bar-da-praca}/{menu,profile}.json`, `contracts/fixtures/images/*`
- `scripts/sync-fixtures.mjs`
- `apps/menu-web/src/data/`: `contracts.ts`, `menu-repository.ts`, `index.ts`, `mock/` e cÃ³pias sincronizadas
- `apps/menu-web/src/features/menu/domain/`: `menu.ts`, `dietary-tags.ts`, `resolve-menu.ts` e testes
- `apps/menu-web/src/styles/tokens.css`, `apps/menu-web/public/mock/*`

**Arquivos modificados:** `layout.tsx` (fonte, tokens e tema), `package.json` (`test` e `"type": "module"`), `tsconfig.json` (`allowImportingTsExtensions`) e a documentaÃ§Ã£o.

**Funcionalidades implementadas:** conversÃ£o do grafo do contrato (categorias, subcategorias, horÃ¡rios, tamanhos, combos, grupos aninhados, indisponibilidade, proteÃ§Ã£o contra laÃ§os), classificaÃ§Ã£o de alergÃªnicos, repositÃ³rio mock isolado por restaurante, com latÃªncia e falha simuladas, e tokens dos dois temas.

**DecisÃµes tÃ©cnicas:** 008 a 010 em `docs/decisions/README.md`. O restaurante mock se chama Chill Burger para combinar com o letreiro da foto fornecida.

**ValidaÃ§Ã£o executada:**

| Comando | Resultado |
|:--|:--|
| `npm test` | 50 testes aprovados, incluindo o exemplo 5.20 lido do `MODELS.md` e o checklist da seÃ§Ã£o 10 nos mocks |
| `npm run lint` | Sem erros |
| `npx tsc --noEmit` | Sem erros |
| `npm run build` | Sucesso |
| Rota temporÃ¡ria com repositÃ³rio, resolvedor e temas | HTTP 200; dados dos dois restaurantes e temas claro e escuro conferidos por captura; rota removida |

**Problemas encontrados:**
- O Node avisava sobre o tipo de mÃ³dulo nos testes. Resolvido com `"type": "module"`.
- O primeiro recorte do logo cortaria as letras no cÃ­rculo. Recorte refeito.
- O `tsc` falhou uma vez por tipos gerados para a rota temporÃ¡ria. Passou depois do build seguinte.

**PendÃªncias:**
- A foto `refrigerante.jpg` mostra uma marca real; substituir antes de qualquer uso pÃºblico.

**Commit:** Fases 1, 2 e 3A registradas no commit inicial `cab9148`, a pedido do responsÃ¡vel.

## 2026-11-08 â€” Fase 3B: telas principais do menu

**Etapa:** apresentaÃ§Ã£o, identificaÃ§Ã£o do restaurante, destaques, listagem e trÃªs modos.

**Arquivos criados:**
- `apps/menu-web/src/app/[restaurante]/page.tsx`, `apps/menu-web/src/app/[restaurante]/menu/page.tsx`, `apps/menu-web/src/app/icon.svg`
- `apps/menu-web/src/features/menu/components/`: `PresentationScreen`, `MenuBrowser`, `CategoryNavigation`, `ViewModeTabs`, `ProductViews`, `RestaurantAvatar`, `ThemeToggle`, `icons` e estilos
- `apps/menu-web/src/features/menu/domain/`: `browse.ts`, `restaurant.ts`, `time-window.ts` e testes

**Arquivos modificados:** `resolve-menu.ts` (regra de horÃ¡rio reaproveitada), `menu-repository.ts` e perfis mock (`timeZone`), `layout.tsx` (tema salvo), `page.tsx` da raiz, `tokens.css` e a documentaÃ§Ã£o.

**Funcionalidades implementadas:** tela de apresentaÃ§Ã£o com status de funcionamento; cabeÃ§alho no estilo de perfil; destaques por categoria com opÃ§Ã£o "Todos"; barra fixa de categorias ao rolar; modos grade, um por vez e lista; item esgotado identificado; imagem provisÃ³ria para produto sem foto; tema claro e escuro salvo no navegador; categoria e modo preservados na URL.

**DecisÃµes tÃ©cnicas:** 011 a 013 em `docs/decisions/README.md`.

**ValidaÃ§Ã£o executada:**

| VerificaÃ§Ã£o | Resultado |
|:--|:--|
| `npm test` | 73 testes aprovados |
| `npm run lint`, `npx tsc --noEmit`, `npm run build` | Sem erros |
| Roteiro no Chrome sem interface, em servidor de produÃ§Ã£o | Trocas de modo e categoria, recarga da pÃ¡gina, tema, parÃ¢metros invÃ¡lidos e os dois restaurantes conferidos; nenhum erro no console |
| Largura de 320, 390 e 1280 px | Sem rolagem horizontal |
| Restaurante inexistente | HTTP 404 |

**Problemas encontrados e soluÃ§Ãµes:**
- O nome "HambÃºrgueres" era cortado no destaque. O destaque ficou mais largo.
- O navegador acusava falta de favicon. Foi criado `icon.svg`.

**NÃ£o validado:** navegador Safari e aparelho fÃ­sico. A validaÃ§Ã£o usou o Chrome em largura de celular.

**PendÃªncias para a Fase 3C:** busca, detalhe do produto, adicionais, estados de carregamento e erro, e pÃ¡gina 404 em portuguÃªs. Por enquanto, tocar em um produto nÃ£o abre nada.

**Commit:** registrada na branch `feature/menu-telas-principais`, integrada a `develop`, seguindo o fluxo definido na decisÃ£o 014.

## 2026-11-08 â€” Fase 3C: busca, detalhe e estados

**Etapa:** conclusÃ£o da aplicaÃ§Ã£o do cliente.

**Arquivos criados:**
- `apps/menu-web/src/app/[restaurante]/menu/[produto]/`: `page.tsx` e `loading.tsx`
- `apps/menu-web/src/app/[restaurante]/`: `loading.tsx`, `error.tsx`, `menu/loading.tsx`
- `apps/menu-web/src/app/not-found.tsx`
- `apps/menu-web/src/features/menu/`: `load-menu.ts`, `domain/search.ts`, `domain/product-detail.ts` e testes
- `apps/menu-web/src/features/menu/components/`: `SearchBox`, `ProductDetail`, `ImageCarousel`, `BackLink`, `Skeletons` e estilos

**Arquivos modificados:** `MenuBrowser`, `ProductViews`, `menu.ts`, `resolve-menu.ts`, `icons.tsx`, `menu.module.css`, a pÃ¡gina do menu e a documentaÃ§Ã£o.

**Funcionalidades implementadas:** busca por prato e categoria, sem diferenciar acentos, preservada na URL e entre os modos; contagem de resultados e estado sem resultados; detalhe do produto com carrossel, preÃ§o, descriÃ§Ã£o, calorias, alergÃªnicos, restriÃ§Ã£o de idade, ingredientes removÃ­veis, tamanhos, combos, adicionais com valor individual, adicionais indisponÃ­veis visÃ­veis e sem seleÃ§Ã£o, e grupos aninhados; telas de carregamento, erro com nova tentativa e pÃ¡gina nÃ£o encontrada em portuguÃªs.

**DecisÃµes tÃ©cnicas:** 015 e 016 em `docs/decisions/README.md`.

**ValidaÃ§Ã£o executada:**

| VerificaÃ§Ã£o | Resultado |
|:--|:--|
| `npm test` | 97 testes aprovados |
| `npm run lint`, `npx tsc --noEmit`, `npm run build` | Sem erros |
| `npm audit --omit=dev` | 0 vulnerabilidades em produÃ§Ã£o |
| Busca no Chrome sem interface, em servidor de produÃ§Ã£o | Nome, categoria, sem acento, sem resultado, limpar, troca de modo e restauraÃ§Ã£o pela URL conferidos |
| Detalhe | Item com adicionais, tamanhos, combo, esgotado e sem foto conferidos |
| Retorno do detalhe | Filtros e posiÃ§Ã£o de rolagem preservados (520 px antes e depois) |
| Largura de 320 e 1280 px, no detalhe e na busca | Sem rolagem horizontal |
| Carregamento com `MOCK_DELAY_MS=3000` | Esqueleto exibido e substituÃ­do pelo conteÃºdo |
| Falha com `MOCK_FAIL=1` | Tela de erro exibida; o console mostra apenas o erro da falha simulada |

**NÃ£o validado:** recuperaÃ§Ã£o apÃ³s nova tentativa bem-sucedida, pois a falha simulada Ã© permanente; Safari e aparelho fÃ­sico; imagens de domÃ­nios reais.

**PendÃªncias:** nenhuma funcionalidade pendente na aplicaÃ§Ã£o do cliente nesta etapa. Pontos de contrato seguem em `BACKEND_INTEGRATION.md`.

**Commit:** registrada na branch `feature/menu-busca-detalhe`, integrada a `develop`, seguindo o fluxo definido na decisÃ£o 014.

## 2026-11-08 â€” Fase 4A: base do app do garÃ§om

**Etapa:** estrutura e navegaÃ§Ã£o, login, tela principal e identificaÃ§Ã£o da mesa.

**Arquivos criados em `apps/waiter-mobile`:**

- `lib/app/`: `app.dart`, `router.dart`, `auth_redirect.dart`, `main_shell.dart`, `pending_tab_screen.dart`, `providers.dart`, `theme.dart`.
- `lib/features/auth/`: `domain/{user_session,auth_repository}.dart`, `data/{mock_users,mock_auth_repository}.dart`, `presentation/{session_controller,login_screen}.dart`.
- `lib/features/tables/`: `domain/{table_number,table_repository}.dart`, `data/{mock_tables,mock_table_repository}.dart`, `presentation/{table_entry_screen,table_keypad,table_screen}.dart`.
- `test/app/auth_redirect_test.dart`, `test/features/auth/mock_auth_repository_test.dart`, `test/features/tables/{table_number,mock_table_repository}_test.dart`.

**Arquivos modificados:** `lib/main.dart`, `test/widget_test.dart`, `pubspec.yaml`, `pubspec.lock`, `AndroidManifest.xml` e `Info.plist` (nome exibido "Comanda"), alÃ©m de `README.md` e dos documentos em `docs/`.

**Funcionalidades:**

- Login com contas de demonstraÃ§Ã£o, erros de campos vazios, credenciais e comunicaÃ§Ã£o, e saÃ­da da sessÃ£o.
- ProteÃ§Ã£o de rotas conforme a sessÃ£o, que traz o restaurante do usuÃ¡rio.
- Tela principal com teclado numÃ©rico, limite de quatro dÃ­gitos, apagar, limpar e trÃªs abas.
- IdentificaÃ§Ã£o da mesa no restaurante da sessÃ£o, com aviso de mesa inexistente e de falha na consulta.
- Tela da mesa vazia. "Mesas abertas" e "CardÃ¡pio" sÃ£o abas provisÃ³rias, e "Adicionar itens" fica desabilitado atÃ© a 4B.

**DecisÃµes tÃ©cnicas:** ver decisÃµes 017 a 020. Foram adicionados `go_router`, `flutter_riverpod` e `flutter_localizations` (do prÃ³prio SDK). `intl` entra quando houver preÃ§os, na 4B. A cÃ³pia dos fixtures para o app tambÃ©m passa para a 4B, pois o cardÃ¡pio ainda nÃ£o Ã© usado.

**ValidaÃ§Ã£o:**

- `flutter test`: 33 aprovados, 0 falhas. `flutter analyze`: sem problemas.
- Emulador Android (API 37): login incorreto e correto, mesa 99 inexistente, apagar dÃ­gitos, abrir a mesa 12, voltar com teclado limpo, troca de abas e saÃ­da, conferidos por captura de tela com o app em primeiro plano.
- Larguras de 320 x 568 e teclado do celular aberto: cobertos por teste de widget. O emulador usa teclado fÃ­sico, entÃ£o o teclado virtual nÃ£o apareceu nele.

**NÃ£o verificado:** iOS (sem Mac), aparelho fÃ­sico e bloqueio de orientaÃ§Ã£o em uso real.

**Problemas e soluÃ§Ãµes:** um teste procurava "Trocar de mesa" como rÃ³tulo de acessibilidade, mas o botÃ£o o expÃµe como dica; o teste passou a usar `find.byTooltip`. O teclado numÃ©rico foi alinhado Ã  parte inferior para ficar ao alcance do polegar.

**PendÃªncias:** contrato de autenticaÃ§Ã£o e de mesas; fonte definitiva do app; retorno sobre a mensagem do protÃ³tipo "A comanda Ã© aberta no caixa quando o pedido for enviado", omitida por nÃ£o ter regra confirmada.

**Commit:** alteraÃ§Ãµes na branch `feature/app-base`, ainda sem commit.
