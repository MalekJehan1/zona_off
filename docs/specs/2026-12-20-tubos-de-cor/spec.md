---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-20
branch: main
commit_base: dfae285
pesquisa: docs/specs/2026-12-20-tubos-de-cor/pesquisa.md
---

# Tubos de Cor (v2 — jogo 1/3)

## 1. Objetivo

Entregar o jogo **Tubos de Cor** como o primeiro da v2, saindo de "Em breve" no catálogo. Quem joga separa segmentos de líquido colorido em tubos de ensaio até cada tubo ficar vazio ou completo com uma única cor, avançando por níveis determinísticos e sempre solúveis, nos estilos claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Capacidade fixa de 4 segmentos por tubo; sempre 2 tubos vazios extras; cores crescem com o nível: nível 1 = 3 cores, nível 2 = 4, nível 3 = 5, nível 4 = 6, nível 5+ = 7 | teste de regras |
| R-02 | Geração determinística por nível (`nrNivel`) e **sempre solúvel** (verificada por solver DFS com limite de estados); nenhum tubo começa já completo com a mesma cor | teste de regras (níveis 1–100) |
| R-03 | Despejar só é permitido quando a origem não está vazia, o destino tem espaço (`< 4`) e está vazio ou com a mesma cor no topo; move todos os segmentos contíguos do topo que couberem | teste de regras |
| R-04 | Tocar em tubo não vazio seleciona e eleva o tubo; tocar no mesmo desseleciona; tocar em destino válido despeja e conta 1 movimento; tocar em destino inválido não vazio troca a seleção para esse tubo | teste de regras + manual |
| R-05 | **Desfazer** restaura o estado imediatamente anterior dos tubos, limpa a seleção e decrementa o contador de movimentos (mínimo 0); desabilitado quando não há histórico | teste de regras + manual |
| R-06 | **Reiniciar** volta o nível atual ao estado inicial exato, zera movimentos, histórico e aviso de travamento | teste de regras + manual |
| R-07 | Vitória quando todo tubo está vazio ou cheio (4 segmentos) com uma única cor; vibra sucesso, salva `qt_nivel_concluido`, registra sequência diária e abre `DialogoResultado` com "Próximo nível" e "Voltar" | teste de regras + manual |
| R-08 | Travamento: quando não existe nenhum movimento útil (ignora despejar tubo monocromático em tubo vazio), exibe aviso inline sugerindo Desfazer ou Reiniciar, sem travar o jogador em modal | teste de regras + manual |
| R-09 | Persistência: salva `qt_nivel_concluido` na chave `recorde.tubos_de_cor`; ao reabrir o jogo, começa no nível `qt_nivel_concluido + 1`; cartão do Hub e tela Recordes exibem `Nível N` | teste de repositório + manual |
| R-10 | Visual nos dois modos (claro Brinquedo e escuro Neon) usando apenas tokens de `CoresJogo`: tubos em vidro com borda/brilho, destaque de seleção, faixa de brilho no líquido e quebra em 2 linhas centralizadas para 6–9 tubos | manual (claro e escuro) |
| R-11 | Miniatura `MiniaturaTubosWidget` com 3 tubos coloridos funcionando nos dois temas; cartão sai de "Em breve" na categoria Lógica e abre `/jogo/tubos_de_cor` | manual |
| R-12 | Offline, zero acesso à rede, cores só em `lib/core/tema/cores_jogo.dart` e regras em Dart puro com cobertura de testes | checador + `flutter test` |

## 3. Fora de escopo

- Seletor para rejogar níveis anteriores (a v1 do jogo abre sempre no nível atual).
- Tubo extra opcional ou dica automática.
- Animação de arco de líquido derramando (v1 usa elevação animada do tubo selecionado e transição suave dos segmentos).
- Sons (adiados para a v4).
- Retomar partida no meio do nível após fechar o app.
- Blocos e Liga Cores (próximas specs da v2).

## 4. Decisões

- **Gerador determinístico + solver DFS com estado canônico** — garante 100% de solubilidade e permite que "Reiniciar" volte ao mesmo nível, diferentemente da prévia. Descartado: embaralhamento sem validação (pode gerar nível insolúvel) e despejo reverso (não garante exatamente 2 tubos vazios ao final sem pós-processamento complexo).
- **Trocar seleção ao tocar em destino inválido não vazio** — mais fluido que desselecionar como na prévia. Descartado: desselecionar a cada toque errado.
- **Aviso inline de travamento em vez de diálogo de derrota** — o jogador pode desfazer ou reiniciar sem interromper o fluxo. Descartado: modal bloqueante de fim de jogo.
- **Cores dos líquidos e dos tubos via `CoresJogo`** (`buscarCorLiquidoTubos(int cdCor)`, `corCartaoTubosInicio`, `corCartaoTubosFim`) — cumpre Z1 e evita `Color(0x…)` fora de `lib/core/tema/`.
- **Progresso persistido apenas como `qt_nivel_concluido`** — alinha com a prévia (`Nível N`) e mantém a chave simples. Descartado: salvar recorde de movimentos por nível infinito.

## 5. Persistência

Chave nova em `lib/core/persistencia/chaves.dart` (`Chaves.recordeTubosDeCor`, incluída em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.tubos_de_cor"
{ "qt_nivel_concluido": 0 }
```

Leitura via `LeitorJson.lerInt(mapa, 'qt_nivel_concluido')` em `RecordeRepositorio.lerRecordeTubosDeCor()`.
Gravação via `RecordeRepositorio.salvarRecordeTubosDeCor(RecordeTubosDeCor recorde)`, mantendo sempre o maior `qtNivelConcluido`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/tema/cores_jogo.dart` | alterar | adicionar `corCartaoTubosInicio`, `corCartaoTubosFim` e método `buscarCorLiquidoTubos(int cdCor)` (+ `copyWith`/`lerp`) | campos existentes em `cores_jogo.dart` |
| `lib/core/persistencia/chaves.dart` | alterar | adicionar `recordeTubosDeCor` e incluir em `listarTodasPermitidas()` | `recordeMemoria` |
| `lib/core/persistencia/recorde_repositorio.dart` | alterar | adicionar `RecordeTubosDeCor`, `lerRecordeTubosDeCor`, `salvarRecordeTubosDeCor` | `RecordeMemoria` |
| `lib/jogos/tubos_de_cor/tubos_de_cor_regras.dart` | criar | regras puras (capacidade, despejo, seleção, vitória, travamento, cores por nível) + gerador determinístico com solver DFS (`verificarSoluvel`) | `desliza_numeros_regras.dart` |
| `lib/jogos/tubos_de_cor/tubos_de_cor_estado.dart` | criar | estado imutável (`nrNivel`, `listaTubo`, `listaTuboInicial`, `indiceSelecionado`, `pilhaHistorico`, `qtMovimento`, `resolvido`, `travado`) | `desliza_numeros_estado.dart` |
| `lib/jogos/tubos_de_cor/tubos_de_cor_notifier.dart` | criar | Notifier `.autoDispose` orquestrando toque, desfazer, reiniciar, próximo nível, vibração, recorde e sequência | `desliza_numeros_notifier.dart` |
| `lib/jogos/tubos_de_cor/widgets/tubo_widget.dart` | criar | desenho de um tubo (vidro, elevação de seleção, segmentos coloridos com brilho lateral) | `tabuleiro_desliza_widget.dart` |
| `lib/jogos/tubos_de_cor/tubos_de_cor_page.dart` | criar | tela usando `CabecalhoJogo`, `PilulaInfo`, `CartaoTabuleiro`, `BotaoJogo` e `DialogoResultado` | `desliza_numeros_page.dart` |
| `lib/hub/miniaturas/miniatura_tubos_widget.dart` | criar | miniatura com 3 tubos coloridos nos dois temas | `miniatura_desliza_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | alterar | ativar `tubos_de_cor` (`disponivel: true`), ligar página, miniatura, cores do cartão e `_formatarRecordeTubosDeCor` | entrada `desliza_numeros` |
| `test/jogos/tubos_de_cor_regras_test.dart` | criar | testes de R-01 a R-08 (incluindo solubilidade dos níveis 1 a 100) | `desliza_numeros_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | alterar | teste de `lerRecordeTubosDeCor` / `salvarRecordeTubosDeCor` (R-09) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z6, Z7, Z8.

## 7. Fases

### Fase 1 — Regras, gerador e persistência
- Entrega: regras puras em Dart, gerador determinístico com solver DFS validando solubilidade dos níveis 1–100, chave/repositório de recorde e tokens em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `tubos_de_cor_regras.dart`, `tubos_de_cor_regras_test.dart`, `recorde_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado novo (apenas 1 R2 por conflito já conhecido com `dart format` tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (3 achados reais corrigidos: R6 + 2 R3; R2 de tall style anotados)
  - [x] `flutter test` (R-01, R-02, R-03, R-07, R-08, R-09)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — Estado, Notifier, tela e ligação no catálogo
- Entrega: Tubos de Cor jogável de ponta a ponta, com miniatura, recorde no Hub/Recordes, claro e escuro.
- Arquivos: `tubos_de_cor_estado.dart`, `tubos_de_cor_notifier.dart`, `widgets/tubo_widget.dart`, `tubos_de_cor_page.dart`, `miniatura_tubos_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado novo (apenas 23 R2 do conflito conhecido com `dart format -l 160` tall style do Dart 3.11)
  - [x] revisão de padrão sem achado pendente (3 achados reais corrigidos em `tubo_widget.dart`: 2× R6 e 1× R3; R2 de tall style anotados)
  - [x] `flutter test`
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Lógica) e conferir miniatura nos modos claro e escuro — R-11
  - [ ] selecionar, trocar seleção em tubo inválido, despejar, desfazer e reiniciar — R-04, R-05, R-06
  - [ ] concluir o nível 1 e ver diálogo "Próximo nível"; fechar e reabrir para confirmar nível 2 salvo — R-07, R-09
  - [ ] jogar até 7 cores (ou conferir layout em claro/escuro e modo avião) — R-10, R-12

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **Solver DFS em nível com 7 cores pode demorar em alguma semente ruim** → limite de nós (`vlLimiteEstado`) + troca rápida para a próxima tentativa; o teste dos níveis 1–100 mede e garante geração rápida.
- **9 tubos em telas estreitas (360 dp)** → quebra em duas linhas centralizadas (5 + 4), com largura adaptativa via `LayoutBuilder`.
- **Diferenciar 7 cores para daltônicos ou brilho neon no escuro** → escolher as 7 cores distintas da prévia com contraste alto nos dois modos; se o dono pedir depois, adicionar símbolos nos líquidos em spec futura.
