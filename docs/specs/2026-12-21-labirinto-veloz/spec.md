---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-21
branch: main
commit_base: 4293ee7
pesquisa: docs/specs/2026-12-21-labirinto-veloz/pesquisa.md
---

# Labirinto Veloz (v4, Etapa 4.4)

## 1. Objetivo

Entregar o jogo **Labirinto Veloz** como o quarto jogo novo da v4, saindo de "Em breve" no catálogo (categoria Ação). Quem joga atravessa labirintos gerados deterministicamente deslizando rápido pelos corredores até a saída antes do tempo acabar, com rastro visual discreto, pausa automática em segundo plano, sons e recorde de nível nos temas claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Labirinto perfeito gerado deterministicamente por `nrNivel >= 1` via **DFS iterativo** (paredes por máscara de bits: cima=1, direita=2, baixo=4, esquerda=8), com início em `(0, 0)` e saída em `(qtLado - 1, qtLado - 1)` | teste de regras (níveis 1 a 60) |
| R-02 | Progressão de tamanho e tempo limite: níveis 1–5 (**7×7**, `25 s`), 6–15 (**9×9**, `35 s`), 16–30 (**11×11**, `45 s`), 31+ (**13×13**, `55 s`) | teste de regras |
| R-03 | Garantia matemática de solução verificada por BFS (`qtDistanciaMinima >= qtLado`) em todos os níveis gerados | teste de regras (níveis 1 a 60) |
| R-04 | Movimento rápido por corredor (*auto-corridor*): ao deslizar ou usar o D-pad numa direção aberta, o jogador avança automaticamente até a próxima esquina, bifurcação, beco sem saída ou até a saída; todas as células atravessadas entram no rastro visitado | teste de regras + manual |
| R-05 | Direção bloqueada por parede não move, mantém a posição e dispara som `erro` | teste de regras + manual |
| R-06 | Cronômetro começa **imediatamente ao carregar o nível**, decrementa continuamente no loop do `flame`, congela ao pausar ou ir para segundo plano (`AppLifecycleState.paused`/`inactive`) | manual |
| R-07 | Ao alcançar a saída dentro do tempo: vence o nível, apaga `partida.labirinto_veloz`, salva `recorde.labirinto_veloz` (maior `qt_nivel_concluido`), registra sequência diária, dispara `vitoria` e abre `DialogoResultado` com `Tempo` e `Passos` e botão **Próximo nível** | teste de regras + repositório + manual |
| R-08 | Ao zerar o cronômetro sem sair: derrota, apaga `partida.labirinto_veloz`, dispara `derrota` e abre `DialogoResultado` com `Tentar novamente` | manual |
| R-08B | Retomar partida via `partida.labirinto_veloz` salva após cada movimento válido e ao pausar/ir para segundo plano (apagada ao vencer, perder ou reiniciar); Hub exibe selo `CONTINUAR`; validação de integridade em `LabirintoVelozRegras.verificarPartidaValida(...)` | teste de regras + repositório + manual |
| R-09 | `ControleDirecional` extraído para `lib/core/componentes/controle_direcional.dart` e reutilizado por `Cobrinha` e `Labirinto Veloz` (Z9) | inspeção + `flutter analyze` |
| R-10 | Suporte a deslize no tabuleiro, D-pad na tela e setas do teclado (`Focus`) | manual |
| R-11 | Sons via `SomServico`: `toque` (avançar corredor), `erro` (parede), `vitoria` (saída), `derrota` (tempo esgotado) | manual (ligado e desligado) |
| R-12 | Miniatura `MiniaturaLabirintoVelozWidget` autocontida nos dois temas; cartão sai de "Em breve" na categoria Ação com cor rosa (`#ffc2dd` no claro, neon no escuro) e abre `/jogo/labirinto_veloz` | manual |
| R-13 | Regras puras em Dart (`labirinto_veloz_regras.dart`, sem Flutter/Riverpod), cores só em `lib/core/tema/cores_jogo.dart`, zero rede, `checar_padrao.py` e `flutter analyze` limpos | checador + `flutter test` |

## 3. Fora de escopo

- Névoa de guerra (*fog of war*), inimigos ou power-ups.
- Jogo 4.5 (`Pula-Degraus`).

## 4. Decisões

- **Opção B — `flame` (`LabirintoVelozJogo extends FlameGame with DragCallbacks`)** (escolhida pelo dono em 2026-12-21). Descartado: Opção A (Flutter puro).
- **Paredes por máscara de bits por célula** — permite labirintos 13×13 amplos e nítidos no celular sem desperdiçar espaço com blocos de parede.
- **Deslize rápido em corredor (*auto-corridor*)** — transforma o labirinto em jogo ágil de leitura de caminho em vez de repetição tediosa de toques.
- **Cronômetro inicia imediatamente ao carregar o nível** (escolha do dono em 2026-12-21) e congela em pausa / segundo plano.
- **Retomar partida (`partida.labirinto_veloz`)** (escolha do dono em 2026-12-21) — salva posição, passos, tempo restante e rastro após cada movimento válido e ao pausar/ir para segundo plano; Hub exibe selo `CONTINUAR`.
- **`ControleDirecional` em `lib/core/componentes/`** — evita duplicação entre `Cobrinha` e `Labirinto Veloz` (Z9).

## 5. Persistência

Duas chaves novas em `lib/core/persistencia/chaves.dart` (incluídas em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.labirinto_veloz"
{ "qt_nivel_concluido": 0 }

// "partida.labirinto_veloz"
{
  "versao": 1,
  "nr_nivel": 2,
  "nr_linha": 3,
  "nr_coluna": 1,
  "qt_passo": 5,
  "qt_segundo_restante": 28,
  "lista_indice_visitado": [0, 1, 2, 11, 20, 29]
}
```

- `RecordeRepositorio`: `RecordeLabirintoVeloz`, `lerRecordeLabirintoVeloz()`, `salvarRecordeLabirintoVeloz(...)` via `LeitorJson.lerInt` (mantém sempre o maior).
- `PartidaRepositorio`: `PartidaLabirintoVeloz`, `lerPartidaLabirintoVeloz()`, `salvarPartidaLabirintoVeloz(...)`, `apagarPartidaLabirintoVeloz()`, validando `versao == 1`, `nr_nivel > 0`, `nr_linha >= 0`, `nr_coluna >= 0`, `qt_passo >= 0` e `qt_segundo_restante > 0`.
- `LabirintoVelozNotifier` valida via `LabirintoVelozRegras.verificarPartidaValida(...)` se a posição está nos limites, não é a saída e `qtSegundoRestante` está entre `1` e `qtSegundoLimite`.

Sem migração de chaves existentes nem alteração de `versao_dados`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/tema/cores_jogo.dart` | editar | adicionar `corCartaoLabirintoVelozInicio` e `corCartaoLabirintoVelozFim` (+ `copyWith`/`lerp`) | `corCartaoHexagonos*` |
| `lib/core/persistencia/chaves.dart` | editar | adicionar `recordeLabirintoVeloz` e `partidaLabirintoVeloz` em `Chaves` e `listarTodasPermitidas()` | `recordeParafusos` / `partidaParafusos` |
| `lib/core/persistencia/recorde_repositorio.dart` | editar | adicionar `RecordeLabirintoVeloz`, `lerRecordeLabirintoVeloz`, `salvarRecordeLabirintoVeloz` | `RecordeParafusos` |
| `lib/core/persistencia/partida_repositorio.dart` | editar | adicionar `PartidaLabirintoVeloz`, `lerPartidaLabirintoVeloz`, `salvarPartidaLabirintoVeloz`, `apagarPartidaLabirintoVeloz` | `PartidaParafusos` |
| `lib/core/componentes/controle_direcional.dart` | criar | D-pad compartilhado com `DirecaoControle` (`cima`, `baixo`, `esquerda`, `direita`) | `controle_direcional_widget.dart` |
| `lib/jogos/cobrinha/widgets/controle_direcional_widget.dart` | editar | reutilizar `ControleDirecional` mapeando `DirecaoControle` ↔ `DirecaoCobrinha` | `controle_direcional.dart` |
| `lib/jogos/labirinto_veloz/labirinto_veloz_regras.dart` | criar | regras puras (`NivelLabirinto`, `PosicaoLabirinto`, `ResultadoMovimentoLabirinto`, DFS iterativo, máscara de bits, BFS de distância, movimento *auto-corridor* e parâmetros de nível) | `estacionamento_regras.dart` / `cobrinha_regras.dart` |
| `lib/jogos/labirinto_veloz/labirinto_veloz_estado.dart` | criar | estado imutável (`nrNivel`, `qtLado`, `listaParede`, `posicaoAtual`, `posicaoSaida`, `listaIndiceVisitado`, `qtSegundoLimite`, `qtSegundoRestante`, `qtPasso`, `emExecucao`, `pausada`, `venceu`, `tempoEsgotado`) | `cobrinha_estado.dart` |
| `lib/jogos/labirinto_veloz/labirinto_veloz_notifier.dart` | criar | Notifier `.autoDispose` com movimento, início do cronômetro, `decrementarSegundo`, pausa, reinício, avanço, `SomServico`, `Vibracao`, `RecordeRepositorio` e sequência diária | `cobrinha_notifier.dart` |
| `lib/jogos/labirinto_veloz/labirinto_veloz_jogo.dart` | criar | `FlameGame with DragCallbacks` renderizando paredes, rastro discreto, portal de saída animado, deslize suave do jogador nos corredores, swipe e cronômetro contínuo | `quebra_tijolos_jogo.dart` |
| `lib/jogos/labirinto_veloz/labirinto_veloz_page.dart` | criar | `ConsumerStatefulWidget` com `GameWidget<LabirintoVelozJogo>`, `WidgetsBindingObserver`, `Focus` (setas/espaço), `ControleDirecional`, `CabecalhoJogo`, `PilulaInfo`, `BotaoJogo` e `DialogoResultado` | `quebra_tijolos_page.dart` |
| `lib/hub/miniaturas/miniatura_labirinto_veloz_widget.dart` | criar | miniatura 68×68 autocontida com labirinto estilizado, jogador e saída nos dois temas | `miniatura_hexagonos_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | editar | ativar `labirinto_veloz` (`disponivel: true`), ligar página, miniatura, cores do cartão e `_formatarRecordeLabirintoVeloz` | entrada `parafusos` / `cobrinha` |
| `test/jogos/labirinto_veloz_regras_test.dart` | criar | testes de R-01, R-02, R-03 (níveis 1 a 60), R-04 (*auto-corridor* + rastro) e R-05 (parede) | `estacionamento_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | editar | teste de `lerRecordeLabirintoVeloz` / `salvarRecordeLabirintoVeloz` (R-07) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z6, Z7, Z8, Z9.

## 7. Fases

### Fase 1 — Regras do labirinto, gerador DFS, persistência e tema
- Entrega: gerador determinístico de labirinto perfeito (níveis 1–60) validado por BFS, movimento *auto-corridor* com rastro, chaves `recorde.labirinto_veloz` e `partida.labirinto_veloz` e cores do cartão em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `partida_repositorio.dart`, `labirinto_veloz_regras.dart`, `labirinto_veloz_regras_test.dart`, `recorde_repositorio_test.dart`, `partida_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test` (R-01, R-02, R-03, R-04, R-05, R-07, R-08B)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — `ControleDirecional` compartilhado, Notifier, tela, miniatura e catálogo
- Entrega: Labirinto Veloz jogável de ponta a ponta com D-pad compartilhado (Z9), swipe, teclado, rastro, cronômetro com pausa automática, sons, miniatura e recorde.
- Arquivos: `controle_direcional.dart`, `controle_direcional_widget.dart`, `labirinto_veloz_estado.dart`, `labirinto_veloz_notifier.dart`, `labirinto_veloz_jogo.dart`, `labirinto_veloz_page.dart`, `miniatura_labirinto_veloz_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test`
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Ação) e conferir miniatura nos modos claro e escuro — R-12
  - [ ] deslizar e usar D-pad conferindo avanço rápido nos corredores, rastro visitado e bloqueio em parede (`erro`) — R-04, R-05, R-10, R-11
  - [ ] conferir que o tempo só inicia no primeiro movimento e congela ao pausar / minimizar o app — R-06
  - [ ] chegar à saída dentro do tempo conferindo `vitoria`, `DialogoResultado`, próximo nível e recorde em Hub/Recordes — R-07, R-11
  - [ ] deixar o tempo zerar conferindo `derrota`, `DialogoResultado` e `Tentar novamente`, mais modo avião — R-08, R-13
  - [ ] smoke rápido em `Cobrinha` confirmando que o D-pad compartilhado continua igual — R-09

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **Labirinto 13×13 ficar apertado em telas estreitas** → `vlEspessuraParede` proporcional à célula (`clamp(2.0, 3.5)`) e marcador do jogador em círculo/bolinha bem contrastado com brilho neon no escuro.
- **Deslize curto sem querer disparar direção errada** → exigir limiar mínimo no swipe (ex.: `16.0 px`) antes de calcular a direção dominante (`dx` vs `dy`).
- **R2/R5/R6/R8** → já aplicar `withValues(alpha: ...,)`, `Duration(milliseconds: ...,)`, verbos em `-ar`, sem abreviações e sem `bl`/`is` desde o primeiro rascunho.
