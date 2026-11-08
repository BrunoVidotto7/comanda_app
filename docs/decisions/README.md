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

## 007. Identificadores do app são provisórios (2026-11-08)

O app foi criado com `com.comanda.waiter_mobile`, pois "Comanda" é um nome provisório. Convém definir o identificador final antes de publicar nas lojas, pois ele não pode ser trocado depois da publicação.

## 008. Testes de domínio da web com o executor nativo do Node (2026-11-08)

O Node 22 executa TypeScript e tem `node:test`, então as regras puras não precisam de biblioteca. Por isso, os módulos de `data` e `domain` importam uns aos outros com a extensão `.ts`. A web passou a usar `"type": "module"`. Um executor de testes de componentes só será avaliado se as próximas etapas precisarem.

## 009. Regras de apresentação do cardápio (2026-11-08)

`resolveMenu` oculta categorias sem produto visível, para não exibir destaques vazios. Mantém produtos e adicionais com `available: false`, identificados como indisponíveis. Exclui itens com `dineinFlag: 0`. Swap sell não é resolvido na V1.

## 010. Imagens dos mocks com caminho relativo (2026-11-08)

Nos mocks, `IMAGE.url` usa caminhos como `/mock/classico.jpg`, servidos pela própria aplicação. O contrato exige HTTPS público, o que passa a valer com dados reais.

## 011. Horários calculados no fuso do restaurante (2026-11-08)

Os Models não informam o fuso. O perfil provisório tem o campo `presentation.timeZone`, e o servidor usa esse fuso para decidir horários de categorias e o status de funcionamento. Assim, o resultado não depende de onde o servidor está hospedado.

## 012. Filtros e modos sem nova consulta ao servidor (2026-11-08)

O cardápio inteiro já chega à página, então a troca de categoria e de modo usa a URL e `history.replaceState`. A resposta é imediata no celular, e o endereço pode ser recarregado sem perder o estado.

## 013. Identidade visual segue o protótipo (2026-11-08)

Cores e fonte vêm do protótipo aprovado. Da referência leadsfood foram adotados os padrões de navegação, como a barra fixa de categorias ao rolar. O destaque visual fica nas fotografias.

## 014. Fluxo de branches (2026-11-08)

`main` é a branch de deploy e recebe apenas o merge final de `develop`. Todo trabalho novo parte de `develop` em uma branch própria e volta para `develop` por merge. Ninguém faz commit direto em `main`. O commit inicial `cab9148` é anterior a essa regra e é a base das duas branches.

## 015. Busca limitada a nome do prato e da categoria (2026-11-08)

Segue a especificação. A busca ignora acentos e maiúsculas, e o nome de uma categoria traz todos os seus produtos. Enquanto há busca ativa, o bloco de perfil sai da tela para os resultados aparecerem acima do teclado.

## 016. Detalhe do produto em rota própria (2026-11-08)

O detalhe tem endereço próprio, com carregamento e erro independentes. Ao voltar de um produto aberto pelo menu, a navegação usa o histórico do navegador e mantém a posição da rolagem. Em um link aberto diretamente, o botão leva ao menu.

## 017. Tela principal do app é a identificação da mesa (2026-11-08)

Segue o protótipo: depois do login, o garçom cai no teclado numérico, com três abas na parte inferior. O teclado fica próximo do botão de abrir, ao alcance do polegar.

## 018. Sessão em memória e contas de demonstração por restaurante (2026-11-08)

Fechar o app exige novo login, pois persistir a sessão depende do contrato de autenticação. Há uma conta para cada restaurante mock, o que comprova o isolamento. A dica de demonstração vem de `loginHintProvider`, que deve ser `null` com a autenticação real.

## 019. App somente em retrato e com a fonte do sistema (2026-11-08)

O app é otimizado para smartphones em uso com uma mão, então a orientação fica travada em retrato. A fonte do sistema evita uma dependência ou um asset extra nesta etapa. Adotar Plus Jakarta Sans, como no protótipo, é uma troca simples no tema.

## 020. Mesa identificada apenas pelo número (2026-11-08)

Os Models só definem `ValidateTableRequest`, com `tableNumber` textual, e não têm entidade mesa. `TableRepository.tableExists` reflete isso. A lista de mesas do mock é fictícia e serve para simular a validação. Zero à esquerda é ignorado no teclado, para 07 e 7 serem a mesma mesa.

## 021. Leitura do cardápio repetida em Dart (2026-11-08)

O app converte o grafo do contrato com as mesmas regras do `resolveMenu` da web, pois as tecnologias são diferentes e não compartilham código. Os testes usam os mesmos dados mock. Os horários de categorias usam o relógio do aparelho, que está no restaurante, e por isso o app não precisa de biblioteca de fuso horário.

## 022. Valores em centavos e total apenas dos itens (2026-11-08)

As contas usam inteiros para não acumular erro de arredondamento, e `formatBrl` dispensa o pacote `intl`. O resumo mostra a soma dos itens e deixa claro que não inclui impostos ou taxas, pois não há contrato confirmado para `ITotalsResponse` no app.

## 023. Rascunho do pedido por mesa, em memória (2026-11-08)

O garçom pode sair de uma mesa e voltar sem perder o que montou. O rascunho é apagado ao enviar o pedido ou ao trocar de usuário, e não sobrevive ao fechamento do app, pois persistir dados dependeria de uma definição de negócio.

## 024. Quantidade por linha limitada a 20 (2026-11-08)

O limite vem do protótipo. Os Models não definem um máximo, então ele é uma regra da interface e pode mudar.

## 025. Quantidade mínima da opção vale desde o início (2026-11-08)

`minChoices` é aplicado literalmente: a opção já começa com essa quantidade e não pode ficar abaixo dela. Os dados mock usam sempre zero, e a interpretação precisa de confirmação do backend.

## 026. Comandas mock alimentadas pelo envio de pedidos (2026-11-08)

Os mocks de pedido e de comanda compartilham a memória `MockCheckStore`, para o fluxo ser coerente do envio ao fechamento. Ela começa com comandas fictícias e reinicia junto com o app. Novos pedidos entram na comanda já aberta, em lista única.

## 027. Fechamento sem pagamento (2026-11-08)

Segue a decisão de permitir o fechamento no app e no caixa, que substitui o aviso do protótipo de que ele só ocorre no caixa. O app confere o consumo, confirma e informa que não registra forma de pagamento. Itens ainda não enviados da mesa são descartados, com aviso antes da confirmação.

## 028. Perfis preparados, sem matriz de permissões (2026-11-08)

A sessão traz o perfil, garçom ou caixa, e `canPerform` centraliza a verificação. Na V1, ela libera tudo e só o fechamento passa por ela, pois as regras por perfil não foram definidas.

## 029. Origem da comanda em vez do nome do garçom (2026-11-08)

A lista mostra todas as comandas do restaurante e indica "App" ou "Caixa" por `isOpenedByPosEmployee`, como no protótipo. O nome de quem atende não aparece porque os Models só têm `employeeId`.

## 030. Confirmação ao sair da conta (2026-11-08)

"Sair" fica no alto da tela principal e descarta os rascunhos de todas as mesas. A confirmação acrescenta um toque a uma ação rara e evita perder pedidos por engano.
