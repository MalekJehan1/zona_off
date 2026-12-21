---
tipo: pesquisa
tamanho: G
data: 2026-12-21
commit_base: e49487c
---

# Pesquisa — Retomar partida (v4, Etapa 2)

## 1. Pedido

Permitir sair de uma partida em andamento (voltar ao Hub ou fechar o app) e, ao reabrir o jogo, continuar exatamente de onde parou. Esta etapa é a base da v4 ("base primeiro"), para que os 5 jogos novos da Etapa 4 já nasçam com o contrato de retomada.

## 2. O que já existe e pode ser reaproveitado

- **Persistência centralizada:**
  - `lib/core/persistencia/armazenamento_local.dart:8-79` — `ArmazenamentoLocal` com `SharedPreferencesWithCache` (`allowList: Chaves.listarTodasPermitidas()`), `lerJson`, `salvarJson`, `lerTexto`, `salvarTexto` e `criarEmMemoria` para testes. **Lacuna:** ainda não existe método `remover(String dsChave)` para apagar uma partida encerrada/reiniciada.
  - `lib/core/persistencia/chaves.dart:1-46` — concentra todas as chaves e `listarTodasPermitidas()`. Qualquer chave nova precisa entrar aqui para funcionar no `SharedPreferencesWithCache`.
  - `lib/core/persistencia/leitor_json.dart:3-89` — `LeitorJson` com `lerInt`, `lerBool`, `lerString`, `lerMapa`. **Lacuna:** não possui leitores para listas/mapas aninhados (necessários para tabuleiros, peças, históricos e caminhos sem violar Z5).
  - `lib/core/persistencia/recorde_repositorio.dart:80-296` — exemplar de repositório que recebe `ArmazenamentoLocal` e é exposto por `Provider`.
- **Ciclo de vida e Hub:**
  - `lib/hub/hub_notifier.dart:24-66` — `HubNotifier` mantém `nrVersaoRecorde` para forçar atualização da tela; `HubPage` (`lib/hub/hub_page.dart:16-160`) vive dentro de `StatefulShellRoute.indexedStack` (`lib/core/rotas/rotas.dart:54-69`), ou seja, permanece montada enquanto o jogador abre `/jogo/:id` via `context.push`.
  - `lib/hub/widgets/cartao_jogo_widget.dart:64-84` — já possui selo no canto superior direito (`top: 8.0, right: 8.0`) para `EM BREVE`, com tokens do tema (`cores.corMagenta` / `cores.corTinta` e `cores.corTextoSobreDestaque`). Pode ser reaproveitado para o selo `CONTINUAR` nos dois temas sem criar cor nova.
  - `lib/catalogo/jogo_info.dart:24-48` — `JogoInfo` define metadados e builders por jogo (`idJogo`, `formatarRecorde`).
- **Estados e Notifiers dos 6 jogos candidatos:**
  - `lib/jogos/desliza_numeros/desliza_numeros_estado.dart:3-45` e `desliza_numeros_notifier.dart:10-140` — `.autoDispose`; estado tem `qtLado`, `listaPeca`, `qtMovimento`, `qtSegundo`, `iniciado`, `resolvido`, `novoRecorde`, `recordeAtual`. Usa `Timer` + `_dtInicio`.
  - `lib/jogos/jogo_2048/jogo_2048_estado.dart:1-43` e `jogo_2048_notifier.dart:8-89` — `.autoDispose`; estado tem `listaPeca`, `vlPontuacao`, `vlRecorde`, `vlMaiorPeca`, `venceu`, `continuandoAposVitoria`, `fimDeJogo`, `dialogoVitoriaPendente`.
  - `lib/jogos/sudoku/sudoku_estado.dart:4-47` e `sudoku_notifier.dart:11-152` — `.autoDispose`; estado tem `dificuldade`, `listaDada`, `listaAtual`, `listaConflito`, `indiceSelecionado`, `gerando`, `resolvido`, `recorde`. `build()` agenda `Future.microtask(() => _gerarPartida(DificuldadeSudoku.facil))`.
  - `lib/jogos/tubos_de_cor/tubos_de_cor_estado.dart:1-44` e `tubos_de_cor_notifier.dart:8-136` — `.autoDispose`; estado tem `nrNivel`, `listaTubo`, `listaTuboInicial`, `indiceSelecionado`, `listaHistorico` (`List<List<List<int>>>`), `qtMovimento`, `resolvido`, `travado`. `build()` começa em `recorde.qtNivelConcluido + 1`.
  - `lib/jogos/blocos/blocos_estado.dart:3-54` e `blocos_notifier.dart:8-207` — `.autoDispose`; estado tem `listaCelula`, `listaPeca` (`List<PecaBloco?>`), `listaIndiceLimpando`, `indiceSelecionado`, `vlPontuacao`, `vlRecorde`, `dsMensagem`, `animandoSaida`, `fimDeJogo`, `novoRecorde`. `PecaBloco` (`blocos_regras.dart:10-18`) guarda `listaPosicao`, `cdCor`, `qtAltura`, `qtLargura` (sem ID de formato).
  - `lib/jogos/liga_cores/liga_cores_estado.dart:1-52` e `liga_cores_notifier.dart:8-129` — `.autoDispose`; estado tem `nrNivel`, `qtLado`, `mapaPonta`, `mapaCaminho` (`Map<int, List<int>>`), `cdCorDesenhando`, `qtParLigado`, `qtTotalPar`, `vlPercentualPreenchido`, `todosLigados`, `resolvido`. `build()` começa em `recorde.qtNivelConcluido + 1`.

## 3. Regra/mecânica e lacunas encontradas

1. **Desliza Números (cronômetro):** ao restaurar partida com `iniciado == true` e `qtSegundo > 0`, é preciso recompor `_dtInicio` (ex.: `DateTime.now().subtract(Duration(seconds: qtSegundo))`) ou retomar o timer só no próximo toque, para não zerar o tempo nem contar o tempo fora do app.
2. **Blocos (animação de limpeza de 520 ms):** durante `280 ms + 240 ms` de destaque/saída, `state.listaCelula` ainda contém as células cheias (`resultado.listaCelulaComPeca`). A gravação deve salvar `resultado.listaCelula` (estado já assentado), nunca o estado intermediário de animação.
3. **Blocos (serialização de peça):** `PecaBloco` não tem índice de formato; precisa serializar `cd_cor`, `qt_altura`, `qt_largura` e `lista_posicao` (`[{nr_linha, nr_coluna}]`) ou adicionar um campo de índice.
4. **Sudoku (geração assíncrona no `build()`):** ao encontrar partida salva válida, `build()` não pode disparar o `Isolate.run` de geração. `listaConflito` é derivável por `SudokuRegras.listarIndicesConflito`.
5. **Tubos de Cor (histórico de desfazer):** `listaHistorico` é uma lista de cópias completas do estado dos tubos. Precisa decidir se persiste inteiro, com teto ou não persiste ao retomar. `listaTuboInicial` pode ser regenerado por `TubosDeCorRegras.gerarNivel(nrNivel)`.
6. **Liga Cores (deriváveis):** `mapaPonta`, `qtTotalPar` e `qtLado` vêm de `LigaCoresRegras.gerarNivel(nrNivel)`; `qtParLigado`, `vlPercentualPreenchido` e `todosLigados` são recalculáveis. Basta salvar `nr_nivel`, `qt_lado` (para validar versão do gerador) e `mapa_caminho`.
7. **2048 (`dialogoVitoriaPendente`):** se o app fechar exatamente quando o jogador atingiu 2048 e o diálogo está aberto, deve retomar de forma consistente (ex.: não persistir `dialogoVitoriaPendente` e já assumir `continuandoAposVitoria` se não for `fimDeJogo`, ou reexibir o diálogo).
8. **Partida encerrada / reiniciada:** ao vencer, perder, reiniciar ou trocar tamanho/dificuldade, a chave salva precisa ser removida (ou substituída). Se o JSON estiver corrompido ou com `versao` incompatível, cair silenciosamente em partida nova (Z5).
9. **Sincronia do Hub:** como `HubPage` fica montada no `indexedStack`, o selo `CONTINUAR` precisa atualizar assim que uma partida é salva ou removida (via provider reativo ou notificação explícita).
10. **Visual nos dois temas:** o selo `CONTINUAR` no `CartaoJogoWidget` reaproveita `CoresJogo` já existente (ex.: `corMenta`/`corLima` no claro ou `corCiano`/`corVerde` no escuro, ou mesmo estilo do selo `EM BREVE` com `corTextoSobreDestaque`); nenhuma cor fixa fora do tema (Z1).

## 4. Impacto em persistência (chaves novas)

Proposta base (formato JSON exato vai para a `spec.md` após aprovação):

- Uma chave por jogo retomável em `Chaves` (todas adicionadas em `Chaves.listarTodasPermitidas()`):
  - `partida.desliza_numeros`
  - `partida.2048`
  - `partida.sudoku`
  - `partida.tubos_de_cor`
  - `partida.blocos`
  - `partida.liga_cores`
- Toda chave guarda um objeto JSON com `"versao": 1` para permitir descarte seguro se o formato mudar no futuro.
- Nenhuma chave existente de recorde/ajustes/sequência é alterada (sem migração de `versao_dados`).
- Novo método `remover(String dsChave)` em `ArmazenamentoLocal` e novos helpers em `LeitorJson` (`lerLista`, etc.).
- Novo repositório `PartidaRepositorio` em `lib/core/persistencia/partida_repositorio.dart` (Z3).

## 5. Regras invioláveis tocadas

- **Z1:** selo `CONTINUAR` no Hub usa apenas tokens de `CoresJogo` / `colorScheme`.
- **Z2:** imports sempre `package:zona_off/…`.
- **Z3:** `SharedPreferences` continua isolado em `ArmazenamentoLocal`; todas as chaves `partida.*` em `Chaves` e em `listarTodasPermitidas()`; leitura/gravação via `PartidaRepositorio`.
- **Z5:** nenhum cast direto (`as int`, `as List`); estender `LeitorJson` com helpers seguros.
- **Z6:** se houver métodos de validação/reparo no `*_regras.dart`, continuam Dart puro com testes.
- **Z8:** nada de `if (id == …)` fora do catálogo — `JogoInfo` ou mapa no catálogo informa se o jogo tem partida salva / como consultar.

## 6. Exemplares a imitar

- Repositório: `lib/core/persistencia/recorde_repositorio.dart`
- Estado: `lib/jogos/desliza_numeros/desliza_numeros_estado.dart`
- Notifier: `lib/jogos/desliza_numeros/desliza_numeros_notifier.dart`
- Teste de repositório: `test/core/persistencia/recorde_repositorio_test.dart`
- Selo no cartão do Hub: `lib/hub/widgets/cartao_jogo_widget.dart`

## 7. EM ABERTO

1. **Quais jogos retomam?** Proposta do plano: **sim** para Desliza Números, 2048, Sudoku, Tubos de Cor, Blocos e Liga Cores; **não** para Jogo da Velha, Memória, Cobrinha e Quebra-Tijolos (curtos ou em tempo real). Confirma?
2. **Quando gravar?**
   - Opção A (**recomendada**): gravar **a cada jogada concluída** (no `Notifier`, após atualizar o estado). Em jogos de tabuleiro o JSON é pequeno (< 2 KB) e garante retomada mesmo se o Android matar o app em segundo plano sem disparar callback.
   - Opção B: gravar apenas ao sair da tela / `AppLifecycleState.paused`.
3. **Como mostrar no Hub?**
   - Opção A (**recomendada**): selo **`CONTINUAR`** no canto superior direito do cartão do jogo (reaproveitando a posição do selo `EM BREVE`) + manter o recorde na linha de baixo.
   - Opção B: substituir/complementar o texto de recorde por `"Em andamento • <info>"` sem selo.
4. **Desliza Números / Tubos de Cor (detalhes menores):**
   - No **Desliza Números**, retomar o cronômetro a partir do próximo movimento (`qtSegundo` congelado até mexer) ou imediatamente ao abrir?
   - No **Tubos de Cor**, salvar o histórico de desfazer (`listaHistorico`) junto (com teto, ex. 50) ou retomar o nível sem histórico anterior?
