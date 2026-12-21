---
tipo: pesquisa
data: 2026-12-21
---

# Pesquisa — Estacionamento (v4, Etapa 4.1)

## Pedido

Implementar o primeiro jogo novo da v4 ([plano.md](file:///C:/Users/malek/zona_off/docs/specs/2026-12-21-plano-v4/plano.md)): **Estacionamento** (`idJogo: 'estacionamento'`), já listado no catálogo como "Em breve". Como é o primeiro jogo de tabuleiro criado depois da base v4, já nasce com **sons** (`SomServico`) e suporte opcional/decidível a **retomar partida** (`PartidaRepositorio`).

## O que existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart:223-235`)**: entrada `estacionamento` já cadastrada (`nmJogo: 'Estacionamento'`, `dsResumo: 'Libere a saída no trânsito'`, `dsEmoji: '🚗'`, `categoria: CategoriaJogo.logica`, `disponivel: false`).
- **Roteamento (`lib/core/rotas/rotas.dart:91-104`)**: rota dinâmica `/jogo/:id` abre o jogo automaticamente ao marcar `disponivel: true` e preencher `construtorPagina`. Sem alteração.
- **Hub e Recordes (`lib/recordes/recordes_page.dart:72-95`)**: leem `listarJogosDisponiveis()` e `formatarRecorde(repositorio)` automaticamente. Sem alteração.
- **Selo `CONTINUAR` no Hub (`lib/catalogo/catalogo_jogos.dart:118`)**: basta informar `dsChavePartida: Chaves.partidaEstacionamento` caso o jogo salve/retome partida.
- **Componentes (`lib/core/componentes/`)**: `cabecalho_jogo.dart`, `pilula_info.dart`, `cartao_tabuleiro.dart`, `botao_jogo.dart`, `dialogo_resultado.dart`.
- **Feedback e Áudio**:
  - `lib/core/feedback/vibracao.dart`: `vibrarLeve()` e `vibrarSucesso()`.
  - `lib/core/som/som_servico.dart`: `tocarToque()` e `tocarVitoria()` (já ligados ao ajuste **Sons**).
- **Sequência de dias (`lib/hub/hub_notifier.dart`)**: `registrarPartidaJogada()`.
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart`, `recorde_repositorio.dart`, `partida_repositorio.dart`, `leitor_json.dart`.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: oferece tokens de superfície, borda, tinta, `usaNeon`, `corCoral` (ótimo para o carro principal), `corArteFundoEscuro`, `buscarCorCelulaVazia()`, mas **não possui** as cores do cartão `estacionamento` (`corCartaoEstacionamentoInicio`, `corCartaoEstacionamentoFim`) nem método de paleta para os demais carros (`buscarCorCarroEstacionamento(int cdCor)`).

## Regra/mecânica e lacunas

- **Prévias HTML (`docs/previas/estilo-brinquedo-claro.html:345`, `estilo-neon-escuro.html:401`)**: listam apenas `{ cat: 'Em breve', id: null, nm: 'Estacionamento', ic: '🚗', bg: '#ffe1a8', rec: SOON }`, sem código nem regra prévia.
- **Mecânica clássica do gênero (nome, arte e níveis 100% próprios)**:
  - Grade **6×6**, com portão de **saída na borda direita da linha 2** (0-indexada).
  - **Carro principal** horizontal de comprimento 2, fixo na linha 2, em cor de destaque (coral/magenta).
  - **Outros veículos**: horizontais ou verticais, comprimento **2** (carro) ou **3** (caminhão/van).
  - **Movimento**: arrastar um veículo desliza-o apenas ao longo do seu eixo, respeitando as bordas da grade e bloqueio por outros veículos.
  - **Vitória**: carro principal alcança a saída (borda direita da linha 2, ou seja, `nrColuna == 4` com comprimento 2).
- **Lacunas a definir na spec**:
  1. **Gerador de níveis com garantia de solução (BFS)**: progressão determinística por `nrNivel`, sem repetir fases banais e sem travar a UI (rodando em Dart puro com limite de estados, ou com `Isolate` se o BFS ficar mais pesado em níveis difíceis).
  2. **Contagem e meta de movimentos**: exibir `Movimentos` e opcionalmente a **meta mínima** calculada pelo BFS (`Meta: N`).
  3. **Desfazer (`Desfazer`)**: muito útil nesse tipo de quebra-cabeça (padrão já existente em `Tubos de Cor`).
  4. **Animação de saída**: ao liberar o caminho, deslizar o carro principal para fora do portão antes de abrir o `DialogoResultado`.
  5. **Retomar partida**: definir se já nasce com `Chaves.partidaEstacionamento` em `PartidaRepositorio` (conforme meta da v4 para jogos de tabuleiro).

## Impacto em persistência

Chaves novas em `lib/core/persistencia/chaves.dart` (incluídas em `listarTodasPermitidas()`):

- `recorde.estacionamento`: `{ "qt_nivel_concluido": 0 }` (padrão `RecordeTubosDeCor` / `RecordeLigaCores`).
- `partida.estacionamento` *(se aprovado retomar partida)*: estado serializado com `"versao": 1`, `"nr_nivel"`, `"qt_movimento"` e posições dos veículos.

Sem migração de chaves existentes nem alteração de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores do cartão e dos carros exclusivamente em `lib/core/tema/cores_jogo.dart`.
- **Z2**: imports `package:zona_off/…`.
- **Z3**: chaves em `chaves.dart`, lidas/gravadas apenas pelos repositórios.
- **Z5**: JSON lido exclusivamente via `LeitorJson`.
- **Z6**: `estacionamento_regras.dart` em Dart puro (sem Flutter/Riverpod) com testes unitários cobrindo movimento, colisão, vitória, gerador e garantia de solução BFS.
- **Z7**: 100% offline.
- **Z8**: código isolado em `lib/jogos/estacionamento/` + entrada no catálogo.

## Exemplares a imitar

- Regras e gerador BFS: `lib/jogos/tubos_de_cor/tubos_de_cor_regras.dart`
- Estado: `lib/jogos/liga_cores/liga_cores_estado.dart`
- Notifier (com `SomServico` + `PartidaRepositorio`): `lib/jogos/liga_cores/liga_cores_notifier.dart`
- Tela: `lib/jogos/tubos_de_cor/tubos_de_cor_page.dart`
- Widget de tabuleiro: `lib/jogos/liga_cores/widgets/tabuleiro_liga_cores_widget.dart`
- Miniatura: `lib/hub/miniaturas/miniatura_liga_cores_widget.dart`
- Repositórios: `lib/core/persistencia/recorde_repositorio.dart` e `lib/core/persistencia/partida_repositorio.dart`
- Teste de regras: `test/jogos/tubos_de_cor_regras_test.dart`

## EM ABERTO

1. **Retomar partida já no lançamento?** (recomendado: **sim**, seguindo o plano v4 "base primeiro").
2. **Meta de movimentos (BFS) visível no cabeçalho/pílula?** (recomendado: **sim**, mostra `Mov: X · Meta: Y` para incentivar otimização, mas qualquer quantidade de movimentos conclui o nível).
3. **Botão `Desfazer` + `Reiniciar nível`?** (recomendado: **sim**, igual a `Tubos de Cor`, com `tocarToque()` no áudio).
