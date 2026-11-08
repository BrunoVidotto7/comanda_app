# Integração com o backend

**Nenhuma integração foi implementada.** Este documento registra a correspondência com os Models e o que falta definir.

## Natureza do MODELS.md

`contracts/MODELS.md` documenta a biblioteca `lib-pos-integration`, ou seja, o contrato entre a plataforma de pedidos e cada integração com um POS. Ele não é a API das aplicações:

- Os endpoints `/internal/v2/*` são internos, e o campo `config` costuma conter credenciais.
- O site e o app **não devem chamar** esses endpoints.
- Os formatos de dados servem de referência para tipos e mocks.

**Pendência principal:** quem define a API consumida pelas aplicações. Situação em 2026-11-08: ainda sem resposta.

## Correspondência planejada

| Necessidade | Referência nos Models | Situação |
|:--|:--|:--|
| Cardápio | `IMenuResponse` (seção 5) | Coberto |
| Preço e disponibilidade atuais | `ILightMenuResponse` (seção 6) | Coberto; não entra na V1 |
| Prévia de valores | `ITotalsResponse` (9.4) | Coberto |
| Envio do pedido | `SubmitOrderRequest`, `ISubmitOrderResponse` | Parcial |
| Comanda | `IPosCheck`, `ICheckItem` (9.1, 9.7) | Parcial |
| Fechamento | `PayCheckRequest` (8.14) | Parcial |
| Validação de mesa | `ValidateTableRequest` (8.15) | Resposta indefinida (9.13) |
| Dados do restaurante | `IStoreConfigurationResponse` (9.10) | Parcial |

## Decisões de negócio confirmadas

| Tema | Decisão |
|:--|:--|
| Tipo de pedido à mesa | `DINEIN`, com `dineInPriceOverride`, senão `price`, e `dineinFlag` |
| Comanda | Lista única de itens, como em `IPosCheck` |
| Fechamento | Pode ocorrer no app e no caixa, sem regras de pagamento na V1 |
| Estado de mesa | Somente "comanda aberta" |
| Campo `included` | Ignorado no preço e não exibido até confirmação |
| Restaurantes | Vários; o QR Code identifica o restaurante, não a mesa |
| Moeda e idioma | BRL e pt-BR |
| Combos e tamanhos | Incluídos na V1; swap sell fora |

## Informações ausentes nos Models

Os tipos usados para cobrir estas lacunas serão marcados como provisórios no código.

| Lacuna | Impacto |
|:--|:--|
| Identificador do restaurante nas requisições | Rotas da web e sessão do app |
| Usuário, autenticação, perfis e nome do garçom (há só `employeeId`) | Login, perfis e identificação de quem atende |
| Entidade mesa e lista de mesas | Identificação da mesa |
| Número da mesa em `IPosCheck` e `SubmitOrderRequest` (só `displayText`, `notes` ou `config`) | Vínculo entre comanda e mesa |
| Como adicionar pedido a uma comanda já aberta | Novos pedidos na mesma mesa |
| Como representar a remoção de um ingrediente em `OrderItem` | "Sem tomate" chegar à cozinha |
| Fechamento sem pagamento; lista de formas de pagamento (`tenderId`, só em `pos-data` livre) | Fechamento real |
| Status de preparo do pedido | Acompanhamento pela equipe |
| Logo, foto e descrição do restaurante | Tela de apresentação |
| Moeda e fuso horário | Formatação e horários das seções |
| Coluna de imposto para `DINEIN` (há `seatTax`, mas não `dineInTax`) | Impostos; o front não os calcula |
| Indicação de preços com ou sem imposto incluído | Exibição do resumo |

## Interpretações provisórias na web

Pontos em que os Models não são explícitos. A confirmar com o backend.

| Ponto | Interpretação atual |
|:--|:--|
| `availableHours` com `close` menor que `open` | A janela atravessa a meia-noite |
| Fuso horário | Campo provisório `presentation.timeZone` no perfil; os Models não informam o fuso do restaurante |
| Status "aberto agora" | Calculado por `IStoreConfigurationResponse.hours`, ignorando linhas com `opening: 0` ou `seat: 0` |
| Domínios das imagens reais | A definir, pois `next/image` exige autorizar os domínios em `next.config.ts` |
| Valores `SOFT`, `SUGARED` e `NGCI` em `allergens` | Não exibidos, pois o significado não está definido |
| Perfil do restaurante | `store` segue `IStoreConfigurationResponse`; `presentation` (logo, capa, descrição) é provisório |
| Preço a partir de, em produtos com tamanhos | Menor preço entre os tamanhos disponíveis |

## Abstrações provisórias no app

| Abstração | Referência nos Models | O que falta definir |
|:--|:--|:--|
| `AuthRepository`, `UserSession` | Nenhuma | Autenticação, formato da sessão, usuário, perfis e vínculo com o restaurante |
| `TableRepository.tableExists` | `ValidateTableRequest` (8.15), resposta indefinida (9.13) | Resposta da validação, faixa de números aceita e como o app acessa essa consulta |
| `CatalogRepository.getCatalog` | `IMenuResponse` (seção 5), lido por `PosMenuDto` | Como o app recebe o cardápio e o identificador do restaurante |
| `OrderRepository.submitOrder`, `SubmittedOrder` | `SubmitOrderRequest` (8.12), `ISubmitOrderResponse` (9.5) | Contrato de envio, número da mesa no pedido e inclusão em comanda já aberta |
| `CheckRepository`, `TableCheck` | `IPosCheck` (9.7), `ICheckItem` (9.1), `GetCheckRequest` e `PayCheckRequest` (8.14) | Como o app lista e lê comandas, número da mesa na comanda e fechamento sem pagamento |
| `UserRole`, `canPerform` | Nenhuma | Perfis e matriz de permissões |

Correspondência prevista para o envio real, ainda sem implementação: cada `OrderLine` vira um `OrderItem`, e cada opção vira uma linha em `modifiers`, ligada por `uniqueId` e `parentId`. A observação corresponde a `specialNotes`.

Pontos sem definição, além das lacunas já listadas:

- Retirada de ingrediente: o app registra "sem Tomate" no pedido, mas os Models não dizem como isso chega em `OrderItem`.
- `minChoices`: o app trata como quantidade mínima desde o início (decisão 025).
- Total do pedido: o app soma os itens, sem consultar `ITotalsResponse`.

## Regras dos Models a respeitar

- O cardápio é um grafo: entidades em lista plana, identificadas por `type` + `id`, ligadas por `links`.
- A ordem de `root` e de `links` define a ordem de exibição.
- Molhos são grupos `MODI`, inclusive aninhados, e não um tipo próprio.
- Ingredientes removíveis são grupos `INGR` com `defaultQuantity: 1`.
- O preço de um tamanho é integral; o preço de uma opção é um acréscimo.
- O código do produto é `plu`, opcional e textual.
- `allergens` mistura alergênicos com etiquetas de dieta, picância e bebidas (seção 5.11).
- Valores monetários vêm na unidade principal da moeda, nunca em centavos.
- Números de exibição do pedido: `customerCheckNumber`, senão `number`.
