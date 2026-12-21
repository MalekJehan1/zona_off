---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-21
branch: main
commit_base: e49487c
pesquisa: docs/specs/2026-12-21-retomar-partida/pesquisa.md
---

# Retomar partida (v4, Etapa 2)

## 1. Objetivo

Permitir que quem joga saia de uma partida em andamento (voltando ao Hub ou fechando o app) e continue de onde parou ao reabrir o jogo. A infraestrutura centralizada (`PartidaRepositorio` + chaves `partida.*` com `"versao": 1`) também deixa os 5 jogos novos da Etapa 4 prontos para nascer com retomada.

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Os 5 jogos **Desliza Números, 2048, Sudoku, Blocos e Liga Cores** retomam a partida de onde pararam ao voltar ao Hub ou fechar e reabrir o app | teste de repositório + manual (fechar/reabrir app) |
| R-02 | Cada jogada concluída salva o estado atualizado da partida; encerrar (vitória/fim de jogo), reiniciar ou trocar tamanho/dificuldade remove ou substitui a partida salva | teste de repositório + manual |
| R-03 | JSON corrompido, incompleto, com `versao` diferente de `1` ou valores fora dos limites válidos cai silenciosamente em partida nova (sem travar nem lançar exceção) | teste unitário de `PartidaRepositorio` e `LeitorJson` |
| R-04 | **Desliza Números:** restaura `qtLado`, `listaPeca`, `qtMovimento`, `qtSegundo` e `iniciado`; o cronômetro volta **congelado** em `qtSegundo` e só retoma a contagem no próximo movimento (repondo `_dtInicio = DateTime.now().subtract(Duration(seconds: qtSegundo))`) | teste + manual |
| R-05 | **2048:** restaura `listaPeca`, `vlPontuacao`, `vlMaiorPeca`, `venceu` e `continuandoAposVitoria` (se `venceu` já estava `true`, retoma com `continuandoAposVitoria: true` e `dialogoVitoriaPendente: false` para não travar a tela) | teste + manual |
| R-06 | **Sudoku:** restaura `dificuldade`, `listaDada` e `listaAtual`, recalcula `listaConflito` via `SudokuRegras.listarIndicesConflito` e **não dispara** `Isolate.run` de geração ao abrir com partida salva | teste + manual |
| R-07 | **Blocos:** restaura `listaCelula`, `listaPeca` (com `listaPosicao`, `cdCor`, `qtAltura`, `qtLargura`), `vlPontuacao` e `novoRecorde`; durante a animação de limpeza (`280 ms + 240 ms`), grava sempre `resultado.listaCelula` (pós-limpeza), nunca o tabuleiro intermediário | teste + manual |
| R-08 | **Liga Cores:** restaura `nrNivel`, `qtLado` (validado contra `LigaCoresRegras.gerarNivel(nrNivel)`) e `mapaCaminho`; regenera `mapaPonta` e recalcula `qtParLigado`, `vlPercentualPreenchido` e `todosLigados` | teste + manual |
| R-09 | No Hub, jogos com partida salva exibem o selo **`CONTINUAR`** no canto superior direito do cartão (posição do selo `EM BREVE`, tokens de `CoresJogo` nos modos claro e escuro), mantendo o recorde na linha de baixo | manual (claro e escuro) |
| R-10 | O selo `CONTINUAR` atualiza imediatamente ao voltar de uma partida para o Hub (sem precisar reiniciar o app) | manual |
| R-11 | Nenhuma mudança de formato nas chaves existentes (`recorde.*`, `ajustes`, `sequencia_dia`, `versao_dados`); zero acesso à rede; `SharedPreferences` continua isolado em `ArmazenamentoLocal` | checador + revisão |

## 3. Fora de escopo

- **Jogo da Velha, Memória, Cobrinha e Quebra-Tijolos** — partidas curtas ou em tempo real.
- **Tubos de Cor** — deixado fora conforme seleção em A1 (se desejar incluir, basta aprovar com essa observação; o esquema inclui histórico com teto de 50).
- Desfazer/refazer novo nos jogos que não tinham.
- Múltiplos slots de save por jogo (é sempre uma partida em andamento por jogo).
- Sincronização na nuvem (app segue 100% offline).

## 4. Decisões

- **Gravação a cada jogada concluída** — JSON pequeno (< 2 KB por jogo), protege contra o Android encerrar o processo em segundo plano sem disparar callback de ciclo de vida. Descartado: gravar só em `AppLifecycleState.paused`.
- **Selo `CONTINUAR` no canto superior direito do `CartaoJogoWidget`** — reaproveita o espaço e a linguagem do selo `EM BREVE` usando `cores.corMenta` / `cores.corCiano` (claro/escuro) com `cores.corTextoSobreDestaque` (ou `cores.corFundo` no escuro para alto contraste), sem criar cor nova em `CoresJogo`. Descartado: substituir o texto do recorde.
- **Sem gravação quando não houve jogada efetiva** — abrir um jogo e voltar sem mexer não cria partida salva nem acende `CONTINUAR` (ex.: Desliza com `qtMovimento == 0`, 2048 recém-criado sem movimento, Sudoku sem célula alterada, Blocos sem peça encaixada, Liga Cores sem caminho desenhado).
- **Regras puras de validação/conversão no repositório/regras, sem Flutter** — `PartidaRepositorio` só serializa/desserializa usando `LeitorJson` (Z5) e valida dimensões básicas; a `Notifier` valida coerência com as regras do jogo (ex.: `qtLado` do nível).
- **Atualização do Hub por `nrVersaoRecorde` + `partida.salva` consultado via `PartidaRepositorio`** — ao retornar de `context.push(...)` em `HubPage._abrirJogo`, chama `ref.read(hubProvider.notifier).recarregarRecordes()` (mesmo gatilho já existente no `HubEstado`), mantendo `Z8` (sem `if (id == ...)` fora do catálogo).
- **Sem interface genérica forçada** — cada um dos 5 jogos tem sua própria classe de dados tipada (`PartidaDesliza`, `Partida2048`, `PartidaSudoku`, `PartidaBlocos`, `PartidaLigaCores`) no `PartidaRepositorio`, seguindo exatamente o padrão de `RecordeRepositorio` (simples, explícito, fácil de testar).

## 5. Persistência

Novas chaves em `lib/core/persistencia/chaves.dart` (todas incluídas em `Chaves.listarTodasPermitidas()`). Nenhuma chave existente muda.

```jsonc
// "partida.desliza_numeros"
{
  "versao": 1,
  "qt_lado": 4,
  "lista_peca": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 0, 15],
  "qt_movimento": 12,
  "qt_segundo": 34
}

// "partida.2048"
{
  "versao": 1,
  "lista_peca": [2, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  "vl_pontuacao": 128,
  "vl_maior_peca": 32,
  "venceu": false
}

// "partida.sudoku"
{
  "versao": 1,
  "ds_dificuldade": "facil",   // "facil" | "medio" | "dificil"
  "lista_dada": [5, 3, 0, ...],   // 81 inteiros (0..9)
  "lista_atual": [5, 3, 4, ...]   // 81 inteiros (0..9)
}

// "partida.blocos"
{
  "versao": 1,
  "lista_celula": [-1, 1, -1, ...], // 64 inteiros (-1 = vazio, 0..5 = cor)
  "lista_peca": [                 // sempre 3 posições; null = já colocada
    {
      "cd_cor": 2,
      "qt_altura": 2,
      "qt_largura": 2,
      "lista_posicao": [{ "nr_linha": 0, "nr_coluna": 0 }, { "nr_linha": 0, "nr_coluna": 1 }]
    },
    null,
    null
  ],
  "vl_pontuacao": 45,
  "novo_recorde": false
}

// "partida.liga_cores"
{
  "versao": 1,
  "nr_nivel": 3,
  "qt_lado": 5,
  "mapa_caminho": {
    "0": [0, 1, 6],
    "1": [4, 9]
  }
}
```

### APIs novas na camada de persistência

- `ArmazenamentoLocal.apagar(String dsChave)` (`Future<void>`).
- `LeitorJson.lerListaInt(Map<String, dynamic> mapa, String dsChave)` (`List<int>` — vazio se inválido/não lista/item não numérico).
- `LeitorJson.lerListaMapaOuNulo(Map<String, dynamic> mapa, String dsChave)` (`List<Map<String, dynamic>?>`).
- `LeitorJson.lerMapaListaInt(Map<String, dynamic> mapa, String dsChave)` (`Map<int, List<int>>`).
- `PartidaRepositorio`:
  - `lerPartidaDesliza()`, `salvarPartidaDesliza(PartidaDesliza)`, `apagarPartidaDesliza()`
  - `lerPartida2048()`, `salvarPartida2048(Partida2048)`, `apagarPartida2048()`
  - `lerPartidaSudoku()`, `salvarPartidaSudoku(PartidaSudoku)`, `apagarPartidaSudoku()`
  - `lerPartidaBlocos()`, `salvarPartidaBlocos(PartidaBlocos)`, `apagarPartidaBlocos()`
  - `lerPartidaLigaCores()`, `salvarPartidaLigaCores(PartidaLigaCores)`, `apagarPartidaLigaCores()`
  - `verificarPartidaSalva(String dsChavePartida)` (`bool`)

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/persistencia/chaves.dart` | editar | adicionar 5 constantes `partida*` e incluí-las em `listarTodasPermitidas()` | `recorde*` existentes |
| `lib/core/persistencia/armazenamento_local.dart` | editar | adicionar `apagar(String dsChave)` | `salvarTexto` |
| `lib/core/persistencia/leitor_json.dart` | editar | adicionar `lerListaInt`, `lerListaMapaOuNulo`, `lerMapaListaInt` | `lerMapa` |
| `lib/core/persistencia/partida_repositorio.dart` | criar | 5 classes `Partida*`, `PartidaRepositorio` e `partidaRepositorioProvider` | `recorde_repositorio.dart` |
| `lib/jogos/desliza_numeros/desliza_numeros_notifier.dart` | editar | restaurar no `build()`, salvar após movimento, remover ao vencer/reiniciar/trocar tamanho; cronômetro congelado (R-04) | — |
| `lib/jogos/jogo_2048/jogo_2048_notifier.dart` | editar | restaurar no `build()`, salvar após movimento válido, remover ao `fimDeJogo`/reiniciar (R-05) | — |
| `lib/jogos/sudoku/sudoku_notifier.dart` | editar | restaurar no `build()` pulando `Isolate.run`, salvar após preenchimento, remover ao vencer/reiniciar/trocar dificuldade (R-06) | — |
| `lib/jogos/blocos/blocos_notifier.dart` | editar | restaurar no `build()`, salvar sempre `resultado.listaCelula` (pós-limpeza), remover ao `fimDeJogo`/reiniciar (R-07) | — |
| `lib/jogos/liga_cores/liga_cores_notifier.dart` | editar | restaurar no `build()`, salvar ao finalizar traço (se não resolvido), remover ao resolver/reiniciar/avançar nível (R-08) | — |
| `lib/catalogo/jogo_info.dart` | editar | adicionar campo opcional `dsChavePartida` (String?) | `idJogo` |
| `lib/catalogo/catalogo_jogos.dart` | editar | preencher `dsChavePartida` nos 5 jogos retomáveis (Z8) | entradas existentes |
| `lib/hub/widgets/cartao_jogo_widget.dart` | editar | adicionar `possuiPartidaSalva` e renderizar selo `CONTINUAR` nos dois temas (R-09) | selo `EM BREVE` |
| `lib/hub/hub_page.dart` | editar | passar `possuiPartidaSalva` via `PartidaRepositorio`; chamar `recarregarRecordes()` após `await context.push(...)` (R-10) | `formatarRecorde` |
| `test/core/persistencia/leitor_json_test.dart` | editar | testes dos 3 novos helpers | testes existentes |
| `test/core/persistencia/partida_repositorio_test.dart` | criar | testes de ida e volta, remoção, JSON corrompido e versão incompatível dos 5 jogos (R-01, R-03) | `recorde_repositorio_test.dart` |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z8.

## 7. Fases

### Fase 1 — Base de persistência e repositório
- Entrega: `ArmazenamentoLocal.apagar`, novos helpers de `LeitorJson`, 5 chaves em `Chaves`, `PartidaRepositorio` completo e coberto por testes unitários.
- Arquivos: `chaves.dart`, `armazenamento_local.dart`, `leitor_json.dart`, `partida_repositorio.dart`, `leitor_json_test.dart`, `partida_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test` (R-03)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — Integração nos 5 jogos
- Entrega: Desliza Números, 2048, Sudoku, Blocos e Liga Cores salvam a cada jogada, restauram ao abrir e limpam ao concluir/reiniciar.
- Arquivos: os 5 `*_notifier.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test` (todos os testes verdes)
- Teste manual (o dono marca):
  - [ ] Desliza Números: mover peças, sair e reabrir — tabuleiro, movimentos e tempo congelado voltam iguais; próximo movimento retoma o cronômetro — R-04
  - [ ] 2048: jogar, fechar o app e reabrir — tabuleiro e pontos voltam; vencer (2048), sair e reabrir volta em modo continuar — R-05
  - [ ] Sudoku: preencher casas (incluindo conflito), fechar e reabrir — volta instantâneo sem tela de gerando e mantém conflito — R-06
  - [ ] Blocos: encaixar peças (testar também sair logo após limpar linha), fechar e reabrir — tabuleiro pós-limpeza, peças e pontos voltam — R-07
  - [ ] Liga Cores: desenhar caminhos parciais, sair e reabrir — caminhos e percentual voltam — R-08

### Fase 3 — Selo `CONTINUAR` no Hub e atualização ao voltar
- Entrega: cartão do Hub exibe `CONTINUAR` nos dois temas para jogos com partida salva e atualiza ao voltar da partida.
- Arquivos: `jogo_info.dart`, `catalogo_jogos.dart`, `cartao_jogo_widget.dart`, `hub_page.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test`
- Teste manual (o dono marca):
  - [ ] fazer uma jogada em um dos 5 jogos, voltar ao Hub e ver o selo `CONTINUAR` aparecer imediatamente (claro e escuro) — R-09, R-10
  - [ ] reiniciar ou finalizar a partida, voltar ao Hub e confirmar que o selo desaparece — R-02, R-10
  - [ ] fechar e reabrir o app em modo avião — selo continua lá e o jogo retoma — R-01, R-11

## 8. Bloqueios externos

- Nenhum.

## 9. Riscos

- **Gravação no meio da animação de limpeza do Blocos** → salvar `resultado.listaCelula` antes dos `Future.delayed`; se o jogador fechar durante os 520 ms, reabre no estado limpo já pontuado.
- **Partida salva inválida (ex.: nível alterado em versão futura do gerador de Liga Cores ou tabuleiro errado no Desliza)** → validar comprimentos (`qtLado * qtLado`, `81`, `64`, `16`) e `qtLado` gerado; qualquer divergência descarta a chave e abre partida nova.
- **Reconstrução do `HubPage` sem atualizar o selo** → `await context.push(...)` em `HubPage._abrirJogo` chama `recarregarRecordes()` (que incrementa `nrVersaoRecorde`, já observado por `ref.watch(hubProvider)`).
