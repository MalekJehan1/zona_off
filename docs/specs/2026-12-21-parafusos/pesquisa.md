---
tipo: pesquisa
data: 2026-12-21
---

# Pesquisa — Parafusos (v4, Etapa 4.2)

## Pedido

Implementar o segundo jogo novo da v4 ([plano.md](file:///C:/Users/malek/zona_off/docs/specs/2026-12-21-plano-v4/plano.md)): **Parafusos** (`idJogo: 'parafusos'`), já listado no catálogo como "Em breve" (`lib/catalogo/catalogo_jogos.dart:245-257`). Segue o padrão da base v4: **sons** (`SomServico`) e suporte a **retomar partida** (`PartidaRepositorio`).

## O que existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart:245-257`)**: entrada `parafusos` já cadastrada (`nmJogo: 'Parafusos'`, `dsResumo: 'Solte as peças na ordem certa'`, `dsEmoji: '🔩'`, `categoria: CategoriaJogo.logica`, `disponivel: false`).
- **Roteamento (`lib/core/rotas/rotas.dart:91-104`)**: rota `/jogo/:id` abre o jogo automaticamente ao marcar `disponivel: true`. Sem alteração.
- **Hub, Recordes e selo `CONTINUAR`**: automáticos ao preencher `formatarRecorde` e `dsChavePartida: Chaves.partidaParafusos`.
- **Componentes (`lib/core/componentes/`)**: `cabecalho_jogo.dart`, `pilula_info.dart`, `cartao_tabuleiro.dart`, `botao_jogo.dart`, `dialogo_resultado.dart`.
- **Feedback e Áudio**: `lib/core/feedback/vibracao.dart` (`vibrarLeve`, `vibrarSucesso`) e `lib/core/som/som_servico.dart` (`toque`, `acerto` ao soltar placa, `erro` se bloqueado, `vitoria` ao soltar todas).
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart`, `recorde_repositorio.dart`, `partida_repositorio.dart`, `leitor_json.dart`.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: tokens de fundo, superfície, borda, tinta, `usaNeon`, `corTextoSobreDestaque`. Falta apenas `corCartaoParafusosInicio`, `corCartaoParafusosFim` e método de paleta das placas (`buscarCorPlacaParafuso(int cdCor)`).

## Regra/mecânica e lacunas

- **Prévias HTML (`docs/previas/estilo-brinquedo-claro.html:346`, `estilo-neon-escuro.html:402`)**: listam apenas `{ cat: 'Em breve', id: null, nm: 'Parafusos', ic: '🔩', bg: '#e1dcef', rec: SOON }`, sem código nem regra prévia.
- **Opções de mecânica (nome, arte e níveis próprios)**:
  - **Opção A (Recomendada) — Mover parafusos para furos livres até soltar placas em camadas** (estilo *porcas e parafusos* clássico em lógica pura):
    - Grade fixa de furos (ex.: 4×4 ou 5×4).
    - **Placas coloridas** empilhadas em camadas (`nrCamada`: base → topo), cada uma presa por parafusos em 2 ou 3 furos.
    - Um furo está **acessível** se nenhuma placa de camada superior o cobre (ou se for o furo livre do painel).
    - Tocar em um **parafuso acessível** o seleciona; tocar em um **furo vazio acessível** move o parafuso para lá.
    - Quando uma placa perde **todos** os seus parafusos, ela **cai e sai do tabuleiro** (som `acerto`), **revelando furos e parafusos** das camadas de baixo.
    - **Restrição que gera o quebra-cabeça**: quantidade limitada de furos livres iniciais (2–4) e ordem de camadas — é preciso soltar as placas na ordem certa.
    - **Vitória**: todas as placas soltas. 100% determinístico, sem sorte, fácil de validar solução por busca (BFS/DFS) em Dart puro.
  - **Opção B — Retirar parafusos por cor para caixas de destino**:
    - Tocar em parafuso acessível envia para uma bandeja/caixa da mesma cor; envolve gestão de bandeja de espera limitada e fila de cores (mais parecido com *match/sort* e com menos sensação de "montar/desmontar peças").
- **Lacunas comuns**:
  1. Gerador determinístico por `nrNivel` com garantia de solução (ou geração reversa colocando placas por camada e validando com resolvedor).
  2. Animação de queda da placa quando solta (sem depender de motor físico externo — `AnimatedPositioned` + `AnimatedOpacity` / `AnimatedRotation`).
  3. Botões `Desfazer` + `Reiniciar nível` (padrão `Tubos de Cor` / `Estacionamento`).
  4. Retomar partida (`partida.parafusos`) e recorde (`recorde.parafusos`).

## Impacto em persistência

Chaves novas em `lib/core/persistencia/chaves.dart` (incluídas em `listarTodasPermitidas()`):

- `recorde.parafusos`: `{ "qt_nivel_concluido": 0 }`.
- `partida.parafusos`: estado serializado com `"versao": 1`, `"nr_nivel"`, `"qt_movimento"`, conjunto de furos ocupados por parafusos e IDs das placas ainda ativas.

Sem migração de chaves existentes nem alteração de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores do cartão e das placas apenas em `lib/core/tema/cores_jogo.dart`.
- **Z2**: imports `package:zona_off/…`.
- **Z3**: chaves em `chaves.dart`, lidas/gravadas apenas pelos repositórios.
- **Z5**: JSON lido exclusivamente via `LeitorJson`.
- **Z6**: `parafusos_regras.dart` em Dart puro (sem Flutter/Riverpod) com testes unitários (incluindo garantia de solução).
- **Z7**: 100% offline.
- **Z8**: código isolado em `lib/jogos/parafusos/` + entrada no catálogo.

## Exemplares a imitar

- Regras e gerador: `lib/jogos/estacionamento/estacionamento_regras.dart`
- Estado: `lib/jogos/estacionamento/estacionamento_estado.dart`
- Notifier (com `SomServico` + `PartidaRepositorio`): `lib/jogos/estacionamento/estacionamento_notifier.dart`
- Tela: `lib/jogos/estacionamento/estacionamento_page.dart`
- Miniatura: `lib/hub/miniaturas/miniatura_estacionamento_widget.dart`
- Repositórios: `lib/core/persistencia/recorde_repositorio.dart` e `lib/core/persistencia/partida_repositorio.dart`
- Teste de regras: `test/jogos/estacionamento_regras_test.dart`

## EM ABERTO

1. **Mecânica principal:** Opção A (mover parafusos entre furos livres para derrubar placas em camadas) ou Opção B (retirar parafusos por cor para caixas)? *(recomendado: **Opção A**)*
2. **Retomar partida (`partida.parafusos`) + `Desfazer` + `Reiniciar nível`?** *(recomendado: **sim**, mesmo padrão de Estacionamento)*
3. **Sons:** `toque` ao selecionar/mover parafuso, `acerto` ao soltar placa, `erro` ao tentar usar parafuso/furo bloqueado, `vitoria` ao soltar todas as placas? *(recomendado: **sim**)*
