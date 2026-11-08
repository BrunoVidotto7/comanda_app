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
