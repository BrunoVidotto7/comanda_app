# Registro do desenvolvimento

## 2026-11-08 — Fase 1: análise e planejamento

**Etapa:** análise do protótipo (13 telas), do `MODELS.md` e do ambiente. Sem arquivos criados.

**Conclusões:**
- O `MODELS.md` é o contrato entre plataforma e POS, não a API das aplicações.
- Faltam nos Models usuário, mesa, status de preparo, dados visuais do restaurante e outros itens listados em `BACKEND_INTEGRATION.md`.

**Problemas encontrados:** a página de referência leadsfood veio vazia na leitura automática. As notas do protótipo citam códigos de um documento não recebido.

**Decisões do responsável:** fechamento no app e no caixa; comanda em lista única; `DINEIN` para pedidos à mesa; `included` ignorado; vários restaurantes; somente o estado "comanda aberta"; combos e tamanhos na V1; fotos provisórias em `Downloads\photos`.

**Pendências:** definição da API das aplicações (sem resposta); prints da referência leadsfood; documento dos códigos D1, P3, P4, P5 e Q9.

## 2026-11-08 — Fase 2: estrutura inicial do monorepo

**Etapa:** criação do repositório, das duas aplicações e da documentação. Sem funcionalidades de negócio.

**Arquivos criados:**
- `README.md`, `.gitignore`, `contracts/MODELS.md`
- `docs/ARCHITECTURE.md`, `docs/PROJECT_PLAN.md`, `docs/PROJECT_LOG.md`, `docs/BACKEND_INTEGRATION.md`, `docs/decisions/README.md`
- `apps/menu-web/` (`create-next-app` 16.4.5, modelo vazio)
- `apps/waiter-mobile/` (`flutter create`, Android e iOS)

**Arquivos modificados em relação ao gerado:** `layout.tsx` e `page.tsx` da web, `lib/main.dart` e `test/widget_test.dart` do Flutter, e os READMEs das aplicações, para retirar o conteúdo de exemplo.

**Funcionalidades implementadas:** nenhuma, por definição da fase. As aplicações exibem uma tela provisória.

**Decisões técnicas:** ver `docs/decisions/README.md`. A exigência de vários restaurantes foi incorporada à arquitetura.

**Validação executada:**

| Comando | Resultado |
|:--|:--|
| `npm run lint` | Sem erros |
| `npx tsc --noEmit` | Sem erros |
| `npm run build` | Sucesso |
| `next start` e requisição a `/` | HTTP 200, conteúdo e `lang="pt-BR"` conferidos |
| `npm audit --omit=dev` | 0 vulnerabilidades em produção |
| `flutter analyze` | Sem problemas |
| `flutter test` | 1 teste aprovado |
| `flutter run` no emulador Android (API 37) | APK gerado e instalado; após abertura limpa, a captura de tela mostra a tela "Comanda" |

**Problemas encontrados:**
- `npm install` relatou 8 vulnerabilidades moderadas, todas em dependências de desenvolvimento; `npm audit --omit=dev` retornou 0. Nada foi alterado.
- `eslint@9` aparece como descontinuado, por ser a versão que acompanha o `eslint-config-next` 16.4.5.
- O `next build` avisa sobre um `package-lock.json` na pasta `02_Projects`, fora deste repositório. O arquivo é ignorado e não afeta o build.

- No emulador, com outro app Flutter (`com.bjjtrack.bjj_class_track`) aberto, as capturas mostraram a imagem desse app, embora o Android indicasse o Comanda em foco e a árvore de acessibilidade contivesse "Comanda". O APK não contém textos do outro app. Depois de parar o outro app, sem apagar dados, a captura ficou correta. A causa exata não foi identificada; em validações visuais futuras, convém fechar outros apps no emulador.

**Não validado:** build e execução em iOS, que exigem um Mac.

**Pendências:**
- Aceitar as licenças do Android (`flutter doctor --android-licenses`). O build de depuração funcionou mesmo assim.
- `flutter doctor` aponta dois binários `adb` (SDK e Chocolatey), o que pode causar conflitos.
- Nenhum commit foi feito.

## 2026-11-08 — Análise da referência visual do menu

**Etapa:** análise da página leadsfood, com autorização do responsável, em uma instância separada do Chrome sem interface. Telas vistas: entrada, grade, feed, lista, busca e detalhe de um produto.

**Arquivos modificados:** `docs/PROJECT_PLAN.md`, `docs/PROJECT_LOG.md`.

**Funcionalidades implementadas:** nenhuma.

**Decisões técnicas:** padrões e diferenças registrados em `PROJECT_PLAN.md`.

**Problemas encontrados:** a extensão Claude in Chrome não estava disponível na sessão; a instância separada resolveu.

**Não verificado:** a referência em produtos com adicionais, pois só um produto foi aberto.

**Pendências:** o responsável ainda não tem o documento com os códigos D1, P3, P4, P5 e Q9.

## 2026-11-08 — Fase 3A: base do menu web

**Etapa:** dados mock, conversão do cardápio, repositório e tema. Sem telas novas.

**Arquivos criados:**
- `contracts/fixtures/restaurants/{chill-burger,bar-da-praca}/{menu,profile}.json`, `contracts/fixtures/images/*`
- `scripts/sync-fixtures.mjs`
- `apps/menu-web/src/data/`: `contracts.ts`, `menu-repository.ts`, `index.ts`, `mock/` e cópias sincronizadas
- `apps/menu-web/src/features/menu/domain/`: `menu.ts`, `dietary-tags.ts`, `resolve-menu.ts` e testes
- `apps/menu-web/src/styles/tokens.css`, `apps/menu-web/public/mock/*`

**Arquivos modificados:** `layout.tsx` (fonte, tokens e tema), `package.json` (`test` e `"type": "module"`), `tsconfig.json` (`allowImportingTsExtensions`) e a documentação.

**Funcionalidades implementadas:** conversão do grafo do contrato (categorias, subcategorias, horários, tamanhos, combos, grupos aninhados, indisponibilidade, proteção contra laços), classificação de alergênicos, repositório mock isolado por restaurante, com latência e falha simuladas, e tokens dos dois temas.

**Decisões técnicas:** 008 a 010 em `docs/decisions/README.md`. O restaurante mock se chama Chill Burger para combinar com o letreiro da foto fornecida.

**Validação executada:**

| Comando | Resultado |
|:--|:--|
| `npm test` | 50 testes aprovados, incluindo o exemplo 5.20 lido do `MODELS.md` e o checklist da seção 10 nos mocks |
| `npm run lint` | Sem erros |
| `npx tsc --noEmit` | Sem erros |
| `npm run build` | Sucesso |
| Rota temporária com repositório, resolvedor e temas | HTTP 200; dados dos dois restaurantes e temas claro e escuro conferidos por captura; rota removida |

**Problemas encontrados:**
- O Node avisava sobre o tipo de módulo nos testes. Resolvido com `"type": "module"`.
- O primeiro recorte do logo cortaria as letras no círculo. Recorte refeito.
- O `tsc` falhou uma vez por tipos gerados para a rota temporária. Passou depois do build seguinte.

**Pendências:**
- A foto `refrigerante.jpg` mostra uma marca real; substituir antes de qualquer uso público.

**Commit:** Fases 1, 2 e 3A registradas no commit inicial `cab9148`, a pedido do responsável.

## 2026-11-08 — Fase 3B: telas principais do menu

**Etapa:** apresentação, identificação do restaurante, destaques, listagem e três modos.

**Arquivos criados:**
- `apps/menu-web/src/app/[restaurante]/page.tsx`, `apps/menu-web/src/app/[restaurante]/menu/page.tsx`, `apps/menu-web/src/app/icon.svg`
- `apps/menu-web/src/features/menu/components/`: `PresentationScreen`, `MenuBrowser`, `CategoryNavigation`, `ViewModeTabs`, `ProductViews`, `RestaurantAvatar`, `ThemeToggle`, `icons` e estilos
- `apps/menu-web/src/features/menu/domain/`: `browse.ts`, `restaurant.ts`, `time-window.ts` e testes

**Arquivos modificados:** `resolve-menu.ts` (regra de horário reaproveitada), `menu-repository.ts` e perfis mock (`timeZone`), `layout.tsx` (tema salvo), `page.tsx` da raiz, `tokens.css` e a documentação.

**Funcionalidades implementadas:** tela de apresentação com status de funcionamento; cabeçalho no estilo de perfil; destaques por categoria com opção "Todos"; barra fixa de categorias ao rolar; modos grade, um por vez e lista; item esgotado identificado; imagem provisória para produto sem foto; tema claro e escuro salvo no navegador; categoria e modo preservados na URL.

**Decisões técnicas:** 011 a 013 em `docs/decisions/README.md`.

**Validação executada:**

| Verificação | Resultado |
|:--|:--|
| `npm test` | 73 testes aprovados |
| `npm run lint`, `npx tsc --noEmit`, `npm run build` | Sem erros |
| Roteiro no Chrome sem interface, em servidor de produção | Trocas de modo e categoria, recarga da página, tema, parâmetros inválidos e os dois restaurantes conferidos; nenhum erro no console |
| Largura de 320, 390 e 1280 px | Sem rolagem horizontal |
| Restaurante inexistente | HTTP 404 |

**Problemas encontrados e soluções:**
- O nome "Hambúrgueres" era cortado no destaque. O destaque ficou mais largo.
- O navegador acusava falta de favicon. Foi criado `icon.svg`.

**Não validado:** navegador Safari e aparelho físico. A validação usou o Chrome em largura de celular.

**Pendências para a Fase 3C:** busca, detalhe do produto, adicionais, estados de carregamento e erro, e página 404 em português. Por enquanto, tocar em um produto não abre nada.

**Commit:** registrada na branch `feature/menu-telas-principais`, integrada a `develop`, seguindo o fluxo definido na decisão 014.

## 2026-11-08 — Fase 3C: busca, detalhe e estados

**Etapa:** conclusão da aplicação do cliente.

**Arquivos criados:**
- `apps/menu-web/src/app/[restaurante]/menu/[produto]/`: `page.tsx` e `loading.tsx`
- `apps/menu-web/src/app/[restaurante]/`: `loading.tsx`, `error.tsx`, `menu/loading.tsx`
- `apps/menu-web/src/app/not-found.tsx`
- `apps/menu-web/src/features/menu/`: `load-menu.ts`, `domain/search.ts`, `domain/product-detail.ts` e testes
- `apps/menu-web/src/features/menu/components/`: `SearchBox`, `ProductDetail`, `ImageCarousel`, `BackLink`, `Skeletons` e estilos

**Arquivos modificados:** `MenuBrowser`, `ProductViews`, `menu.ts`, `resolve-menu.ts`, `icons.tsx`, `menu.module.css`, a página do menu e a documentação.

**Funcionalidades implementadas:** busca por prato e categoria, sem diferenciar acentos, preservada na URL e entre os modos; contagem de resultados e estado sem resultados; detalhe do produto com carrossel, preço, descrição, calorias, alergênicos, restrição de idade, ingredientes removíveis, tamanhos, combos, adicionais com valor individual, adicionais indisponíveis visíveis e sem seleção, e grupos aninhados; telas de carregamento, erro com nova tentativa e página não encontrada em português.

**Decisões técnicas:** 015 e 016 em `docs/decisions/README.md`.

**Validação executada:**

| Verificação | Resultado |
|:--|:--|
| `npm test` | 97 testes aprovados |
| `npm run lint`, `npx tsc --noEmit`, `npm run build` | Sem erros |
| `npm audit --omit=dev` | 0 vulnerabilidades em produção |
| Busca no Chrome sem interface, em servidor de produção | Nome, categoria, sem acento, sem resultado, limpar, troca de modo e restauração pela URL conferidos |
| Detalhe | Item com adicionais, tamanhos, combo, esgotado e sem foto conferidos |
| Retorno do detalhe | Filtros e posição de rolagem preservados (520 px antes e depois) |
| Largura de 320 e 1280 px, no detalhe e na busca | Sem rolagem horizontal |
| Carregamento com `MOCK_DELAY_MS=3000` | Esqueleto exibido e substituído pelo conteúdo |
| Falha com `MOCK_FAIL=1` | Tela de erro exibida; o console mostra apenas o erro da falha simulada |

**Não validado:** recuperação após nova tentativa bem-sucedida, pois a falha simulada é permanente; Safari e aparelho físico; imagens de domínios reais.

**Pendências:** nenhuma funcionalidade pendente na aplicação do cliente nesta etapa. Pontos de contrato seguem em `BACKEND_INTEGRATION.md`.

**Commit:** registrada na branch `feature/menu-busca-detalhe`, integrada a `develop`, seguindo o fluxo definido na decisão 014.

## 2026-11-08 — Fase 4A: base do app do garçom

**Etapa:** estrutura e navegação, login, tela principal e identificação da mesa.

**Arquivos criados em `apps/waiter-mobile`:**

- `lib/app/`: `app.dart`, `router.dart`, `auth_redirect.dart`, `main_shell.dart`, `pending_tab_screen.dart`, `providers.dart`, `theme.dart`.
- `lib/features/auth/`: `domain/{user_session,auth_repository}.dart`, `data/{mock_users,mock_auth_repository}.dart`, `presentation/{session_controller,login_screen}.dart`.
- `lib/features/tables/`: `domain/{table_number,table_repository}.dart`, `data/{mock_tables,mock_table_repository}.dart`, `presentation/{table_entry_screen,table_keypad,table_screen}.dart`.
- `test/app/auth_redirect_test.dart`, `test/features/auth/mock_auth_repository_test.dart`, `test/features/tables/{table_number,mock_table_repository}_test.dart`.

**Arquivos modificados:** `lib/main.dart`, `test/widget_test.dart`, `pubspec.yaml`, `pubspec.lock`, `AndroidManifest.xml` e `Info.plist` (nome exibido "Comanda"), além de `README.md` e dos documentos em `docs/`.

**Funcionalidades:**

- Login com contas de demonstração, erros de campos vazios, credenciais e comunicação, e saída da sessão.
- Proteção de rotas conforme a sessão, que traz o restaurante do usuário.
- Tela principal com teclado numérico, limite de quatro dígitos, apagar, limpar e três abas.
- Identificação da mesa no restaurante da sessão, com aviso de mesa inexistente e de falha na consulta.
- Tela da mesa vazia. "Mesas abertas" e "Cardápio" são abas provisórias, e "Adicionar itens" fica desabilitado até a 4B.

**Decisões técnicas:** ver decisões 017 a 020. Foram adicionados `go_router`, `flutter_riverpod` e `flutter_localizations` (do próprio SDK). `intl` entra quando houver preços, na 4B. A cópia dos fixtures para o app também passa para a 4B, pois o cardápio ainda não é usado.

**Validação:**

- `flutter test`: 33 aprovados, 0 falhas. `flutter analyze`: sem problemas.
- Emulador Android (API 37): login incorreto e correto, mesa 99 inexistente, apagar dígitos, abrir a mesa 12, voltar com teclado limpo, troca de abas e saída, conferidos por captura de tela com o app em primeiro plano.
- Larguras de 320 x 568 e teclado do celular aberto: cobertos por teste de widget. O emulador usa teclado físico, então o teclado virtual não apareceu nele.

**Não verificado:** iOS (sem Mac), aparelho físico e bloqueio de orientação em uso real.

**Problemas e soluções:** um teste procurava "Trocar de mesa" como rótulo de acessibilidade, mas o botão o expõe como dica; o teste passou a usar `find.byTooltip`. O teclado numérico foi alinhado à parte inferior para ficar ao alcance do polegar.

**Pendências:** contrato de autenticação e de mesas; fonte definitiva do app; retorno sobre a mensagem do protótipo "A comanda é aberta no caixa quando o pedido for enviado", omitida por não ter regra confirmada.

**Commit:** registrada na branch `feature/app-base`, integrada a `develop`, seguindo o fluxo definido na decisão 014.

## 2026-11-08 — Fase 4B: lançamento de pedidos

**Etapa:** listagem e busca de produtos, personalização, revisão, envio simulado e confirmação.

**Arquivos criados em `apps/waiter-mobile`:**

- `assets/mock/restaurants/`: cópia dos cardápios mock.
- `lib/core/`: `money.dart`, `widgets/{bottom_action_bar,button_spinner,quantity_stepper,sold_out_badge}.dart`.
- `lib/features/catalog/`: `domain/{catalog,catalog_repository,catalog_search}.dart`, `data/{pos_menu_dto,resolve_catalog,mock_catalog_repository}.dart`, `presentation/catalog_screen.dart`.
- `lib/features/order/`: `domain/{item_configuration,order_draft,order_repository}.dart`, `data/mock_order_repository.dart`, `presentation/{order_draft_controller,item_screen,option_group_section,review_screen,order_sent_screen}.dart`.
- `test/core/money_test.dart`, `test/features/catalog/*`, `test/features/order/*`, `test/order_flow_test.dart`.

**Arquivos modificados:** `lib/app/{auth_redirect,providers,router,theme}.dart`, telas de login, teclado e mesa, `pubspec.yaml`, `scripts/sync-fixtures.mjs` e os documentos em `docs/`.

**Funcionalidades:**

- Cardápio agrupado por categoria, com código, preço e produto esgotado identificado. Busca pelo nome, sem acentos, ou pelo início do código.
- Personalização com quantidade, retirada de ingredientes, adicionais, molhos aninhados, tamanhos, combos e observação. O botão indica o que falta escolher.
- Revisão com alteração de quantidade, edição, remoção com "Desfazer", inclusão de mais itens e total.
- Envio simulado, com tratamento de falha sem perder o pedido, e confirmação com mesa, número do pedido e resumo.
- Rascunho separado por mesa, mantido ao sair e voltar.

**Decisões técnicas:** ver decisões 021 a 025. O pacote `intl`, previsto na etapa anterior, não foi necessário.

**Validação:**

- `flutter test`: 118 aprovados, 0 falhas. `flutter analyze`: sem problemas. `npm test` na web: 97 aprovados, 0 falhas.
- Emulador Android (API 37): cardápio, personalização com ingrediente retirado, adicional e molho obrigatório, resumo, envio, confirmação e retorno ao teclado, conferidos por captura de tela.
- Busca, edição, remoção, desfazer, falha no envio, erro do cardápio, tela de 320 x 568: cobertos por testes de widget, sem passagem manual no emulador.

**Não verificado:** iOS (sem Mac), aparelho físico e teclado virtual no emulador.

**Problemas e soluções:**

- O comando usado para registrar o commit da 4A gravou este arquivo com a acentuação corrompida, e a versão errada entrou no commit `26a60be`. A codificação foi revertida, e a comparação com a versão anterior confirmou que nada se perdeu.
- A leitura em cache dos arquivos do mock travava os testes seguintes; o mock passou a ler sem cache.
- Os testes apontaram excesso de largura e altura com textos longos na barra de resumo, no total e na quantidade, e os componentes passaram a se ajustar.
- A mensagem "adicionado" continuava visível fora do cardápio e cobria botões; agora ela é fechada ao sair da tela.
- Ingredientes ocupavam uma linha inteira cada; voltaram a ficar lado a lado, como no protótipo.

**Pendências:** pedidos enviados ainda não aparecem na mesa, o que fica para a 4C. Contrato de envio, retirada de ingredientes em `OrderItem` e cálculo de totais continuam sem definição.

**Commit:** registrada na branch `feature/app-pedido`, integrada a `develop`, seguindo o fluxo definido na decisão 014.

## 2026-11-08 — Fase 4C: mesas, comandas e fechamento

**Etapa:** consulta de mesas abertas e comandas, cardápio para consulta, fechamento e preparação para perfis.

**Arquivos criados em `apps/waiter-mobile`:**

- `lib/core/time.dart` e `lib/core/widgets/{choice_pills,load_error_view,search_field,surface_card}.dart`.
- `lib/features/checks/`: `domain/{table_check,check_repository}.dart`, `data/{mock_checks,mock_check_store,mock_check_repository}.dart`, `presentation/{check_providers,check_widgets,open_tables_screen,close_check_screen}.dart`.
- `lib/features/catalog/presentation/{menu_consult_screen,catalog_widgets}.dart`.
- `lib/features/auth/domain/access_policy.dart`.
- `test/checks_flow_test.dart`, `test/core/time_test.dart`, `test/features/checks/*`, `test/features/catalog/catalog_labels_test.dart`, `test/features/auth/access_policy_test.dart`.

**Arquivos removidos:** `lib/app/pending_tab_screen.dart`, a aba provisória.

**Arquivos modificados:** `lib/app/{auth_redirect,providers,router,theme}.dart`, sessão e contas mock, mock de pedidos, telas de cardápio, opções, revisão, confirmação e mesa, testes existentes e os documentos em `docs/`.

**Funcionalidades:**

- Mesas abertas de todo o restaurante, com total, origem, itens e horário, busca por mesa, filtro por origem e atualização ao puxar a lista.
- Comanda da mesa em lista única, alimentada pelos pedidos enviados, inclusive em comanda já aberta.
- Confirmação com atalho para ver a comanda da mesa.
- Fechamento com conferência do consumo, aviso de itens não enviados e tratamento de falha.
- Cardápio para consulta, com busca, filtro por categoria e detalhes expansíveis.
- Sessão com perfil, conta de caixa de demonstração e ponto único de verificação de acesso, que libera tudo na V1.

**Decisões técnicas:** ver decisões 026 a 029.

**Validação:**

- `flutter test`: 156 aprovados, 0 falhas. `flutter analyze`: sem problemas. A web não foi alterada nesta etapa.
- Emulador Android (API 37): mesas abertas, detalhes do cardápio, comanda aberta e fechamento com a conta de caixa, conferidos por captura de tela.
- Pedido enviado aparecendo na comanda, soma em comanda aberta, filtros, buscas, erros, falha no fechamento, descarte de itens não enviados e tela de 320 x 568: cobertos por testes de widget, sem passagem manual no emulador.

**Não verificado:** iOS (sem Mac), aparelho físico e teclado virtual no emulador.

**Problemas e soluções:**

- A mensagem de fechamento cobria o botão do teclado de mesa por 4 segundos; passou a durar 2.
- Os filtros ficavam centralizados quando cabiam na tela; passaram a alinhar à esquerda.
- Um teste terminava com a comanda ainda recarregando sob a confirmação, o que deixava um temporizador pendente; o teste passou a concluir a navegação.

**Pendências:** matriz de permissões, regras de pagamento, divisão de conta, descontos, taxas e cancelamentos; nome do garçom na comanda (os Models só têm `employeeId`); contrato para ler e fechar comandas pelo app.

**Commit:** registrada na branch `feature/app-comandas`, integrada a `develop`, seguindo o fluxo definido na decisão 014.

## 2026-11-08 — Fase 5: testes e refinamento

**Etapa:** verificação dos fluxos, estados, acessibilidade, usabilidade e consistência dos mocks.

**Arquivos criados:** `apps/waiter-mobile/test/quality_test.dart` e `apps/waiter-mobile/test/mock_consistency_test.dart`.

**Arquivos modificados:** `table_entry_screen.dart`, `option_group_section.dart`, `test/widget_test.dart`, `test/order_flow_test.dart` e os documentos em `docs/`.

**Lista de verificação por tela do app** (testes de widget, 390 x 844):

| Tela | Toque e contraste | Texto ampliado 1,3x e 1,6x |
|:--|:--|:--|
| Login, teclado de mesa | Aprovado | Aprovado |
| Mesas abertas, cardápio para consulta | Aprovado | Aprovado |
| Comanda, fechamento | Aprovado | Aprovado |
| Catálogo, personalização, revisão, confirmação | Aprovado | Aprovado |

**Também verificado:**

- Mocks: identificadores únicos, ligações válidas, limites de grupos, regra de ingredientes, comandas com mesas, produtos e totais coerentes.
- Botão voltar do sistema na confirmação e durante o envio.
- Toques repetidos no login, no envio e no fechamento geram uma única operação.
- Indicador de carregamento em mesas abertas, cardápio e comanda.
- Emulador Android: busca por código e pedido enviado aparecendo na comanda.
- Web: recuperação depois de falha temporária, com uma simulação removida ao final, confirmada na página de produto. As páginas de apresentação e de menu usam o mesmo componente de erro, mas o servidor ainda iniciava nessas duas tentativas.

**Problemas e soluções:**

- O traço do teclado sem número tinha contraste insuficiente; passou a usar cor mais escura.
- O botão de adicionar molho não tinha rótulo para leitores de tela; agora tem.
- A dica do grupo de opções estourava a largura com texto ampliado; agora quebra a linha.
- "Sair" descartava pedidos não enviados sem aviso; agora pede confirmação (decisão 030).

**Validação final:**

- App: `flutter test` com 188 aprovados e 0 falhas; `flutter analyze` sem problemas.
- Web: `npm test` com 97 aprovados e 0 falhas; lint, TypeScript e build sem erros; `npm audit --omit=dev` sem vulnerabilidades.

**Não verificado:** iOS (sem Mac), aparelho físico, Safari e teclado virtual completo. O emulador exibe apenas uma barra flutuante, e o comportamento com teclado aberto está coberto por teste de widget.

**Pendências:** definição da API das aplicações, contratos de autenticação, mesas, pedidos e comandas, regras de pagamento e permissões, identificador final do app, fonte definitiva e fotos definitivas (`refrigerante.jpg` mostra marca real).

**Commit:** registrada na branch `feature/refinamento`, integrada a `develop`, seguindo o fluxo definido na decisão 014.
