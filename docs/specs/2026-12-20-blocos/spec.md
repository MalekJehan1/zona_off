---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-20
branch: main
commit_base: dfae285
pesquisa: docs/specs/2026-12-20-blocos/pesquisa.md
---

# Blocos (v2 — jogo 2/3)

## 1. Objetivo

Entregar o jogo **Blocos** como o segundo da v2, saindo de "Em breve" no catálogo. Quem joga encaixa conjuntos de 3 peças em um tabuleiro 8×8 para limpar linhas e colunas completas, fazendo combos e batendo o próprio recorde de pontuação, nos estilos claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Tabuleiro 8×8 (64 células) e os 14 formatos de peça da prévia; bandeja entrega sempre 3 peças e só repõe quando as 3 forem colocadas | teste de regras |
| R-02 | Bandeja gera no máximo uma peça 3×3 por rodada (reduz travamentos injustos) | teste de regras |
| R-03 | Validação de encaixe: peça só cabe quando todas as células ficam dentro do 8×8 e desocupadas | teste de regras |
| R-04 | Pontuação: `+qtCelula` ao colocar a peça; ao limpar linhas e/ou colunas completas simultaneamente, `+ qtLinha * qtLinha * 10`; mensagem de combo (`Combo xN!`) quando limpa 2+ | teste de regras + manual |
| R-05 | Arraste direto da bandeja (ou seleção + toque/arraste no tabuleiro 8×8) com peça flutuante deslocada acima do dedo (`96.0` px), sensibilidade acelerada (`1.40×` X / `1.58×` Y), cálculo de encaixe pelo centro (`calcularOrigemPorCentro`), prévia ao vivo da área de encaixe e das linhas/colunas que vão limpar, e animação de destaque (`280 ms`) + saída (`240 ms`) ao limpar | manual |
| R-06 | Fim de jogo detectado quando nenhuma peça restante na bandeja cabe em qualquer posição do 8×8; vibra, salva recorde, registra sequência diária e abre `DialogoResultado` | teste de regras + manual |
| R-07 | Persistência: salva maior `vl_pontuacao` em `recorde.blocos`; cartão do Hub e tela Recordes exibem `Recorde: N pts` | teste de repositório + manual |
| R-08 | Visual nos dois modos (claro Brinquedo e escuro Neon) usando apenas tokens de `CoresJogo`: 6 cores de bloco, destaque da peça selecionada na bandeja e células vazias do tema | manual (claro e escuro) |
| R-09 | Miniatura `MiniaturaBlocosWidget` (grade 4×4 colorida) nos dois temas; cartão sai de "Em breve" na categoria Lógica e abre `/jogo/blocos` | manual |
| R-10 | Offline, zero acesso à rede, cores só em `lib/core/tema/cores_jogo.dart` e regras em Dart puro com cobertura de testes | checador + `flutter test` |

## 3. Fora de escopo

- Rotação manual de peças (fiel à mecânica clássica de block puzzle e à prévia).
- Power-ups, desfazer ou retomar partida em andamento após fechar o app.
- Animação complexa de partículas ao limpar linha (usa destaque simples e transição suave).
- Sons (adiados para a v4).
- Liga Cores (próxima spec da v2).

## 4. Decisões

- **Nome "Blocos"** em vez de "Blocos de Madeira" — combina com o catálogo atual e com o modo escuro Neon. Descartado: "Blocos de Madeira".
- **Toque para selecionar + toque/arraste sobre o tabuleiro com pré-visualização** — resolve a falta de hover no celular usando apenas gestos nativos do Flutter, sem dependências extras. Descartado: depender só de toque cego sem pré-visualização.
- **No máximo uma peça 3×3 por bandeja** — evita mãos iniciais/rodadas que encerram o jogo por puro azar mantendo os 14 formatos da prévia. Descartado: sorteio 100% livre de 3×3.
- **Cores via `CoresJogo`** (`corCartaoBlocosInicio`, `corCartaoBlocosFim`, `buscarCorPecaBlocos(int cdCor)`) — cumpre Z1.
- **Recorde salvo ao fim de jogo (e quando superado)** com chave única `recorde.blocos` — segue o padrão de `2048`.

## 5. Persistência

Chave nova em `lib/core/persistencia/chaves.dart` (`Chaves.recordeBlocos`, incluída em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.blocos"
{ "vl_pontuacao": 0 }
```

Leitura via `LeitorJson.lerInt(mapa, 'vl_pontuacao')` em `RecordeRepositorio.lerRecordeBlocos()`.
Gravação via `RecordeRepositorio.salvarRecordeBlocos(RecordeBlocos recorde)`, mantendo sempre a maior `vlPontuacao`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/tema/cores_jogo.dart` | alterar | adicionar `corCartaoBlocosInicio`, `corCartaoBlocosFim` e método `buscarCorPecaBlocos(int cdCor)` (+ `copyWith`/`lerp`) | campos e `buscarCorLiquidoTubos` em `cores_jogo.dart` |
| `lib/core/persistencia/chaves.dart` | alterar | adicionar `recordeBlocos` e incluir em `listarTodasPermitidas()` | `recordeTubosDeCor` |
| `lib/core/persistencia/recorde_repositorio.dart` | alterar | adicionar `RecordeBlocos`, `lerRecordeBlocos`, `salvarRecordeBlocos` | `RecordeTubosDeCor` |
| `lib/jogos/blocos/blocos_regras.dart` | criar | regras puras (8×8, 14 formatos, sorteio de bandeja, encaixe, limpeza simultânea de linhas/colunas, combo, fim de jogo) | `desliza_numeros_regras.dart` |
| `lib/jogos/blocos/blocos_estado.dart` | criar | estado imutável (`listaCelula`, `listaPeca`, `indiceSelecionado`, `vlPontuacao`, `vlRecorde`, `dsMensagem`, `fimDeJogo`, `novoRecorde`) | `tubos_de_cor_estado.dart` |
| `lib/jogos/blocos/blocos_notifier.dart` | criar | Notifier `.autoDispose` orquestrando seleção, encaixe, reposição, recorde, vibração e sequência | `tubos_de_cor_notifier.dart` |
| `lib/jogos/blocos/widgets/tabuleiro_blocos_widget.dart` | criar | grade 8×8 com pré-visualização da área de encaixe, das linhas/colunas a limpar e animação de destaque (`280 ms`) + saída (`240 ms`) | `tabuleiro_desliza_widget.dart` |
| `lib/jogos/blocos/widgets/area_jogo_blocos_widget.dart` | criar | coordena o arraste direto da bandeja até o tabuleiro com peça flutuante (`96.0` px acima), sensibilidade acelerada (`1.40×` X / `1.58×` Y) e prévia ao vivo | — |
| `lib/jogos/blocos/widgets/bandeja_pecas_widget.dart` | criar | bandeja com as 3 peças e destaque da selecionada | `tubo_widget.dart` |
| `lib/jogos/blocos/blocos_page.dart` | criar | tela usando `CabecalhoJogo`, `PilulaInfo`, `CartaoTabuleiro`, `BotaoJogo` e `DialogoResultado` | `tubos_de_cor_page.dart` |
| `lib/hub/miniaturas/miniatura_blocos_widget.dart` | criar | miniatura 4×4 colorida nos dois temas | `miniatura_desliza_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | alterar | ativar `blocos` (`disponivel: true`), ligar página, miniatura, cores do cartão e `_formatarRecordeBlocos` | entrada `tubos_de_cor` |
| `test/jogos/blocos_regras_test.dart` | criar | testes de R-01, R-02, R-03, R-04, R-06 | `tubos_de_cor_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | alterar | teste de `lerRecordeBlocos` / `salvarRecordeBlocos` (R-07) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z6, Z7, Z8.

## 7. Fases

### Fase 1 — Regras, persistência e tema
- Entrega: regras puras 8×8 com os 14 formatos, sorteio de bandeja equilibrado, limpeza/combo, fim de jogo, chave/repositório de recorde e tokens em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `blocos_regras.dart`, `blocos_regras_test.dart`, `recorde_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado real novo (somente R2 do conflito conhecido tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (4 achados R8 corrigidos: `listaBandeja` → `listaPeca`, `conjuntoIndice` → `listaIndice`, `conjuntoLimpar` → `listaIndiceLimpar`)
  - [x] `flutter test` (R-01, R-02, R-03, R-04, R-06, R-07)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — Estado, Notifier, tela, miniatura e catálogo
- Entrega: Blocos jogável de ponta a ponta com pré-visualização por arraste/toque, miniatura, recorde no Hub/Recordes, claro e escuro.
- Arquivos: `blocos_estado.dart`, `blocos_notifier.dart`, `widgets/tabuleiro_blocos_widget.dart`, `widgets/bandeja_pecas_widget.dart`, `blocos_page.dart`, `miniatura_blocos_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado real novo (5 achados R13 corrigidos; restam somente R2 do conflito conhecido tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (4 achados corrigidos: R13 em `tabuleiro_blocos_widget.dart`, R6 `Slot` → `Espaco` em `bandeja_pecas_widget.dart`, e ordem de `_montarMensagem` em `blocos_notifier.dart`)
  - [x] `flutter test` (39/39 passando)
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Lógica) e conferir miniatura nos modos claro e escuro — R-09
  - [ ] arrastar direto da bandeja (ou selecionar e tocar/arrastar) vendo a peça flutuante acima do dedo (`96 px`, sensibilidade `1.40× X / 1.58× Y`), a prévia ao vivo da área de encaixe e das linhas/colunas que vão limpar, e encaixar — R-05
  - [ ] limpar uma linha e/ou combo de 2+ linhas, conferindo destaque (`280 ms`), animação de saída (`240 ms`) e pontuação — R-04, R-05
  - [ ] travar o tabuleiro para ver fim de jogo e conferir recorde salvo no Hub e em Recordes — R-06, R-07
  - [ ] conferir visual nos modos claro/escuro e modo avião — R-08, R-10

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **Cálculo de célula durante arraste em telas de tamanhos diferentes** → converter coordenadas locais via `LayoutBuilder` e `clamp` para `0..7` com margem de segurança.
- **Brilho neon em 64 células** → aplicar brilho apenas em células preenchidas e estáticas (mesma lição da v1 no `padrao.md`).
- **Mudanças de Tubos de Cor ainda não commitadas** → ao rodar o checador, considerar apenas os arquivos de Blocos (ou commitar Tubos de Cor antes).
