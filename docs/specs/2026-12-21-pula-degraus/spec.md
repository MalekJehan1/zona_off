---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-21
branch: main
commit_base: 093f818
pesquisa: docs/specs/2026-12-21-pula-degraus/pesquisa.md
---

# Pula-Degraus (v4, Etapa 4.5)

## 1. Objetivo

Entregar o jogo **Pula-Degraus** como o quinto e último jogo novo da v4, saindo de "Em breve" no catálogo (categoria Ação). Quem joga controla uma raposinha estilizada em uma subida vertical infinita em `flame`, pulando entre degraus fixos, móveis, frágeis e com mola, atravessando as bordas laterais (*wrap-around*) para bater o recorde de altura nos temas claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Física vertical normalizada em Dart puro (`pula_degraus_regras.dart`): área `1.0 × 1.32`, gravidade `2.65`, impulso normal `-1.28` (altura máxima `~0.309`), impulso de mola `-2.18` e `dt` limitado a `0.033 s` | teste de regras |
| R-02 | 4 tipos de degrau (`TipoDegrauPula`: `fixo`, `movel`, `fragil`, `mola`) com progressão por altura: começa com fixos, introduz móveis, frágeis (quebram após 1 pulo válido) e molas (super pulo) | teste de regras + manual |
| R-03 | Garantia de alcance na geração infinita: espaçamento vertical entre degraus consecutivos sempre dentro do intervalo seguro (`<= 0.195`), nunca gerando salto impossível | teste de regras |
| R-04 | Detecção de pouso apenas na **descida** (`vlVelocidadeY > 0.0`), com cruzamento vertical da superfície do degrau no quadro (*swept collision*) para evitar atravessar plataformas | teste de regras |
| R-05 | Passagem pelas bordas laterais (*wrap-around*): ao sair por `x < 0.0` reaparece em `x + 1.0`; ao sair por `x > 1.0` reaparece em `x - 1.0` | teste de regras + manual |
| R-06 | Rolagem vertical da câmera ao subir acima de `0.42 * vlAlturaArea`, somando pontos continuamente conforme a maior altura atingida (`(vlAlturaMaxima * 100).round()`) | teste de regras + manual |
| R-07 | Controle lateral por arraste horizontal no tabuleiro (`DragCallbacks`) e setas esquerda/direita do teclado (`Focus`); espaço pausa/retoma | manual |
| R-08 | Fim de jogo quando o personagem cai abaixo da base da área; `DialogoResultado` exibe `Pontuação` e `Recorde` (com destaque de novo recorde) e botão **Jogar novamente** | teste de regras + manual |
| R-09 | Persistência de recorde em `recorde.pula_degraus` (`vl_pontuacao`, mantém sempre o maior); Hub e Recordes exibem `Recorde: N pts` | teste de repositório + manual |
| R-10 | Pausa manual (botão **Pausar** / espaço) e automática ao ir para segundo plano (`AppLifecycleState.paused`/`inactive`) | manual |
| R-11 | Sons via `SomServico`: `toque` (pulo normal), `acerto` (mola), `erro` (degrau frágil quebrando) e `derrota` (queda) | manual (ligado e desligado) |
| R-12 | Miniatura `MiniaturaPulaDegrausWidget` autocontida nos dois temas (Z8); cartão sai de "Em breve" na categoria Ação com fundo menta (`#7ee8c4` no claro, neon no escuro) e abre `/jogo/pula_degraus` | manual |
| R-13 | Regras puras em Dart (`pula_degraus_regras.dart`, sem Flutter/Riverpod/Flame), cores só em `lib/core/tema/cores_jogo.dart`, zero rede, `checar_padrao.py` e `flutter analyze` limpos | checador + `flutter test` |

## 3. Fora de escopo

- Retomar partida (`partida.pula_degraus`) — decisão confirmada pelo dono (arcade rápido).
- Inimigos, projéteis ou power-ups de voo contínuo (*jetpack*).
- Controle por acelerômetro/giroscópio (evita dependência externa extra — Z4).
- Ícone/splash do app (Etapa 5).

## 4. Decisões

- **Motor `flame` (`PulaDegrausJogo extends FlameGame with DragCallbacks`)** — segue o plano da v4 e o exemplar `Quebra-Tijolos`.
- **Arraste + setas do teclado** — confirmado pelo dono em diálogo.
- **Degraus `fixo`, `movel`, `fragil` (1 pulo antes de quebrar) e `mola` (super pulo)** — confirmado pelo dono em diálogo; `fragil` dá o primeiro pulo normal antes de sumir para evitar frustração injusta.
- **Bordas *wrap-around*** — confirmado pelo dono em diálogo.
- **Apenas `recorde.pula_degraus` + sons (`toque`, `acerto`, `erro`, `derrota`)** — confirmado pelo dono em diálogo.
- **Base inicial larga** — primeiro degrau ocupa toda a largura embaixo para o jogador começar pulando com segurança antes de assumir o controle lateral.

## 5. Persistência

Uma chave nova em `lib/core/persistencia/chaves.dart` (incluída em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.pula_degraus"
{ "vl_pontuacao": 0 }
```

- `RecordeRepositorio`: `RecordePulaDegraus`, `lerRecordePulaDegraus()`, `salvarRecordePulaDegraus(...)` via `LeitorJson.lerInt` (mantém sempre o maior).

Sem migração de chaves existentes nem alteração de `versao_dados`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/tema/cores_jogo.dart` | editar | adicionar `corCartaoPulaDegrausInicio` e `corCartaoPulaDegrausFim` (+ `copyWith`/`lerp`) | `corCartaoLabirintoVeloz*` |
| `lib/core/persistencia/chaves.dart` | editar | adicionar `recordePulaDegraus` em `Chaves` e `listarTodasPermitidas()` | `recordeLabirintoVeloz` |
| `lib/core/persistencia/recorde_repositorio.dart` | editar | adicionar `RecordePulaDegraus`, `lerRecordePulaDegraus`, `salvarRecordePulaDegraus` | `RecordeCobrinha` |
| `lib/jogos/pula_degraus/pula_degraus_regras.dart` | criar | física pura (`TipoDegrauPula`, `DegrauPula`, `ResultadoQuadroPula`, geração inicial/incremental, *wrap-around*, *swept collision*, rolagem e fim de jogo) | `quebra_tijolos_regras.dart` |
| `lib/jogos/pula_degraus/pula_degraus_estado.dart` | criar | estado imutável (`vlPontuacao`, `vlRecorde`, `pausado`, `fimDeJogo`, `novoRecorde`, `dsMensagem`) | `quebra_tijolos_estado.dart` |
| `lib/jogos/pula_degraus/pula_degraus_notifier.dart` | criar | Notifier `.autoDispose` com pontuação, recorde, eventos sonoros (`toque`, `acerto`, `erro`, `derrota`), pausa, reinício e sequência diária | `quebra_tijolos_notifier.dart` |
| `lib/jogos/pula_degraus/pula_degraus_jogo.dart` | criar | `FlameGame with DragCallbacks` renderizando fundo, 4 tipos de degrau, raposinha estilizada nos dois temas, partículas simples de quebra e arraste suave | `quebra_tijolos_jogo.dart` |
| `lib/jogos/pula_degraus/pula_degraus_page.dart` | criar | `ConsumerStatefulWidget` com `GameWidget<PulaDegrausJogo>`, `WidgetsBindingObserver`, `Focus` (setas/espaço), `CabecalhoJogo`, `PilulaInfo`, `BotaoJogo` e `DialogoResultado` | `quebra_tijolos_page.dart` |
| `lib/hub/miniaturas/miniatura_pula_degraus_widget.dart` | criar | miniatura 68×68 autocontida com degraus, mola e raposinha nos dois temas | `miniatura_labirinto_veloz_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | editar | ativar `pula_degraus` (`disponivel: true`), ligar página, miniatura, cores do cartão e `_formatarRecordePulaDegraus` | entrada `labirinto_veloz` / `quebra_tijolos` |
| `test/jogos/pula_degraus_regras_test.dart` | criar | testes de R-01, R-02, R-03, R-04 (*swept collision*), R-05 (*wrap-around*), R-06 (rolagem/pontuação) e R-08 (queda) | `quebra_tijolos_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | editar | teste de `lerRecordePulaDegraus` / `salvarRecordePulaDegraus` (R-09) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z6, Z7, Z8.

## 7. Fases

### Fase 1 — Física, geração de degraus, persistência e tema
- Entrega: regras puras testadas (gravidade, pulo, mola, degrau frágil/móvel, alcance garantido, *wrap-around*, rolagem e fim de jogo), chave `recorde.pula_degraus` e cores do cartão em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `pula_degraus_regras.dart`, `pula_degraus_regras_test.dart`, `recorde_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test` (R-01, R-02, R-03, R-04, R-05, R-06, R-08, R-09)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — `PulaDegrausJogo` (`flame`), Notifier, tela, miniatura e catálogo
- Entrega: Pula-Degraus jogável de ponta a ponta com raposinha estilizada nos dois temas, 4 tipos de degrau, arraste/teclado, pausa automática, sons, miniatura e recorde.
- Arquivos: `pula_degraus_estado.dart`, `pula_degraus_notifier.dart`, `pula_degraus_jogo.dart`, `pula_degraus_page.dart`, `miniatura_pula_degraus_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test`
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Ação) e conferir miniatura nos modos claro e escuro — R-12
  - [ ] arrastar o dedo e testar bordas *wrap-around* — R-05, R-07
  - [ ] testar os 4 tipos de degrau (fixo, móvel, frágil com `erro` e mola com `acerto`) e som `toque` no pulo — R-02, R-04, R-11
  - [ ] pausar pelo botão e minimizar o app conferindo congelamento — R-10
  - [ ] cair conferindo `derrota`, `DialogoResultado`, recorde em Hub/Recordes e modo avião — R-08, R-09, R-13

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **Atravessar degrau fino em queda rápida** → *swept collision* comparando `vlBaseAnterior <= degrau.vlY` e `vlBaseNova >= degrau.vlY` + `vlDeltaTempoMaximo = 0.033 s`.
- **Geração sem caminho alcançável** → limitar espaçamento vertical a `0.195` (abaixo da altura máxima `0.309`) e manter *wrap-around* horizontal.
- **Padrão (R2/R3/R5/R6/R8/R14)** → já aplicar `withValues(alpha: ...,)`, verbos em `-ar`, zero abreviações, `_` em métodos internos e linhas vazias desde o primeiro rascunho.
