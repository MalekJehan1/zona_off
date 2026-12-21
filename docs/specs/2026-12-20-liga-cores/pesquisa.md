---
tipo: pesquisa
data: 2026-12-20
---

# Pesquisa — Liga Cores (v2, jogo 3/3)

## Pedido

Implementar o terceiro e último jogo da v2 na ordem definida na spec da v1 (§10): **Liga Cores** (após Tubos de Cor e Blocos). O jogo já consta no catálogo como "Em breve" (`idJogo: 'liga_cores'`).

## O que já existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart`)**: entrada `liga_cores` já cadastrada com `nmJogo: 'Liga Cores'`, `dsResumo: 'Ligue pontos iguais sem cruzar'`, `dsEmoji: '🌈'`, `categoria: CategoriaJogo.logica`, `disponivel: false`.
- **Roteamento (`lib/core/rotas/rotas.dart`)**: rota dinâmica `/jogo/:id` abre o jogo automaticamente ao marcar `disponivel: true`. Sem alteração.
- **Tela de Recordes (`lib/recordes/recordes_page.dart`)** e **Tela Inicial (`lib/hub/hub_page.dart`)**: leem `listarJogosDisponiveis()` e `listaJogo` automaticamente. Sem alteração.
- **Componentes prontos (`lib/core/componentes/`)**:
  - `cabecalho_jogo.dart` (voltar + título + `PilulaInfo` de nível)
  - `pilula_info.dart` (nível, pares ligados e preenchimento %)
  - `cartao_tabuleiro.dart` (grade quadrada N×N)
  - `botao_jogo.dart` (botão "Reiniciar nível")
  - `dialogo_resultado.dart` (nível concluído)
- **Feedback (`lib/core/feedback/vibracao.dart`)**: `vibrarLeve()` e `vibrarSucesso()`.
- **Sequência de dias (`lib/hub/hub_notifier.dart`)**: `registrarPartidaJogada()`.
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart`, `recorde_repositorio.dart`, `armazenamento_local.dart`, `leitor_json.dart`.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: já oferece `buscarCorCelulaVazia()`, `corLinha`, `corTintaSuave`, `corMenta`, `corSol`, `corCiano`, `corTextoSobreDestaque`, `usaNeon`, mas **não possui** as cores do cartão `liga_cores` nem o método de paleta `buscarCorLigaCores(int cdCor)`.

## Regra/mecânica na prévia e lacunas

Extraído de `docs/previas/estilo-brinquedo-claro.html` e `docs/previas/estilo-neon-escuro.html` (`FL_LEVELS`, `FL_COL`, `flLoad`/`flStart`/`flMove`/`flEnd`):

- **Mecânica validada na prévia**:
  - Grade quadrada **N×N** com pares de pontos coloridos (`pontaA` e `pontaB`).
  - Arrastar de uma ponta (ou de um ponto de um caminho já iniciado, truncando a partir dali) para células ortogonalmente vizinhas (sem diagonais).
  - Voltar uma célula sobre o próprio caminho apaga o último passo.
  - Não permite atravessar ponta de outra cor nem cruzar o próprio caminho.
  - Passar por cima do caminho de **outra cor** corta aquele caminho no ponto de cruzamento.
  - Quando o caminho já conecta as duas pontas da mesma cor, não estende além da ponta final.
  - **Vitória**: todos os pares conectados **e** 100% do tabuleiro preenchido.
  - **Aviso intermediário**: quando todos os pares estão conectados mas ainda há células vazias, exibe mensagem orientando a preencher os espaços vazios.
  - **Paleta da prévia (`FL_COL`)**: 6 cores (`#FF5F6B`, `#5CD3FF`, `#FFD24D`, `#3DDC97`, `#B45CFF`, `#FF9A4D`) — mais `#FF6BD6` como 7ª cor opcional para tabuleiros maiores.
  - **Gradiente do cartão claro**: `#FFC2DD` → `#FF8FC0`. No escuro: padrão radial dos demais cartões (`#8CA855FF` → `#100D26`).
  - **Miniatura na prévia (`ART.flow`)**: caminhos em L com pontas circulares em 3 cores (`#FF6B5B`, `#FFBF2E`, `#34AAFF`).

- **Lacunas encontradas na prévia**:
  1. **Apenas 3 níveis fixos**: precisa de um gerador determinístico com progressão contínua (5×5 → 6×6 → 7×7) e **100% de garantia de solução que preencha o tabuleiro inteiro**.
  2. **Sem linha contínua entre células**: a prévia desenhava apenas bolinhas pequenas (`<s>`) nas células do caminho; conectar visualmente as células vizinhas com `CustomPainter` deixa o traço muito mais legível e agradável no toque.
  3. **Sem modal de conclusão**: na prévia só mudava uma frase embaixo do tabuleiro; no app deve abrir `DialogoResultado` com botão "Próximo nível".
  4. **Sem indicador de progresso da partida**: mostrar `pares ligados (X/Y)` e `preenchimento (Z%)` ajuda quem joga a entender por que o nível ainda não fechou.
  5. **Sem persistência real**: precisa de `recorde.liga_cores` salvando `qt_nivel_concluido`.

## Impacto em persistência

Chave nova em `lib/core/persistencia/chaves.dart` (incluída em `listarTodasPermitidas()`):

- `recorde.liga_cores`: `{ "qt_nivel_concluido": 0 }` (inteiro ≥ 0; mantém sempre o maior nível concluído).

Sem migração de chaves existentes nem alteração de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores dos caminhos/pontos e gradiente do cartão apenas em `lib/core/tema/cores_jogo.dart`.
- **Z2**: imports `package:zona_off/…`.
- **Z3**: chave `recorde.liga_cores` em `chaves.dart`, lida/gravada apenas por `RecordeRepositorio`.
- **Z5**: leitura JSON com `LeitorJson.lerInt`.
- **Z6**: `liga_cores_regras.dart` em Dart puro (sem Flutter/Riverpod) e com testes unitários (incluindo verificação do gerador e garantia de solução).
- **Z7**: 100% offline.
- **Z8**: jogo isolado em `lib/jogos/liga_cores/` + entrada no catálogo.

## Exemplares a imitar

- Regras: `lib/jogos/tubos_de_cor/tubos_de_cor_regras.dart`
- Estado: `lib/jogos/tubos_de_cor/tubos_de_cor_estado.dart`
- Notifier: `lib/jogos/tubos_de_cor/tubos_de_cor_notifier.dart`
- Tela: `lib/jogos/tubos_de_cor/tubos_de_cor_page.dart`
- Widget de tabuleiro: `lib/jogos/blocos/widgets/tabuleiro_blocos_widget.dart`
- Miniatura: `lib/hub/miniaturas/miniatura_blocos_widget.dart`
- Repositório: `lib/core/persistencia/recorde_repositorio.dart`
- Teste de regras: `test/jogos/tubos_de_cor_regras_test.dart`

## EM ABERTO

Nenhuma pergunta bloqueante. Decisão proposta na spec para aprovação: gerador determinístico por **caminho hamiltoniano embaralhado via *backbite*** fatiado em segmentos contíguos (níveis 1–10 em 5×5, 11–30 em 6×6 e 31+ em 7×7), garantindo matematicamente solução completa de 100% do tabuleiro.
