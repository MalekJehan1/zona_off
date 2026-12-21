---
tipo: pesquisa
data: 2026-12-20
---

# Pesquisa — Blocos (v2, jogo 2/3)

## Pedido

Implementar o segundo jogo da v2 na ordem definida na spec da v1 (§10): **Blocos** (após Tubos de Cor e antes de Liga Cores). O jogo já consta no catálogo como "Em breve" (`idJogo: 'blocos'`).

## O que já existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart`)**: entrada `blocos` já cadastrada com `nmJogo: 'Blocos'`, `dsResumo: 'Encaixe peças para limpar linhas'`, `dsEmoji: '🧱'`, `categoria: CategoriaJogo.logica`, `disponivel: false`.
- **Roteamento (`lib/core/rotas/rotas.dart`)**: rota dinâmica `/jogo/:id` abre o jogo automaticamente ao marcar `disponivel: true`. Sem alteração.
- **Tela de Recordes (`lib/recordes/recordes_page.dart`)** e **Tela Inicial (`lib/hub/hub_page.dart`)**: leem `listarJogosDisponiveis()` e `listaJogo` automaticamente. Sem alteração.
- **Componentes prontos (`lib/core/componentes/`)**:
  - `cabecalho_jogo.dart` (voltar + título + `PilulaInfo` de pontuação)
  - `pilula_info.dart` (pontuação e recorde)
  - `cartao_tabuleiro.dart` (grade 8×8)
  - `botao_jogo.dart` (botão "Novo jogo")
  - `dialogo_resultado.dart` (fim de jogo sem espaço)
- **Feedback (`lib/core/feedback/vibracao.dart`)**: `vibrarLeve()` e `vibrarSucesso()`.
- **Sequência de dias (`lib/hub/hub_notifier.dart`)**: `registrarPartidaJogada()`.
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart`, `recorde_repositorio.dart`, `armazenamento_local.dart`, `leitor_json.dart`.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: já oferece `buscarCorCelulaVazia()`, `corSol`, `corSolEscuro`, `corLima`, `corLinha`, `corArteFundoEscuro`, mas **não possui** as cores do cartão `blocos` nem a paleta das 6 cores de blocos.

## Regra/mecânica na prévia e lacunas

Extraído de `docs/previas/estilo-brinquedo-claro.html` e `docs/previas/estilo-neon-escuro.html` (`v-blocks`, `bkNew`/`bkDeal`/`bkFits`/`bkHover`/`bkPlace`):

- **Mecânica validada na prévia**:
  - Tabuleiro quadrado **8×8** (64 células).
  - **14 formatos** de peça (`BK_SHAPES`): 1×1, 1×2, 2×1, 1×3, 3×1, 1×4, 4×1, quadrado 2×2, quadrado 3×3, L pequeno (2×2), L invertido pequeno (2×2), L médio (3×2), T pequeno (2×3), Z pequeno (2×3).
  - Bandeja sempre entrega **3 peças**; nova rodada de 3 peças só sai quando as 3 anteriores forem usadas.
  - **Pontuação**: `+qtCelula` ao encaixar uma peça; ao limpar linhas e/ou colunas completas simultaneamente, `+ qtLinhaLimpa * qtLinhaLimpa * 10` (combo quadrático).
  - **Fim de jogo**: quando nenhuma peça restante na bandeja cabe em nenhuma posição do tabuleiro 8×8.
  - **Paleta da prévia (`BK_COLS`)**: 6 cores (`#FFB36B`, `#FF7A59`, `#5CD3FF`, `#3DDC97`, `#B45CFF`, `#FFD24D`).
  - **Gradiente do cartão claro**: `#C7B8FF` → `#9D85FF`. No escuro: padrão radial dos demais cartões (`#8CA855FF` → `#100D26`).
  - **Miniatura na prévia (`ART.blocks`)**: grade 4×4 com blocos coloridos e células vazias translúcidas.

- **Lacunas encontradas na prévia**:
  1. **Pré-visualização só funcionava com mouse (`onpointerenter`)**: no celular não há hover ao tocar. Precisamos de pré-visualização ao arrastar no tabuleiro (e/ou tocar e arrastar) além do encaixe por toque.
  2. **Nome divergente**: cabeçalho da prévia diz "Blocos de Madeira" enquanto o catálogo diz "Blocos". Usar **Blocos** para manter consistência com o app e os dois temas (claro Brinquedo e escuro Neon).
  3. **Sem modal de fim de jogo**: na prévia só mudava uma frase embaixo do tabuleiro; no app deve abrir `DialogoResultado` com pontuação e recorde.
  4. **Sem aviso claro de peça não caber na célula** ao tentar encaixar.
  5. **Possível mão inicial/rodada com múltiplos 3×3**: duas ou três peças 3×3 na mesma bandeja podem travar o jogo cedo demais por azar; limitar no máximo um quadrado 3×3 por bandeja deixa o jogo mais justo.

## Impacto em persistência

Chave nova em `lib/core/persistencia/chaves.dart` (incluída em `listarTodasPermitidas()`):

- `recorde.blocos`: `{ "vl_pontuacao": 0 }` (inteiro ≥ 0; mantém sempre a maior pontuação).

Sem migração de chaves existentes nem alteração de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores dos blocos e gradiente do cartão apenas em `lib/core/tema/cores_jogo.dart`.
- **Z2**: imports `package:zona_off/…`.
- **Z3**: chave `recorde.blocos` em `chaves.dart`, lida/gravada apenas por `RecordeRepositorio`.
- **Z5**: leitura JSON com `LeitorJson.lerInt`.
- **Z6**: `blocos_regras.dart` em Dart puro (sem Flutter/Riverpod) e com testes unitários.
- **Z7**: 100% offline.
- **Z8**: jogo isolado em `lib/jogos/blocos/` + entrada no catálogo.

## Exemplares a imitar

- Regras: `lib/jogos/desliza_numeros/desliza_numeros_regras.dart`
- Estado: `lib/jogos/desliza_numeros/desliza_numeros_estado.dart`
- Notifier: `lib/jogos/desliza_numeros/desliza_numeros_notifier.dart`
- Tela: `lib/jogos/desliza_numeros/desliza_numeros_page.dart`
- Widget de tabuleiro: `lib/jogos/desliza_numeros/widgets/tabuleiro_desliza_widget.dart`
- Miniatura: `lib/hub/miniaturas/miniatura_desliza_widget.dart`
- Repositório: `lib/core/persistencia/recorde_repositorio.dart`
- Teste de regras: `test/jogos/desliza_numeros_regras_test.dart`

## EM ABERTO

Nenhuma pergunta bloqueante. Decisão sugerida na spec para aprovação: interação combinando **toque para selecionar + toque/arraste no tabuleiro com pré-visualização da área de encaixe** (e bandeja com no máximo um bloco 3×3 por rodada).
