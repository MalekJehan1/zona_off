---
tipo: pesquisa
data: 2026-12-20
---

# Pesquisa — Cobrinha (v3, jogo 1/2)

## Pedido

Iniciar a **v3** na ordem definida na spec da v1 (§10): **Cobrinha** (antes de Quebra-Tijolos). O jogo já consta no catálogo como "Em breve" (`idJogo: 'cobrinha'`).

## O que já existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart`)**: entrada `cobrinha` já cadastrada com `nmJogo: 'Cobrinha'`, `dsResumo: 'Cresça sem bater nas paredes'`, `dsEmoji: '🐍'`, `categoria: CategoriaJogo.acao`, `disponivel: false`.
- **Roteamento (`lib/core/rotas/rotas.dart`)**: rota dinâmica `/jogo/:id` abre o jogo automaticamente ao marcar `disponivel: true`. Sem alteração.
- **Tela de Recordes (`lib/recordes/recordes_page.dart`)** e **Tela Inicial (`lib/hub/hub_page.dart`)**: leem `listarJogosDisponiveis()` e `listaJogo` automaticamente. Sem alteração.
- **Componentes prontos (`lib/core/componentes/`)**:
  - `cabecalho_jogo.dart` (voltar + título + `PilulaInfo` de pontuação)
  - `pilula_info.dart` (pontuação e recorde)
  - `cartao_tabuleiro.dart` (quadro do jogo)
  - `botao_jogo.dart` ("Jogar" / "Pausar" / "Novo jogo")
  - `dialogo_resultado.dart` (fim de jogo)
- **Feedback (`lib/core/feedback/vibracao.dart`)**: `vibrarLeve()` e `vibrarSucesso()`.
- **Sequência de dias (`lib/hub/hub_notifier.dart`)**: `registrarPartidaJogada()`.
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart`, `recorde_repositorio.dart`, `armazenamento_local.dart`, `leitor_json.dart`.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: já oferece `corMenta`, `corMentaEscuro`, `corLima`, `corCoral`, `corTinta`, `corFundo`, `usaNeon`, mas **não possui** as cores do cartão `cobrinha`, nem os tokens específicos do tabuleiro da cobrinha (fundo quadriculado, sombra e cabeça nos dois modos).
- **Dependências (`pubspec.yaml`)**: atualmente só `flutter_riverpod`, `go_router`, `shared_preferences` (`flame` **não** está instalado ainda; `padrao.md` autoriza `flame` a partir da v3 desde que registrado na spec).

## Regra/mecânica na prévia e lacunas

Extraído de `docs/previas/estilo-brinquedo-claro.html` e `docs/previas/estilo-neon-escuro.html` (`snDraw`/`snStart`/`snDir`/`snTick`):

- **Mecânica validada na prévia**:
  - Grade quadrada **14×14**.
  - Cobra inicia com 3 segmentos no centro (`(7,7)`, `(6,7)`, `(5,7)`), movendo para a direita.
  - Passo fixo de **130 ms** (`setInterval(snTick, 130)`).
  - Comer a comida soma **+10 pts**, cresce 1 segmento e sorteia nova comida em célula vazia.
  - Não permite inverter 180° diretamente (`x !== -sd.x || y !== -sd.y`).
  - Fim de jogo ao bater na parede (`< 0` ou `>= 14`) ou no próprio corpo.
  - Controles por swipe (`pointerdown`/`pointerup`) e teclado (setas).
  - **Visual claro**: fundo `#EAFAF3`, xadrez `#DCF5EA`, sombra `#12A477`, cabeça `#22C993`, olhos `#2B2140`.
  - **Visual escuro (Neon)**: fundo `#0B0920`, xadrez `#110E2C`, cabeça `#B6FF3C`, olhos `#0B0920`.
  - **Gradiente do cartão claro**: `#7EE8C4` → `#22C993`. No escuro: padrão radial dos demais cartões (`#8CA855FF` → `#100D26`).
  - **Miniatura na prévia (`ART.snake`)**: cobra curva branca com olho e uma fruta coral.

- **Lacunas encontradas na prévia**:
  1. **Sem botão de pausar / retomar**: sair do app ou atender ligação faz perder a partida.
  2. **Sem modal de fim de jogo**: na prévia só mudava uma frase embaixo do canvas; no app deve abrir `DialogoResultado` com pontuação e recorde.
  3. **Sem controles direcionais opcionais na tela**: apenas swipe pode ser menos preciso em telas pequenas; oferecer botões direcionais discretos (ou swipe + botões) melhora a jogabilidade mobile.
  4. **Fila de direção para evitar auto-colisão em toques rápidos**: na prévia, duas trocas rápidas antes do próximo tick podem inverter a cobra sobre si mesma; guardar `direcaoAtual` + `proximaDirecao` (comparando contra `direcaoAtual` ou usando fila simples de até 2 direções) resolve isso.
  5. **Sem persistência real**: precisa de `recorde.cobrinha` salvando `vl_pontuacao`.
  6. **Aceleração opcional conforme cresce**: manter 130 ms fixo ou acelerar levemente (ex.: 140 ms → piso 85 ms) deixa o jogo mais emocionante.
  7. **Vitória (preencher 14×14 = 196 células)**: evitar loop infinito em `placeFood()` quando não há mais célula vazia.

## Impacto em persistência

Chave nova em `lib/core/persistencia/chaves.dart` (incluída em `listarTodasPermitidas()`):

- `recorde.cobrinha`: `{ "vl_pontuacao": 0 }` (inteiro ≥ 0; mantém sempre a maior pontuação).

Sem migração de chaves existentes nem alteração de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores do tabuleiro, cobra, comida e gradiente do cartão apenas em `lib/core/tema/cores_jogo.dart`.
- **Z2**: imports `package:zona_off/…`.
- **Z3**: chave `recorde.cobrinha` em `chaves.dart`, lida/gravada apenas por `RecordeRepositorio`.
- **Z4**: se adotar `flame`, atualizar `pubspec.yaml` explicitamente após aprovação da spec.
- **Z5**: leitura JSON com `LeitorJson.lerInt`.
- **Z6**: `cobrinha_regras.dart` em Dart puro (sem Flutter/Riverpod/Flame) e com testes unitários.
- **Z7**: 100% offline.
- **Z8**: jogo isolado em `lib/jogos/cobrinha/` + entrada no catálogo.

## Exemplares a imitar

- Regras: `lib/jogos/blocos/blocos_regras.dart`
- Estado: `lib/jogos/blocos/blocos_estado.dart`
- Notifier: `lib/jogos/blocos/blocos_notifier.dart`
- Tela: `lib/jogos/blocos/blocos_page.dart`
- Widget de tabuleiro: `lib/jogos/liga_cores/widgets/tabuleiro_liga_cores_widget.dart`
- Miniatura: `lib/hub/miniaturas/miniatura_liga_cores_widget.dart`
- Repositório: `lib/core/persistencia/recorde_repositorio.dart`
- Teste de regras: `test/jogos/blocos_regras_test.dart`

## EM ABERTO

1. **Motor de renderização / dependência**: usar **`flame`** (conforme planejado para a v3, já preparando a base para Quebra-Tijolos) ou **Flutter puro (`Timer.periodic` + `CustomPainter`)** sem adicionar dependência nova?
2. **Controles**: apenas swipe, ou swipe + pad direcional discreto abaixo do tabuleiro?
