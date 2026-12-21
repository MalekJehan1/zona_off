---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-20
branch: main
commit_base: dfae285
pesquisa: docs/specs/2026-12-20-liga-cores/pesquisa.md
---

# Liga Cores (v2 — jogo 3/3)

## 1. Objetivo

Entregar o jogo **Liga Cores** como o terceiro e último da v2, saindo de "Em breve" no catálogo. Quem joga arrasta o dedo para ligar pares de pontos da mesma cor sem cruzar caminhos, preenchendo 100% da grade, com progressão contínua de níveis nos estilos claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Gerador determinístico por número do nível (`nrNivel >= 1`): níveis 1–10 em grade 5×5 (4–5 cores), 11–30 em 6×6 (5–6 cores) e 31+ em 7×7 (6–7 cores), sempre com solução válida que preenche 100% do tabuleiro | teste de regras (níveis 1 a 60) |
| R-02 | Cada nível gerado possui segmentos contíguos de tamanho ≥ 3 (sem par trivial de duas casas) e pontas com cores distintas | teste de regras |
| R-03 | Iniciar arraste em uma ponta reinicia o caminho daquela cor; iniciar no meio de um caminho existente trunca o caminho naquela célula para continuar dali | teste de regras + manual |
| R-04 | Movimento só aceita células ortogonalmente vizinhas; voltar para a penúltima célula desfaz o último passo; não cruza o próprio caminho nem entra em ponta de outra cor; parar ao atingir a outra ponta da mesma cor | teste de regras |
| R-05 | Arrastar sobre o caminho de outra cor corta aquele caminho no ponto de cruzamento | teste de regras + manual |
| R-06 | Vitória detectada somente quando **todos** os pares estão ligados **e** 100% das células estão preenchidas; se todos ligados mas houver célula vazia, exibe aviso orientando a preencher o resto | teste de regras + manual |
| R-07 | Visual com linhas contínuas arredondadas desenhadas via `CustomPainter` conectando células consecutivas do mesmo caminho, além das pontas circulares com destaque/brilho no modo escuro Neon | manual (claro e escuro) |
| R-08 | Persistência: salva o maior `qt_nivel_concluido` em `recorde.liga_cores`, vibra, registra sequência diária e abre `DialogoResultado` com botão "Próximo nível"; Hub e Recordes exibem `Nível N` | teste de repositório + manual |
| R-09 | Miniatura `MiniaturaLigaCoresWidget` (caminhos coloridos com pontas circulares) nos dois temas; cartão sai de "Em breve" na categoria Lógica e abre `/jogo/liga_cores` | manual |
| R-10 | Offline, zero acesso à rede, cores só em `lib/core/tema/cores_jogo.dart` e regras em Dart puro com cobertura de testes | checador + `flutter test` |

## 3. Fora de escopo

- Botão de dica mostrando o caminho da solução.
- Temporizador ou limite de movimentos / estrelas por nível.
- Retomar um nível em andamento (com caminhos parciais) após fechar o app.
- Sons (adiados para a v4).
- Jogos da v3 (Cobrinha, Estacionamento, Parafusos, etc.).

## 4. Decisões

- **Gerador por caminho hamiltoniano + *backbite* + fatiamento contíguo** — roda em microssegundos em Dart puro (sem `Isolate`), é determinístico por `nrNivel` e garante matematicamente que todo nível tem solução preenchendo 100% da grade. Descartado: manter só 3 níveis fixos ou gerar pontas aleatórias com solver de backtracking pesado.
- **Linhas contínuas via `CustomPainter` sobre a grade** — muito mais legível e fiel ao gênero do que apenas bolinhas soltas nas células. Descartado: desenhar só pontos pequenos (`<s>`) como na prévia HTML.
- **Cores via `CoresJogo`** (`corCartaoLigaCoresInicio`, `corCartaoLigaCoresFim`, `buscarCorLigaCores(int cdCor)`) — cumpre Z1 sem acoplar o jogo ao `buscarCorLiquidoTubos`.
- **Progresso contínuo salvo em `recorde.liga_cores`** (`qt_nivel_concluido`), igual ao padrão de `Tubos de Cor`. Descartado: limitar o jogo a 3 níveis.

## 5. Persistência

Chave nova em `lib/core/persistencia/chaves.dart` (`Chaves.recordeLigaCores`, incluída em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.liga_cores"
{ "qt_nivel_concluido": 0 }
```

Leitura via `LeitorJson.lerInt(mapa, 'qt_nivel_concluido')` em `RecordeRepositorio.lerRecordeLigaCores()`.
Gravação via `RecordeRepositorio.salvarRecordeLigaCores(RecordeLigaCores recorde)`, mantendo sempre o maior `qtNivelConcluido`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/tema/cores_jogo.dart` | alterar | adicionar `corCartaoLigaCoresInicio`, `corCartaoLigaCoresFim` e método `buscarCorLigaCores(int cdCor)` (+ `copyWith`/`lerp`) | campos e `buscarCorPecaBlocos` em `cores_jogo.dart` |
| `lib/core/persistencia/chaves.dart` | alterar | adicionar `recordeLigaCores` e incluir em `listarTodasPermitidas()` | `recordeTubosDeCor` |
| `lib/core/persistencia/recorde_repositorio.dart` | alterar | adicionar `RecordeLigaCores`, `lerRecordeLigaCores`, `salvarRecordeLigaCores` | `RecordeTubosDeCor` |
| `lib/jogos/liga_cores/liga_cores_regras.dart` | criar | regras puras (gerador hamiltoniano com *backbite*, fatiamento ≥ 3, início/movimento/corte de caminhos, progresso, vitória) | `tubos_de_cor_regras.dart` |
| `lib/jogos/liga_cores/liga_cores_estado.dart` | criar | estado imutável (`nrNivel`, `qtLado`, `mapaPonta`, `mapaCaminho`, `cdCorDesenhando`, `qtParLigado`, `qtTotalPar`, `vlPercentualPreenchido`, `todosLigados`, `resolvido`) | `tubos_de_cor_estado.dart` |
| `lib/jogos/liga_cores/liga_cores_notifier.dart` | criar | Notifier `.autoDispose` orquestrando toque/arraste, fim de traço, reinício, avanço de nível, recorde, vibração e sequência | `tubos_de_cor_notifier.dart` |
| `lib/jogos/liga_cores/widgets/tabuleiro_liga_cores_widget.dart` | criar | grade N×N com `GestureDetector` (pan/tap) e `CustomPainter` desenhando caminhos contínuos e pontas circulares | `tabuleiro_blocos_widget.dart` |
| `lib/jogos/liga_cores/liga_cores_page.dart` | criar | tela usando `CabecalhoJogo`, `PilulaInfo`, `CartaoTabuleiro`, `BotaoJogo` e `DialogoResultado` | `tubos_de_cor_page.dart` |
| `lib/hub/miniaturas/miniatura_liga_cores_widget.dart` | criar | miniatura com `CustomPainter` de caminhos coloridos em L e pontas nos dois temas | `miniatura_blocos_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | alterar | ativar `liga_cores` (`disponivel: true`), ligar página, miniatura, cores do cartão e `_formatarRecordeLigaCores` | entrada `tubos_de_cor` |
| `test/jogos/liga_cores_regras_test.dart` | criar | testes de R-01, R-02, R-03, R-04, R-05, R-06 | `tubos_de_cor_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | alterar | teste de `lerRecordeLigaCores` / `salvarRecordeLigaCores` (R-08) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z6, Z7, Z8.

## 7. Fases

### Fase 1 — Regras, gerador, persistência e tema
- Entrega: gerador determinístico de níveis com solução garantida (5×5, 6×6, 7×7), regras puras de desenho/corte/vitória, chave/repositório de recorde e tokens em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `liga_cores_regras.dart`, `liga_cores_regras_test.dart`, `recorde_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado real novo (restam somente 4 R2 do conflito conhecido tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (14 achados corrigidos: R8, R3, R6 e `gerador` do exemplar)
  - [x] `flutter test` (44/44 — R-01, R-02, R-03, R-04, R-05, R-06, R-08)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — Estado, Notifier, tela, miniatura e catálogo
- Entrega: Liga Cores jogável de ponta a ponta com caminhos contínuos, miniatura, recorde no Hub/Recordes, claro e escuro.
- Arquivos: `liga_cores_estado.dart`, `liga_cores_notifier.dart`, `widgets/tabuleiro_liga_cores_widget.dart`, `liga_cores_page.dart`, `miniatura_liga_cores_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado real novo (1 R3 corrigido; restam somente 13 R2 do conflito conhecido tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (7 achados corrigidos: reuso de `LigaCoresRegras.verificarTodosLigados` no notifier e linhas vazias R3 no tabuleiro e na miniatura)
  - [x] `flutter test` (44/44 passando)
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Lógica) e conferir miniatura nos modos claro e escuro — R-09
  - [ ] arrastar ligando pontos, voltar atrás no caminho e cortar o caminho de outra cor — R-03, R-04, R-05
  - [ ] ligar todos os pares deixando célula vazia (ver aviso) e depois preencher 100% para concluir — R-06
  - [ ] avançar para próximo nível e conferir recorde salvo no Hub e em Recordes — R-08
  - [ ] conferir visual nos modos claro/escuro e modo avião — R-07, R-10

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **Pontas de uma mesma cor caírem ortogonalmente adjacentes** (tornando o traço fácil demais) → no fatiamento, preferir cortes em que a distância de Manhattan entre `pontaA` e `pontaB` seja > 1, com fallback seguro após poucas tentativas para nunca travar.
- **Imprecisão ao arrastar rápido entre células** → usar `onPanStart`/`onPanUpdate` chamando o movimento célula a célula (ou interpolando passo ortogonal quando o dedo pula 1 célula em diagonal? Mantemos regra estrita de adjacência ortogonal e capturamos `localPosition` com `clamp` para `0..qtLado-1`).
- **Alterações locais não commitadas de `tubos_de_cor` e `blocos`** → ao rodar o checador, considerar apenas os arquivos de Liga Cores.
