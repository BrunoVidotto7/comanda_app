# Decisões técnicas

Novas decisões entram no fim desta lista.

## 001. Monorepo sem ferramenta de orquestração (2026-11-08)

As aplicações ficam em `apps/`, sem Turborepo, Nx ou workspaces. Com duas tecnologias e nenhum pacote comum, essas ferramentas não trariam benefício.

## 002. Único dado compartilhado é o cardápio mock (2026-11-08)

O arquivo-fonte ficará em `contracts/fixtures/` e será copiado para cada aplicação por um script pequeno, a ser criado na Fase 3A. O Flutter exige assets dentro do próprio pacote, e uma fonte única evita catálogos divergentes.

## 003. Identificação do restaurante em toda consulta (2026-11-08)

O sistema atende vários restaurantes. Os repositórios recebem o identificador como texto opaco, porque o formato definitivo depende do backend.

## 004. Web com CSS Modules e variáveis CSS (2026-11-08)

Os tokens do protótipo são simples e o tema claro/escuro é resolvido com variáveis, sem dependência extra. O projeto foi gerado sem Tailwind.

## 005. Flutter com go_router e flutter_riverpod, a adicionar quando usados (2026-11-08)

`go_router` atende a proteção de rotas e o fluxo do pedido. `flutter_riverpod`, sem geração de código, concentra a troca entre mock e implementação real e oferece estados de carregamento e erro. DTOs são escritos à mão, sem `freezed` nem `build_runner`.

## 006. Bibliotecas entram somente na etapa em que são usadas (2026-11-08)

Na Fase 2 só existem as dependências geradas pelos próprios projetos.

## 008. Testes de domínio da web com o executor nativo do Node (2026-11-08)

O Node 22 executa TypeScript e tem `node:test`, então as regras puras não precisam de biblioteca. Por isso, os módulos de `data` e `domain` importam uns aos outros com a extensão `.ts`. A web passou a usar `"type": "module"`. Um executor de testes de componentes só será avaliado se as próximas etapas precisarem.

## 009. Regras de apresentação do cardápio (2026-11-08)

`resolveMenu` oculta categorias sem produto visível, para não exibir destaques vazios. Mantém produtos e adicionais com `available: false`, identificados como indisponíveis. Exclui itens com `dineinFlag: 0`. Swap sell não é resolvido na V1.

## 010. Imagens dos mocks com caminho relativo (2026-11-08)

Nos mocks, `IMAGE.url` usa caminhos como `/mock/classico.jpg`, servidos pela própria aplicação. O contrato exige HTTPS público, o que passa a valer com dados reais.

## 007. Identificadores do app são provisórios (2026-11-08)

O app foi criado com `com.comanda.waiter_mobile`, pois "Comanda" é um nome provisório. Convém definir o identificador final antes de publicar nas lojas, pois ele não pode ser trocado depois da publicação.
