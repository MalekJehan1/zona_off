---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-20
branch: main
commit_base: 0f57420
pesquisa: docs/specs/2026-12-20-quebra-tijolos/pesquisa.md
---

# Quebra-Tijolos (v3 — jogo 2/2)

## 1. Objetivo

Entregar o jogo **Quebra-Tijolos** como o segundo da v3, saindo de "Em breve" no catálogo. Quem joga desliza a raquete para rebater a bola, destruir todos os tijolos de cada fase e avançar em fases crescentes batendo o recorde de pontuação, nos estilos claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Área lógica normalizada (`1.0 × 1.25`), raquete limitada às bordas (`0..1`), 3 vidas iniciais e bola presa à raquete antes do lançamento | teste de regras |
| R-02 | Geração determinística de fases por `nrFase >= 1` com padrões simétricos variados (mínimo 5 formatos), tijolos de resistência 1 ou 2 e aumento suave de velocidade da bola (com teto) | teste de regras |
| R-03 | Física pura em `avancarQuadro(estado, dt)`: rebote nas paredes esquerda/direita/topo, rebote na raquete com ângulo proporcional ao ponto de impacto (evita trajetória puramente horizontal/vertical), colisão e dano/destruição nos tijolos | teste de regras |
| R-04 | Pontuação: `+5` ao danificar tijolo de resistência 2, `+10` ao destruir tijolo, `+50` bônus ao limpar todos os tijolos da fase; ao perder a bola, reduz 1 vida (ou fim de jogo ao chegar em 0) | teste de regras |
| R-05 | Controles responsivos por arraste horizontal na área do jogo (+ setas do teclado) e toque para lançar a bola; pausa automática ao minimizar/sair da tela | manual |
| R-06 | Ao concluir a fase, exibe aviso breve / botão "Próxima fase" (ou avança automaticamente com bola presa na raquete e bônus aplicado); ao perder todas as vidas, vibra, salva recorde, registra sequência diária e abre `DialogoResultado` | manual |
| R-07 | Persistência: salva maior `vl_pontuacao` em `recorde.quebra_tijolos`; Hub e Recordes exibem `Recorde: N pts` | teste de repositório + manual |
| R-08 | Visual nos dois modos (claro Brinquedo e escuro Neon) usando apenas tokens de `CoresJogo`: tijolos coloridos com indicação visual de resistência 2 (contorno/brilho reforçado), raquete arredondada e bola com halo no modo neon | manual (claro e escuro) |
| R-09 | Miniatura `MiniaturaQuebraTijolosWidget` (fileira de tijolos, bola e raquete) nos dois temas; cartão sai de "Em breve" na categoria Ação e abre `/jogo/quebra_tijolos` | manual |
| R-10 | Offline, zero acesso à rede, cores só em `lib/core/tema/cores_jogo.dart` e física/regras em Dart puro com cobertura de testes | checador + `flutter test` |

## 3. Fora de escopo

- Power-ups (multibola, raquete larga, laser, etc.).
- Tijolos indestrutíveis.
- Sons (adiados para a v4).
- Retomar fase em andamento após fechar o app.
- Restantes jogos "Em breve" (v4).

## 4. Decisões

- **Motor de renderização: Opção B escolhida (`flame`)** — adiciona `flame` ao `pubspec.yaml` (autorizado para v3 em `padrao.md`), mantendo toda a física e geração de fases em Dart puro (`quebra_tijolos_regras.dart`) para preservar Z6 e testes unitários rápidos. A camada Flame (`QuebraTijolosJogo extends FlameGame`) fica em `lib/jogos/quebra_tijolos/quebra_tijolos_jogo.dart`, só orquestrando loop/renderização/gestos e repassando `dt`/eventos para o Notifier/regras.
- **Coordenadas lógicas normalizadas (`1.0 × 1.25`)** — desacopla a física do tamanho da tela e facilita testes unitários precisos. Descartado: usar pixels diretamente nas regras.
- **Clamping de `dt` (máx. `0.033` s por quadro)** — impede que a bola atravesse tijolos ou paredes em engasgos de frame. Descartado: usar `dt` bruto sem limite.
- **Paleta via `CoresJogo`** (`corCartaoQuebraTijolosInicio`, `corCartaoQuebraTijolosFim`, `buscarCorTijolo(int cdCor)`) — cumpre Z1.

## 5. Persistência

Chave nova em `lib/core/persistencia/chaves.dart` (`Chaves.recordeQuebraTijolos`, incluída em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.quebra_tijolos"
{ "vl_pontuacao": 0 }
```

Leitura via `LeitorJson.lerInt(mapa, 'vl_pontuacao')` em `RecordeRepositorio.lerRecordeQuebraTijolos()`.
Gravação via `RecordeRepositorio.salvarRecordeQuebraTijolos(RecordeQuebraTijolos recorde)`, mantendo sempre a maior `vlPontuacao`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `pubspec.yaml` | alterar | adicionar dependência `flame` (compatível com Flutter 3.41.9 / Dart 3.11.5) | — |
| `lib/core/tema/cores_jogo.dart` | alterar | adicionar `corCartaoQuebraTijolosInicio`, `corCartaoQuebraTijolosFim` e `buscarCorTijolo(int cdCor)` (+ `copyWith`/`lerp`) | campos e `buscarCorLigaCores` |
| `lib/core/persistencia/chaves.dart` | alterar | adicionar `recordeQuebraTijolos` e incluir em `listarTodasPermitidas()` | `recordeCobrinha` |
| `lib/core/persistencia/recorde_repositorio.dart` | alterar | adicionar `RecordeQuebraTijolos`, `lerRecordeQuebraTijolos`, `salvarRecordeQuebraTijolos` | `RecordeCobrinha` |
| `lib/jogos/quebra_tijolos/quebra_tijolos_regras.dart` | criar | física pura, geração determinística de fases, colisão parede/raquete/tijolo, vidas, pontuação | `cobrinha_regras.dart` |
| `lib/jogos/quebra_tijolos/quebra_tijolos_estado.dart` | criar | estado imutável (`nrFase`, `listaTijolo`, `vlRaqueteX`, `vlBolaX`, `vlBolaY`, `vlVelocidadeX`, `vlVelocidadeY`, `qtVida`, `vlPontuacao`, `vlRecorde`, `bolaPresa`, `pausado`, `fimDeJogo`, `novoRecorde`, `dsMensagem`) | `cobrinha_estado.dart` |
| `lib/jogos/quebra_tijolos/quebra_tijolos_notifier.dart` | criar | Notifier `.autoDispose` orquestrando lançamento, raquete, quadro físico, troca de fase, pausa, recorde, vibração e sequência | `cobrinha_notifier.dart` |
| `lib/jogos/quebra_tijolos/quebra_tijolos_jogo.dart` | criar | `QuebraTijolosJogo extends FlameGame` com `PanDetector`/`TapDetector`, renderizando tijolos, bola e raquete com tokens de `CoresJogo` | — |
| `lib/jogos/quebra_tijolos/quebra_tijolos_page.dart` | criar | tela (`ConsumerStatefulWidget` com `GameWidget`, ciclo de vida e teclado) usando `CabecalhoJogo`, `PilulaInfo`, `CartaoTabuleiro`, `BotaoJogo` e `DialogoResultado` | `cobrinha_page.dart` |
| `lib/hub/miniaturas/miniatura_quebra_tijolos_widget.dart` | criar | miniatura com `CustomPainter` de tijolos, bola e raquete nos dois temas | `miniatura_cobrinha_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | alterar | ativar `quebra_tijolos` (`disponivel: true`), ligar página, miniatura, cores do cartão e `_formatarRecordeQuebraTijolos` | entrada `cobrinha` |
| `test/jogos/quebra_tijolos_regras_test.dart` | criar | testes de R-01, R-02, R-03, R-04 | `cobrinha_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | alterar | teste de `lerRecordeQuebraTijolos` / `salvarRecordeQuebraTijolos` (R-07) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z4, Z5, Z6, Z7, Z8.

## 7. Fases

### Fase 1 — Física, gerador de fases, persistência e tema
- Entrega: regras puras normalizadas com rebote/ângulo, colisão de tijolo, geração de fases determinísticas, vidas/pontuação, chave/repositório de recorde e tokens em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `quebra_tijolos_regras.dart`, `quebra_tijolos_regras_test.dart`, `recorde_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado real novo (somente 4 R2 do conflito conhecido tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (6 achados corrigidos: R6 `vlVelocidadeX`/`vlVelocidadeY`/`vlDeltaTempo`/`resultadoFaseConcluida`, R8 `estaNaBorda`/`estaNoMiolo`/`rebotouParede`/`rebotouRaquete`, R5 `_ajustarVelocidadeVerticalMinima`)
  - [x] `flutter test` (54/54 — R-01, R-02, R-03, R-04, R-07)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — Estado, Notifier, tela, miniatura e catálogo
- Entrega: Quebra-Tijolos jogável de ponta a ponta com `FlameGame` + `GameWidget`, arraste, pausa, transição de fases, `DialogoResultado`, miniatura, recorde no Hub/Recordes, claro e escuro.
- Arquivos: `quebra_tijolos_estado.dart`, `quebra_tijolos_notifier.dart`, `quebra_tijolos_jogo.dart`, `quebra_tijolos_page.dart`, `miniatura_quebra_tijolos_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado real novo (4 R5 corrigidos; restam somente 12 R2 do conflito conhecido tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (7 achados corrigidos: R5 em `quebra_tijolos_jogo.dart` e `quebra_tijolos_page.dart`, e `calcularLancamentoPorRaquete` em `quebra_tijolos_regras.dart`)
  - [x] `flutter test` (54/54 passando)
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Ação) e conferir miniatura nos modos claro e escuro — R-09
  - [ ] lançar a bola, mover a raquete por arraste, pausar e retomar — R-05
  - [ ] destruir tijolos de resistência 1 e 2 e avançar de fase — R-03, R-04, R-06
  - [ ] perder as 3 vidas para ver `DialogoResultado` e conferir recorde no Hub e em Recordes — R-06, R-07
  - [ ] conferir visual nos modos claro/escuro e modo avião — R-08, R-10

## 8. Bloqueios externos

Nenhum (`flame` aprovado pelo dono).

## 9. Riscos

- **Tunelamento da bola em frames lentos** → limitar `dt` a no máximo `0.033` s e dividir em subpassos se o deslocamento exceder metade do raio da bola.
- **Rebote preso em linha horizontal quase reta** → impor módulo mínimo de velocidade vertical (`|vlVelY| >= 0.35 * vlVelocidade`) após qualquer rebote.
- **Ticker continuar ativo ao sair da tela** → parar e descartar o `Ticker` no `dispose()` e pausar em `AppLifecycleState.paused`/`inactive`.
