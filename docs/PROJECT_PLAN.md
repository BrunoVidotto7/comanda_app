# Plano de desenvolvimento

Cada etapa termina com validação, atualização do `PROJECT_LOG.md` e aprovação antes da próxima.

| Fase | Entrega | Validação | Situação |
|:--|:--|:--|:--|
| 1. Análise | Relatório e planejamento | Aprovação | Concluída |
| 2. Estrutura | Git, monorepo, projetos iniciais, documentação | Lint, build, análise, testes, execução | Concluída |
| 3A. Base web | Fixtures por restaurante, resolvedor, repositório, tema | Testes do grafo com o exemplo 5.20 | Concluída |
| 3B. Menu | Apresentação, identificação, destaques, listagem, três modos | Navegador em largura mobile | Concluída |
| 3C. Consulta | Busca, detalhe, adicionais, estados, refinamento | Fluxos e responsividade | Concluída |
| 4A. Base app | Navegação, tema, login, tela principal, mesa | Testes de widget e execução no Android | Concluída |
| 4B. Pedido | Catálogo, item, revisão, envio e confirmação simulados | Testes de regras e fluxo completo | Concluída |
| 4C. Gestão | Mesas, comandas, cardápio, fechamento, perfis | Fluxo do pedido ao fechamento | Concluída |
| 5. Refinamento | Testes de fluxo, erros, usabilidade, consistência dos mocks | Lista de verificação por tela | Concluída |
| 6. Integração | Mapeamento para contratos confirmados | Somente com contratos definidos | Bloqueada pela API |

## Dependências

- O fixture e o resolvedor do grafo vêm antes de qualquer tela de cardápio.
- Na web, a listagem precede os três modos, e estes precedem a busca integrada e o detalhe.
- No app, a ordem é login, mesa, catálogo, item, rascunho do pedido, revisão, envio e confirmação.
- Comanda, mesas abertas e fechamento dependem de o mock de envio alimentar as comandas.
- A Fase 6 depende da definição da API das aplicações.

## Escopo da V1

**Inclui:** tudo o que está na especificação, com combos e tamanhos no app, e fechamento de comanda disponível no app e no caixa.

**Não inclui:** carrinho do cliente, swap sell, divisão de conta, formas de pagamento, descontos, taxas e cancelamentos.

## Riscos e dependências externas

| Risco | Efeito | Tratamento |
|:--|:--|:--|
| API das aplicações indefinida | Bloqueia a Fase 6 | Repositórios abstratos; equipe de backend ainda não respondeu |
| Lacunas de mesa e comanda nos Models | Tipos provisórios podem mudar | Isolados e listados em `BACKEND_INTEGRATION.md` |
| Identificação do restaurante indefinida | Rotas e sessão podem mudar | Identificador tratado como texto opaco |
| iOS sem Mac disponível | Sem validação em iOS | Validar no Android; testar em iOS quando houver Mac |
| Licenças do Android não aceitas | Pode afetar builds futuros | Executar `flutter doctor --android-licenses` |

## Referência visual do menu (leadsfood, analisada em 2026-11-08)

Padrões a adotar na Fase 3:

- **Apresentação:** foto de capa, logo circular, status de funcionamento, nome, descrição curta e botão para abrir o cardápio.
- **Cabeçalho:** voltar, busca e seletor de modo com três ícones.
- **Destaques:** círculos com a foto da categoria e anel colorido na categoria ativa. Ao rolar, viram uma barra fixa de chips.
- **Grade:** três colunas de fotos, quase sem espaçamento, com o nome da categoria acima do grupo.
- **Feed:** foto grande, nome, descrição cortada com "mais".
- **Lista:** foto à esquerda, nome e descrição à direita.
- **Busca:** o campo substitui o cabeçalho, mantém o modo atual, mostra só as categorias com resultado e informa a quantidade, como "12 itens para ...". Ignora acentos.
- **Detalhe:** foto no topo até a borda, categoria, nome e descrição.

Diferenças em relação à referência, por exigência da especificação:

- Preços e adicionais aparecem nas telas do cardápio; a referência analisada não os mostra.
- A busca considera nome do prato e nome da categoria; a referência também encontra termos da descrição.
- A apresentação tem só o botão de início; os demais links da referência, como delivery e e-commerce, estão fora do escopo.

## Materiais pendentes

- Documento com os códigos D1, P3, P4, P5 e Q9, citados nas notas do protótipo. O responsável ainda não o tem; as lacunas conhecidas estão em `BACKEND_INTEGRATION.md`.
