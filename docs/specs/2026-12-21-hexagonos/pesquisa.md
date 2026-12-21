---
tipo: pesquisa
data: 2026-12-21
---

# Pesquisa — Hexágonos (v4, Etapa 4.3)

## Pedido

Implementar o terceiro jogo novo da v4 (`docs/specs/2026-12-21-plano-v4/plano.md`): **Hexágonos** (`idJogo: 'hexagonos'`), já listado no catálogo como "Em breve" (`lib/catalogo/catalogo_jogos.dart:270-282`). Segue o padrão da base v4: **sons** (`SomServico`) e suporte a **retomar partida** (`PartidaRepositorio`).

## O que existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart:270-282`)**: entrada `hexagonos` já cadastrada (`nmJogo: 'Hexágonos'`, `dsResumo: 'Combine peças em grade hexagonal'`, `dsEmoji: '🔷'`, `categoria: CategoriaJogo.logica`, `disponivel: false`).
- **Roteamento (`lib/core/rotas/rotas.dart`)**: rota `/jogo/:id` abre o jogo automaticamente ao marcar `disponivel: true`. Sem alteração.
- **Hub, Recordes e selo `CONTINUAR`**: automáticos ao preencher `formatarRecorde` e `dsChavePartida: Chaves.partidaHexagonos`.
- **Componentes (`lib/core/componentes/`)**: `cabecalho_jogo.dart`, `pilula_info.dart`, `cartao_tabuleiro.dart`, `botao_jogo.dart`, `dialogo_resultado.dart`.
- **Feedback e Áudio**: `lib/core/feedback/vibracao.dart` (`vibrarLeve`, `vibrarSucesso`) e `lib/core/som/som_servico.dart` (`toque`, `acerto`, `erro`, `derrota`).
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart`, `recorde_repositorio.dart`, `partida_repositorio.dart`, `leitor_json.dart`.
- **Base de mecânica e UX (`lib/jogos/blocos/`)**:
  - `blocos_regras.dart`: modelo de bandeja com 3 peças, verificação de encaixe, cálculo de prévia de limpeza, fórmula `qtCelula + qtLinhaLimpa² × 10` e detecção de fim de jogo.
  - `blocos_notifier.dart:11-304`: fluxo de destaque (`280 ms`) + saída (`240 ms`) ao limpar linhas, persistência de partida em andamento e registro de recorde.
  - `widgets/area_jogo_blocos_widget.dart:35-60`: arraste direto da bandeja com offset acima do dedo (`96.0 px`), sensibilidade acelerada (`1.4× X / 1.58× Y`) e prévia instantânea das células e faixas que vão limpar.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: tokens de fundo, superfície, borda, tinta, `usaNeon`, `corTextoSobreDestaque`. Falta apenas `corCartaoHexagonosInicio`, `corCartaoHexagonosFim` e `buscarCorPecaHexagonos(int cdCor)`.

## Regra/mecânica e lacunas

- **Prévias HTML (`docs/previas/estilo-brinquedo-claro.html:348`, `estilo-neon-escuro.html:404`)**: listam apenas `{ cat: 'Em breve', id: null, nm: 'Hexágonos', ic: '🔷', bg: '#9fdcff', rec: SOON }`, sem código nem regra prévia.
- **Opções de mecânica (nome, arte e formatos próprios)**:
  - **Opção A (Recomendada) — Encaixe de polihexes em grade hexagonal raio 4 (61 células)**:
    - Tabuleiro hexagonal regular em coordenadas axiais `(q, r)` com **ponta para cima** (`pointy-top`), raio `R = 4` (`max(|q|, |r|, |q + r|) <= 4` → **61 células**).
    - **3 eixos de linhas** (`q` constante, `r` constante e `s = -q - r` constante) — 9 linhas por eixo (**27 linhas** ao todo, comprimentos 5–6–7–8–9–8–7–6–5).
    - Bandeja com **3 peças** (polihexes de 1 a 4 células, sem rotação), sorteadas de um conjunto próprio (~18 formatos balanceados: monohex, dihex, trihex em linha/curva/triângulo, tetrahex em linha/losango/arco/Y), com limite de no máximo 1 linha de 4 células por bandeja.
    - Encaixe por **arraste direto com peça flutuante e prévia instantânea** (igual ao `Blocos`) e também por **toque na peça + toque na célula**.
    - Limpar qualquer linha completa em um ou mais dos 3 eixos soma combo (`qtLinhaLimpa² × 10` + quantidade de células da peça) com destaque curto (`280 ms`) e saída (`240 ms`).
    - **Fim de jogo**: nenhuma peça restante da bandeja cabe em nenhuma célula livre.
    - Aproveita diretamente a arquitetura, o ritmo e a UX já refinada do `Blocos`, com desafio espacial genuinamente novo (3 eixos diagonais).
  - **Opção B — Fusão numérica/por cor em grade hexagonal (*hex merge*)**:
    - Tocar ou deslizar hexágonos para juntar 3+ iguais em uma célula de valor maior. Muda bastante a proposta do `plano.md` ("encaixe em grade hexagonal, aproveitando regras do Blocos") e aproxima demais de `2048`/`Tubos`.
- **Lacunas a fechar na spec**:
  1. Mapeamento determinístico entre `(q, r)` e índice linear `0..60` para serialização compacta e testes puros.
  2. Conversão pixel → axial (`pointy-top`) com arredondamento cúbico (`cube round`) para arraste e toque precisos em qualquer largura de tela.
  3. Regras de balanceamento da bandeja (evitar excesso de peças de 4 células na mesma rodada).
  4. Persistência `partida.hexagonos` (retomar partida com `CONTINUAR` no Hub) e `recorde.hexagonos`.

## Impacto em persistência

Chaves novas em `lib/core/persistencia/chaves.dart` (incluídas em `listarTodasPermitidas()`):

- `recorde.hexagonos`: `{ "vl_pontuacao": 0 }`.
- `partida.hexagonos`: estado serializado com `"versao": 1`, `"lista_celula"` (61 inteiros, `-1` vazio ou `0..5` cor), `"lista_peca"` (3 itens ou `null`, cada peça com `"cd_cor"` e `"lista_coordenada"` de `nr_q`/`nr_r`), `"vl_pontuacao"` e `"novo_recorde"`.

Sem migração de chaves existentes nem alteração de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores do cartão e das peças apenas em `lib/core/tema/cores_jogo.dart`.
- **Z2**: imports `package:zona_off/…`.
- **Z3**: chaves em `chaves.dart`, lidas/gravadas apenas pelos repositórios.
- **Z5**: JSON lido exclusivamente via `LeitorJson`.
- **Z6**: `hexagonos_regras.dart` em Dart puro (sem Flutter/Riverpod) com testes unitários.
- **Z7**: 100% offline.
- **Z8**: código isolado em `lib/jogos/hexagonos/` + entrada no catálogo.

## Exemplares a imitar

- Regras e pontuação: `lib/jogos/blocos/blocos_regras.dart`
- Estado: `lib/jogos/blocos/blocos_estado.dart`
- Notifier (com `SomServico` + `PartidaRepositorio`): `lib/jogos/blocos/blocos_notifier.dart`
- Arraste, prévia e bandeja: `lib/jogos/blocos/widgets/area_jogo_blocos_widget.dart`, `bandeja_pecas_widget.dart`, `tabuleiro_blocos_widget.dart`
- Tela: `lib/jogos/blocos/blocos_page.dart`
- Miniatura: `lib/hub/miniaturas/miniatura_blocos_widget.dart` (ou `miniatura_estacionamento_widget.dart` para `CustomPaint` simples)
- Repositórios: `lib/core/persistencia/recorde_repositorio.dart` e `lib/core/persistencia/partida_repositorio.dart`
- Teste de regras: `test/jogos/blocos_regras_test.dart`

## EM ABERTO

1. **Mecânica principal:** Opção A (encaixe de polihexes em grade hexagonal raio 4, 3 eixos) ou Opção B (fusão por cor/número)? *(recomendado: **Opção A**)*
2. **Retomar partida (`partida.hexagonos`) + arraste direto e toque?** *(recomendado: **sim**, mesmo padrão do `Blocos`)*
3. **Sons:** `toque` ao selecionar/encaixar sem limpar, `acerto` ao limpar linhas nos 3 eixos, `erro` ao soltar em posição inválida, `derrota` no fim de jogo? *(recomendado: **sim**)*
