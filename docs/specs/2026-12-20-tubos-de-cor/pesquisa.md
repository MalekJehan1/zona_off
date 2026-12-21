---
tipo: pesquisa
data: 2026-12-20
---

# Pesquisa — Tubos de Cor (v2, jogo 1/3)

## Pedido

Implementar o primeiro jogo da v2 na ordem definida na spec da v1 (§10): **Tubos de Cor** (antes de Blocos e Liga Cores). O jogo já consta no catálogo como "Em breve" (`idJogo: 'tubos_de_cor'`).

## O que já existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart:123-132`)**: entrada `tubos_de_cor` já cadastrada com `nmJogo: 'Tubos de Cor'`, `dsResumo: 'Separe as cores em cada tubo'`, `dsEmoji: '🧪'`, `categoria: CategoriaJogo.logica`, `disponivel: false`.
- **Roteamento (`lib/core/rotas/rotas.dart:91-103`)**: rota dinâmica `/jogo/:id` lê `buscarJogoPorId(idJogo)` e abre `construtorPagina` automaticamente quando `disponivel == true`. Não precisa alterar rotas.
- **Tela de Recordes (`lib/recordes/recordes_page.dart:54-69`)**: percorre `listarJogosDisponiveis()` e chama `jogo.formatarRecorde(repositorio)`. Não precisa alterar `recordes_page.dart`.
- **Tela Inicial (`lib/hub/hub_page.dart:61-65`)**: passa a incluir Tubos de Cor automaticamente na grade, no filtro "Lógica" e no Desafio do Dia ao marcar `disponivel: true`.
- **Componentes prontos (`lib/core/componentes/`)**:
  - `cabecalho_jogo.dart` (voltar + título + `PilulaInfo` do nível à direita)
  - `pilula_info.dart` (contador de movimentos e nível)
  - `cartao_tabuleiro.dart` (container dos tubos com borda/sombra do tema)
  - `botao_jogo.dart` (botões "Desfazer" secundário e "Reiniciar" primário)
  - `dialogo_resultado.dart` (vitória com botão "Próximo nível" e "Voltar")
- **Feedback (`lib/core/feedback/vibracao.dart`)**: `vibrarLeve()` e `vibrarSucesso()` respeitando ajustes.
- **Sequência de dias (`lib/hub/hub_notifier.dart`)**: `registrarPartidaJogada()`.
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart` (`listarTodasPermitidas()`), `recorde_repositorio.dart`, `armazenamento_local.dart` e `leitor_json.dart`.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: já possui tokens base (`corSol`, `corSolEscuro`, `corCiano`, `corLima`, `corLinha`, `corArteFundoEscuro`, `corTextoSobreDestaque`), mas **não possui** as cores do cartão `tubos_de_cor` nem a paleta de líquidos dos tubos.

## Regra/mecânica na prévia e lacunas

Extraído de `docs/previas/estilo-brinquedo-claro.html` e `docs/previas/estilo-neon-escuro.html` (`v-water`, `wtNew`/`wtDraw`/`wtTap`/`wtUndo`):

- **Mecânica validada na prévia**:
  - Capacidade fixa de **4 segmentos por tubo**.
  - Quantidade de cores cresce com o nível: `min(3 + nrNivel - 1, 7)` (nível 1 = 3 cores, nível 2 = 4, nível 3 = 5, nível 4 = 6, nível 5+ = 7).
  - Sempre **2 tubos vazios** extras.
  - Nenhum tubo começa já resolvido (4 segmentos iguais).
  - Tocar em tubo não vazio seleciona (eleva o tubo). Tocar no mesmo tubo desseleciona.
  - Despejo válido quando o destino tem espaço (`length < 4`) e está vazio ou com a mesma cor no topo; move **todos** os segmentos contíguos daquela cor que couberem no destino.
  - Desfazer (`wtUndo`) restaura o estado anterior da pilha de histórico.
  - Vitória quando todo tubo está vazio ou cheio (4 segmentos) com uma única cor.
  - Paleta da prévia (`WT_COLORS`): 7 cores distintas (`#FF5F6B`, `#5CD3FF`, `#3DDC97`, `#FFD24D`, `#B45CFF`, `#FF9A4D`, `#FF6BD6`).
  - Gradiente do cartão claro na prévia: `#9FDCFF` → `#5FBFFF`. No escuro: mesmo padrão radial dos demais cartões (`#8CA855FF` → `#100D26`).
  - Miniatura na prévia (`.mtube`): 3 tubos pequenos com segmentos coloridos (borda branca no claro, borda ciano no escuro).

- **Lacunas encontradas na prévia**:
  1. **Sem garantia de solução**: embaralhamento aleatório puro pode gerar configurações insolúveis.
  2. **Sem determinismo por nível**: `Reiniciar` na prévia gerava outro tabuleiro aleatório em vez de resetar o nível atual.
  3. **Sem detecção de travamento**: se não restam jogadas úteis, o jogador fica sem aviso para desfazer ou reiniciar.
  4. **Sem contador de movimentos** na partida.
  5. **Troca de seleção desconfortável**: tocar em um tubo destino inválido desselecionava tudo em vez de trocar a seleção para o tubo tocado.

## Impacto em persistência

Chave nova em `lib/core/persistencia/chaves.dart` (e incluída em `listarTodasPermitidas()`):

- `recorde.tubos_de_cor`: `{ "qt_nivel_concluido": 0 }` (inteiro ≥ 0; o nível atual a jogar é `qt_nivel_concluido + 1`).

Não há migração de chaves existentes nem mudança de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores dos líquidos, bordas dos tubos e gradiente do cartão ficam exclusivamente em `lib/core/tema/cores_jogo.dart`.
- **Z2**: todos os imports com `package:zona_off/…`.
- **Z3**: chave `recorde.tubos_de_cor` em `chaves.dart`, lida/gravada apenas por `RecordeRepositorio` via `ArmazenamentoLocal`.
- **Z5**: leitura JSON com `LeitorJson.lerInt`.
- **Z6**: `tubos_de_cor_regras.dart` e `tubos_de_cor_gerador.dart` (se separado) em Dart puro, sem Flutter/Riverpod, com testes unitários.
- **Z7**: 100% offline.
- **Z8**: jogo isolado em `lib/jogos/tubos_de_cor/` + entrada no catálogo; nenhum `if (id == 'tubos_de_cor')` fora do catálogo.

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

Nenhuma pergunta bloqueante. Decisões sugeridas na spec para aprovação: gerador determinístico com solver DFS limitado garantindo solução, troca de seleção ao tocar em tubo inválido não vazio, detecção de travamento sem modal bloqueante, e persistência apenas de `qt_nivel_concluido`.
