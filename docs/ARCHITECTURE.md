# Arquitetura

Este documento separa o que já existe do que está planejado. Só a seção "Estado atual" descreve código implementado.

## Estado atual

- Monorepo com `apps/menu-web` (Next.js 16.4.5, App Router, TypeScript, sem Tailwind) e `apps/waiter-mobile` (Flutter 3.47.5, Android e iOS).
- A web tem as rotas `/[restaurante]` (apresentação), `/[restaurante]/menu` (identificação, destaques, busca e três modos) e `/[restaurante]/menu/[produto]` (detalhe com adicionais), com telas de carregamento, erro e página não encontrada. O app Flutter tem login, proteção de rotas, tela principal com teclado de mesa e três abas, o fluxo do pedido (cardápio com busca, personalização, revisão, envio simulado e confirmação), mesas abertas, comanda da mesa, fechamento e cardápio para consulta.
- A web não tem dependências além das geradas pelo projeto. O app usa `go_router`, `flutter_riverpod` e `flutter_localizations`.
- No app, `lib/app/providers.dart` é o ponto único de troca entre mocks e implementações reais.
- `contracts/MODELS.md` é a cópia versionada da referência de modelos.
- `contracts/fixtures/` guarda os mocks de dois restaurantes (`chill-burger` e `bar-da-praca`) e as fotos otimizadas. `scripts/sync-fixtures.mjs` copia esses arquivos para a web e para o app, e um teste em cada aplicação acusa cópias desatualizadas.
- Na web, já existem:
  - `src/data/`: tipos dos Models, interface `MenuRepository`, mock e ponto único de troca em `index.ts`.
  - `src/features/menu/domain/`: `resolveMenu`, que converte o grafo do contrato na árvore usada pelas telas.
  - `src/styles/tokens.css`: tokens dos temas claro e escuro.
- Testes da web usam o executor nativo do Node (`npm test`).

## Princípios

- As aplicações são independentes e não compartilham código, pois usam tecnologias diferentes.
- O único dado compartilhado será o cardápio mock, para que os dois apps mostrem os mesmos produtos.
- As telas nunca acessam dados diretamente. Elas dependem de repositórios abstratos, com uma implementação mock agora e uma real quando houver contrato.
- Bibliotecas entram apenas na etapa em que forem usadas.

## Comunicação com o backend

As aplicações não se comunicam entre si. Cada uma falará com o backend por uma API que **ainda não foi definida**.

O `MODELS.md` descreve a comunicação entre a plataforma de pedidos e a integração com o POS. Esses endpoints são internos e transportam credenciais em `config`, então nunca serão chamados pelo site ou pelo app. Detalhes em [BACKEND_INTEGRATION.md](BACKEND_INTEGRATION.md).

## Vários restaurantes

O sistema atenderá vários restaurantes, e toda consulta de dados recebe a identificação do restaurante.

- **Web (planejado):** rotas sob `/[restaurante]`, com o identificador vindo do QR Code. A URL não identifica a mesa.
- **App:** o restaurante faz parte da sessão do usuário, e as consultas de mesa recebem esse identificador.
- **Mocks (planejado):** uma pasta por restaurante em `contracts/fixtures/restaurants/<id>/`, com pelo menos dois restaurantes para comprovar o isolamento dos dados.
- O formato definitivo do identificador depende do backend. Os Models só citam `venueId` em `RegistrationRequest`.

## Organização planejada: menu-web

```
src/
├─ app/[restaurante]/   Apresentação, menu e produto, com loading e error
├─ features/menu/
│  ├─ components/       Destaques, busca, modos de visualização, detalhe
│  └─ domain/           Resolvedor do grafo, busca, disponibilidade
├─ data/                Tipos, MenuRepository, mock e ponto único de troca
└─ styles/              Tokens de tema
```

Categoria, modo de visualização e busca ficam na URL (`categoria`, `modo` e `busca`). O detalhe do produto é identificado por tipo e id (por exemplo, `item-1001`), como o contrato exige. A página carrega os dados no servidor e entrega o cardápio pronto ao componente `MenuBrowser`, que troca filtros e modos no navegador, sem nova consulta.

## Organização planejada: waiter-mobile

```
lib/
├─ app/                 Rotas, tema e injeção de dependências
├─ core/                Dinheiro, erros e widgets comuns
└─ features/{auth,tables,catalog,order,checks}/
   ├─ data/             Implementações mock e DTOs
   ├─ domain/           Entidades, regras e interfaces de repositório
   └─ presentation/     Telas e estado
```

Perfis: a sessão carrega o perfil do usuário, e `canPerform` em `features/auth/domain/access_policy.dart` é o único ponto de verificação de acesso, que libera tudo na V1. Nenhuma matriz de permissões será criada sem definição.
