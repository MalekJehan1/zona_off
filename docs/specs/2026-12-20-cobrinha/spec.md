---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-20
branch: main
commit_base: a00063b
pesquisa: docs/specs/2026-12-20-cobrinha/pesquisa.md
---

# Cobrinha (v3 — jogo 1/2)

## 1. Objetivo

Entregar o jogo **Cobrinha** como o primeiro da v3, saindo de "Em breve" no catálogo. Quem joga controla a cobra em uma grade 14×14 com gestos de deslizar (e controles direcionais na tela), coletando frutas para crescer e bater o recorde de pontuação nos estilos claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Tabuleiro 14×14; cobra inicia com 3 segmentos no centro (`(7,7)`, `(6,7)`, `(5,7)`) andando para a direita e comida sorteada em célula vazia | teste de regras |
| R-02 | Fila de direção de até 2 comandos pendentes: bloqueia inversão de 180° e evita auto-colisão por dois toques rápidos antes do próximo passo | teste de regras |
| R-03 | Comer comida soma `+10` pts, aumenta o tamanho da cobra em 1 segmento, sorteia nova comida apenas em células livres (sem loop infinito se o tabuleiro encher) e acelera levemente o passo (140 ms → piso 85 ms) | teste de regras |
| R-04 | Detecta colisão com parede ou próprio corpo (fim de jogo) e vitória ao preencher todas as 196 células | teste de regras |
| R-05 | Estados claros: aguardando início, jogando, pausado e fim de jogo (com `DialogoResultado` mostrando pontuação e recorde) | manual |
| R-06 | Controles por swipe no tabuleiro e botões direcionais discretos abaixo do tabuleiro (além de setas do teclado quando disponível) | manual |
| R-07 | Persistência: salva maior `vl_pontuacao` em `recorde.cobrinha`; Hub e Recordes exibem `Recorde: N pts` | teste de repositório + manual |
| R-08 | Visual nos dois modos (claro Brinquedo e escuro Neon) usando apenas tokens de `CoresJogo`, incluindo cobra arredondada com olhinhos seguindo a direção e comida | manual (claro e escuro) |
| R-09 | Miniatura `MiniaturaCobrinhaWidget` (cobra curva com fruta) nos dois temas; cartão sai de "Em breve" na categoria Ação e abre `/jogo/cobrinha` | manual |
| R-10 | Offline, zero acesso à rede, cores só em `lib/core/tema/cores_jogo.dart` e regras em Dart puro com cobertura de testes | checador + `flutter test` |

## 3. Fora de escopo

- Modo "atravessar paredes" (wrap-around).
- Obstáculos fixos, fases ou power-ups.
- Retomar partida em andamento após fechar o app.
- Sons (adiados para a v4).
- Quebra-Tijolos (próxima spec da v3).

## 4. Decisões

- **Motor de renderização: Opção A escolhida (Flutter puro: `Timer.periodic` + `CustomPainter`)** — mantém zero dependência nova, respeita o tamanho do APK e segue o padrão de `Liga Cores` (deixando `flame` para Quebra-Tijolos). Descartado: adicionar `flame` já na Cobrinha.
- **Fila de direção (máximo 2 entradas)** — torna o controle ágil e elimina auto-colisão injusta em curvas em U rápidas. Descartado: sobrescrever uma única variável `proximaDirecao`.
- **Swipe + pad direcional discreto** — permite jogar confortavelmente tanto deslizando quanto clicando. Descartado: somente swipe.
- **Aceleração suave** (`140 - min(qtComida * 2, 55)` ms) — mantém início acessível e progressão divertida. Descartado: 130 ms estático infinito.
- **Cores via `CoresJogo`** (`corCartaoCobrinhaInicio`, `corCartaoCobrinhaFim`, `corFundoCobrinha`, `corGradeCobrinha`, `corSombraCobrinha`, `corCabecaCobrinha`, `corOlhoCobrinha`) — cumpre Z1.

## 5. Persistência

Chave nova em `lib/core/persistencia/chaves.dart` (`Chaves.recordeCobrinha`, incluída em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.cobrinha"
{ "vl_pontuacao": 0 }
```

Leitura via `LeitorJson.lerInt(mapa, 'vl_pontuacao')` em `RecordeRepositorio.lerRecordeCobrinha()`.
Gravação via `RecordeRepositorio.salvarRecordeCobrinha(RecordeCobrinha recorde)`, mantendo sempre a maior `vlPontuacao`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/tema/cores_jogo.dart` | alterar | adicionar cores do cartão e do tabuleiro de Cobrinha (+ `copyWith`/`lerp`) | campos em `cores_jogo.dart` |
| `lib/core/persistencia/chaves.dart` | alterar | adicionar `recordeCobrinha` e incluir em `listarTodasPermitidas()` | `recordeBlocos` |
| `lib/core/persistencia/recorde_repositorio.dart` | alterar | adicionar `RecordeCobrinha`, `lerRecordeCobrinha`, `salvarRecordeCobrinha` | `RecordeBlocos` |
| `lib/jogos/cobrinha/cobrinha_regras.dart` | criar | regras puras (14×14, fila de direção, passo, comida livre, aceleração, colisão/vitória) | `blocos_regras.dart` |
| `lib/jogos/cobrinha/cobrinha_estado.dart` | criar | estado imutável (`listaCorpo`, `direcaoAtual`, `listaFilaDirecao`, `posicaoComida`, `vlPontuacao`, `vlRecorde`, `emExecucao`, `pausada`, `fimDeJogo`, `venceu`, `novoRecorde`) | `blocos_estado.dart` |
| `lib/jogos/cobrinha/cobrinha_notifier.dart` | criar | Notifier `.autoDispose` orquestrando comandos, passo, pausa, reinício, recorde, vibração e sequência | `blocos_notifier.dart` |
| `lib/jogos/cobrinha/widgets/tabuleiro_cobrinha_widget.dart` | criar | grade 14×14 com `CustomPainter` (xadrez, comida, segmentos com sombra/brilho e olhinhos) e swipe | `tabuleiro_liga_cores_widget.dart` |
| `lib/jogos/cobrinha/widgets/controle_direcional_widget.dart` | criar | pad direcional discreto (cima, baixo, esquerda, direita) usando tokens de tema | `bandeja_pecas_widget.dart` |
| `lib/jogos/cobrinha/cobrinha_page.dart` | criar | tela (`ConsumerStatefulWidget` só para `Timer`/teclado) usando `CabecalhoJogo`, `PilulaInfo`, `CartaoTabuleiro`, `BotaoJogo` e `DialogoResultado` | `blocos_page.dart` |
| `lib/hub/miniaturas/miniatura_cobrinha_widget.dart` | criar | miniatura com `CustomPainter` da cobra curva e fruta nos dois temas | `miniatura_liga_cores_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | alterar | ativar `cobrinha` (`disponivel: true`), ligar página, miniatura, cores do cartão e `_formatarRecordeCobrinha` | entrada `blocos` |
| `test/jogos/cobrinha_regras_test.dart` | criar | testes de R-01, R-02, R-03, R-04 | `blocos_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | alterar | teste de `lerRecordeCobrinha` / `salvarRecordeCobrinha` (R-07) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z6, Z7, Z8.

## 7. Fases

### Fase 1 — Regras, persistência e tema
- Entrega: regras puras 14×14 com fila de direção, comida segura, aceleração, colisão/vitória, chave/repositório de recorde e tokens em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `cobrinha_regras.dart`, `cobrinha_regras_test.dart`, `recorde_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado real novo (somente R2 do conflito conhecido tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (5 achados corrigidos: R14 `_verificarDirecoesOpostas`, R6 nomes de `ResultadoPassoCobrinha` no teste e R3 linha vazia)
  - [x] `flutter test` (49/49 — R-01, R-02, R-03, R-04, R-07)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — Estado, Notifier, tela, controles, miniatura e catálogo
- Entrega: Cobrinha jogável de ponta a ponta com swipe, pad direcional, pausa, `DialogoResultado`, miniatura, recorde no Hub/Recordes, claro e escuro.
- Arquivos: `cobrinha_estado.dart`, `cobrinha_notifier.dart`, `widgets/tabuleiro_cobrinha_widget.dart`, `widgets/controle_direcional_widget.dart`, `cobrinha_page.dart`, `miniatura_cobrinha_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado real novo (1 R13 corrigido; restam somente R2 do conflito conhecido tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (1 achado corrigido: R13 `onKeyEvent` como primeiro argumento de `Focus` em `cobrinha_page.dart`)
  - [x] `flutter test` (49/49 passando)
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Ação) e conferir miniatura nos modos claro e escuro — R-09
  - [ ] jogar usando swipe e pad direcional, pausar e retomar — R-05, R-06
  - [ ] comer frutas vendo crescimento, aceleração e pontuação — R-03
  - [ ] bater na parede/corpo para ver `DialogoResultado` e conferir recorde no Hub e em Recordes — R-04, R-07
  - [ ] conferir visual nos modos claro/escuro e modo avião — R-08, R-10

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **Timer continuar rodando ao sair da tela ou minimizar o app** → cancelar `Timer` em `dispose()` e pausar automaticamente em `AppLifecycleState.paused`/`inactive`.
- **Toque rápido inverter a direção** → fila de direção de até 2 comandos sempre validada contra a última direção enfileirada.
- **Mudanças locais não commitadas de `liga_cores`** → ao rodar o checador, considerar apenas os arquivos de Cobrinha (ou commitar `liga_cores` antes).
