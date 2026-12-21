---
tipo: pesquisa
data: 2026-12-21
---

# Pesquisa — Pula-Degraus (v4, Etapa 4.5)

## Pedido

Implementar o quinto e último jogo novo da v4 (`docs/specs/2026-12-21-plano-v4/plano.md`): **Pula-Degraus** (`idJogo: 'pula_degraus'`), já listado no catálogo como "Em breve" (`lib/catalogo/catalogo_jogos.dart:322-333`). É um jogo de **Ação** vertical infinito em `flame`.

## O que existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart:322-333`)**: entrada `pula_degraus` já cadastrada (`nmJogo: 'Pula-Degraus'`, `dsResumo: 'Suba o máximo sem cair'`, `dsEmoji: '🦊'`, `categoria: CategoriaJogo.acao`, `disponivel: false`).
- **Roteamento (`lib/core/rotas/rotas.dart`)**: rota `/jogo/:id` abre o jogo automaticamente ao marcar `disponivel: true`. Sem alteração.
- **Hub e Recordes**: automáticos ao preencher `formatarRecorde`.
- **Exemplares `flame` (`lib/jogos/quebra_tijolos/` e `lib/jogos/labirinto_veloz/`)**:
  - `quebra_tijolos_regras.dart:68-80`: física normalizada em Dart puro (`vlLarguraArea = 1.0`, `vlDeltaTempoMaximo = 0.033`), sem import de Flutter/Flame.
  - `quebra_tijolos_jogo.dart`: `FlameGame with DragCallbacks`, atualização por `dt`, renderização em `Canvas` nos dois temas (`_cores.usaNeon`).
  - `quebra_tijolos_page.dart`: `ConsumerStatefulWidget` com `GameWidget`, `WidgetsBindingObserver` (pausa automática em background) e `Focus` (teclado).
- **Componentes (`lib/core/componentes/`)**: `cabecalho_jogo.dart`, `pilula_info.dart`, `cartao_tabuleiro.dart`, `botao_jogo.dart`, `dialogo_resultado.dart`.
- **Feedback e Áudio**: `lib/core/feedback/vibracao.dart` (`vibrarLeve`, `vibrarSucesso`) e `lib/core/som/som_servico.dart` (`toque`, `acerto`, `erro`, `derrota`).
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart`, `recorde_repositorio.dart`, `leitor_json.dart`.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: tokens de fundo, superfície, borda, tinta, `usaNeon`, `corMenta`, `corSol`, `corCoral`, `corCiano`, `corLima`, `corTextoSobreDestaque`. Falta apenas `corCartaoPulaDegrausInicio` e `corCartaoPulaDegrausFim`.

## Regra/mecânica e decisões fechadas (diálogo com o dono)

- **Prévias HTML (`docs/previas/estilo-brinquedo-claro.html:350`, `estilo-neon-escuro.html:406`)**: listam apenas `{ cat: 'Em breve', id: null, nm: 'Pula-Degraus', ic: '🦊', bg: '#7ee8c4', rec: SOON }`, sem código nem regra prévia.
- **Motor:** `flame` (`PulaDegrausJogo extends FlameGame with DragCallbacks`), seguindo o plano da v4 e `Quebra-Tijolos`.
- **Controle lateral:** arrastar o dedo no tabuleiro + setas do teclado (`Focus`).
- **Tipos de degrau (progressão por altura):** `fixo`, `movel` (oscila horizontalmente), `fragil` (quebra após 1 pulo válido) e `mola` (super pulo vertical).
- **Bordas laterais:** *wrap-around* (atravessar de um lado ao outro).
- **Persistência e sons:** apenas `recorde.pula_degraus` (`{ "vl_pontuacao": 0 }`), exibindo `Recorde: N pts` em Hub e Recordes; sons `toque` (pulo normal), `acerto` (mola), `erro` (degrau frágil quebrando) e `derrota` (queda).
- **Garantia de alcance:** gravidade `2.65` e impulso normal `-1.28` dão altura máxima `0.309`; espaçamento vertical máximo limitado a `0.195` (margem de segurança > 35%).

## Impacto em persistência

Chave nova em `lib/core/persistencia/chaves.dart` (incluída em `listarTodasPermitidas()`):

- `recorde.pula_degraus`: `{ "vl_pontuacao": 0 }`.

Sem `partida.pula_degraus`, sem migração de chaves existentes e sem alteração de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores do cartão, degraus e personagem apenas via `CoresJogo`.
- **Z2**: imports `package:zona_off/…`.
- **Z3**: chave `recorde.pula_degraus` em `chaves.dart`, acessada só por `RecordeRepositorio`.
- **Z5**: JSON lido exclusivamente via `LeitorJson`.
- **Z6**: `pula_degraus_regras.dart` em Dart puro (sem Flutter/Riverpod/Flame) com testes unitários.
- **Z7**: 100% offline.
- **Z8**: código isolado em `lib/jogos/pula_degraus/` + entrada no catálogo.

## Exemplares a imitar

- Física e geração em Dart puro: `lib/jogos/quebra_tijolos/quebra_tijolos_regras.dart`
- Jogo `flame`: `lib/jogos/quebra_tijolos/quebra_tijolos_jogo.dart` e `lib/jogos/labirinto_veloz/labirinto_veloz_jogo.dart`
- Estado, Notifier e Tela: `lib/jogos/quebra_tijolos/quebra_tijolos_estado.dart`, `quebra_tijolos_notifier.dart`, `quebra_tijolos_page.dart`
- Miniatura autocontida: `lib/hub/miniaturas/miniatura_labirinto_veloz_widget.dart`
- Repositório: `lib/core/persistencia/recorde_repositorio.dart`
- Teste de regras: `test/jogos/quebra_tijolos_regras_test.dart`

## EM ABERTO

Nenhuma — todas as decisões foram confirmadas pelo dono em diálogo.
