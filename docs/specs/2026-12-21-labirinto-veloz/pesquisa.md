---
tipo: pesquisa
data: 2026-12-21
---

# Pesquisa — Labirinto Veloz (v4, Etapa 4.4)

## Pedido

Implementar o quarto jogo novo da v4 (`docs/specs/2026-12-21-plano-v4/plano.md`): **Labirinto Veloz** (`idJogo: 'labirinto_veloz'`), já listado no catálogo como "Em breve" (`lib/catalogo/catalogo_jogos.dart:275-286`). É um jogo de **Ação** com gerador de labirinto e tempo limite.

## O que existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart:275-286`)**: entrada `labirinto_veloz` já cadastrada (`nmJogo: 'Labirinto Veloz'`, `dsResumo: 'Encontre a saída antes do tempo'`, `dsEmoji: '🌀'`, `categoria: CategoriaJogo.acao`, `disponivel: false`).
- **Roteamento (`lib/core/rotas/rotas.dart`)**: rota `/jogo/:id` abre o jogo automaticamente ao marcar `disponivel: true`. Sem alteração.
- **Hub e Recordes**: automáticos ao preencher `formatarRecorde`.
- **Componentes (`lib/core/componentes/`)**: `cabecalho_jogo.dart`, `pilula_info.dart`, `cartao_tabuleiro.dart`, `botao_jogo.dart`, `dialogo_resultado.dart`.
- **Controle direcional (`lib/jogos/cobrinha/widgets/controle_direcional_widget.dart:5-66`)**: D-pad pronto nos dois temas (claro e neon). Como **Labirinto Veloz** será o **segundo uso** de D-pad, extrair para `lib/core/componentes/controle_direcional.dart` antes de reutilizar cumpre **Z9**.
- **Ciclo de tempo e pausa (`lib/jogos/cobrinha/cobrinha_page.dart:28-69`, `cobrinha_notifier.dart:46-60`)**: padrão já testado com `ConsumerStatefulWidget`, `WidgetsBindingObserver` (pausa automática em background) e `Timer`.
- **Feedback e Áudio**: `lib/core/feedback/vibracao.dart` (`vibrarLeve`, `vibrarSucesso`) e `lib/core/som/som_servico.dart` (`toque`, `erro`, `vitoria`, `derrota`).
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart`, `recorde_repositorio.dart`, `leitor_json.dart`.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: tokens de fundo, superfície, borda, tinta, `usaNeon`, `corCoral`, `corMenta`, `corCiano`, `corTextoSobreDestaque`. Falta apenas `corCartaoLabirintoVelozInicio` e `corCartaoLabirintoVelozFim`.

## Regra/mecânica e lacunas

- **Prévias HTML (`docs/previas/estilo-brinquedo-claro.html:347`, `estilo-neon-escuro.html:403`)**: listam apenas `{ cat: 'Em breve', id: null, nm: 'Labirinto Veloz', ic: '🌀', bg: '#ffc2dd', rec: SOON }`, sem código nem regra prévia.
- **Decisão de motor:**
  - **Opção A (Recomendada) — Flutter puro (`CustomPaint` + `Timer` + `AnimatedPositioned`)**:
    - Mesmo padrão de `Cobrinha`. Como o movimento é em grade discreta, Flutter puro mantém todas as regras e o gerador 100% em Dart puro testável, sem overhead de engine externa.
  - **Opção B — `flame`**:
    - Melhor para física/colisão contínua (`Pula-Degraus`, Etapa 4.5); desnecessário para labirinto em grade.
- **Mecânica proposta (própria):**
  - Labirinto **perfeito** (exatamente 1 caminho entre duas células quaisquer) gerado de forma determinística por `nrNivel >= 1` via **DFS iterativo** (pilha explícita), com paredes armazenadas em máscara de bits (`cima = 1`, `direita = 2`, `baixo = 4`, `esquerda = 8`) por célula.
  - Início em `(0, 0)` e saída em `(qtLado - 1, qtLado - 1)` com verificação via BFS de distância mínima (`>= qtLado`).
  - **Deslize rápido em corredor (*auto-corridor*):** ao deslizar no tabuleiro ou tocar no D-pad em direção aberta, o jogador avança automaticamente até a próxima esquina, bifurcação, beco sem saída ou até a saída — ritmo ágil e agradável no celular.
  - **Rastro discreto:** células visitadas nesta tentativa ficam levemente marcadas para ajudar a orientação espacial.
  - **Tempo limite progressivo:**
    - Níveis 1–5: **7×7** · `25 s`
    - Níveis 6–15: **9×9** · `35 s`
    - Níveis 16–30: **11×11** · `45 s`
    - Níveis 31+: **13×13** · `55 s`
  - Cronômetro **só começa no primeiro movimento válido** e congela ao pausar ou ir para segundo plano.
  - **Sem retomar partida (`partida.*`)**: jogo de ação curto com cronômetro em tempo real (igual `Cobrinha` e `Quebra-Tijolos`).
- **Lacunas a fechar na spec:**
  1. Função pura para calcular o destino do deslize rápido em corredor e coletar células percorridas (para o rastro).
  2. Tratamento de pausa/retomada e fim de tempo sem vazamento de `Timer`.
  3. Extração de `ControleDirecional` para `lib/core/componentes/controle_direcional.dart` (Z9).

## Impacto em persistência

Chave nova em `lib/core/persistencia/chaves.dart` (incluída em `listarTodasPermitidas()`):

- `recorde.labirinto_veloz`: `{ "qt_nivel_concluido": 0 }`.

Sem `partida.labirinto_veloz`, sem migração de chaves existentes e sem alteração de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores do cartão e do labirinto apenas via `CoresJogo`.
- **Z2**: imports `package:zona_off/…`.
- **Z3**: chave `recorde.labirinto_veloz` em `chaves.dart`, acessada só por `RecordeRepositorio`.
- **Z5**: JSON lido exclusivamente via `LeitorJson`.
- **Z6**: `labirinto_veloz_regras.dart` em Dart puro (sem Flutter/Riverpod) com testes unitários (níveis 1 a 60).
- **Z7**: 100% offline.
- **Z8**: código isolado em `lib/jogos/labirinto_veloz/` + entrada no catálogo.
- **Z9**: `ControleDirecional` extraído para `lib/core/componentes/` antes do segundo uso (`Cobrinha` + `Labirinto Veloz`).

## Exemplares a imitar

- Ciclo de tempo/pausa e controles: `lib/jogos/cobrinha/cobrinha_page.dart`, `cobrinha_notifier.dart`, `cobrinha_estado.dart`
- Regras, gerador e BFS: `lib/jogos/estacionamento/estacionamento_regras.dart`
- Miniatura `CustomPaint`: `lib/hub/miniaturas/miniatura_hexagonos_widget.dart`
- Repositório: `lib/core/persistencia/recorde_repositorio.dart`
- Teste de regras: `test/jogos/cobrinha_regras_test.dart` / `test/jogos/estacionamento_regras_test.dart`

## EM ABERTO

1. **Motor:** Opção A (Flutter puro) ou Opção B (`flame`)? *(recomendado: **Opção A**)*
2. **Deslize rápido em corredor (*auto-corridor*)** com rastro discreto + cronômetro que só inicia no primeiro movimento? *(recomendado: **sim**)*
3. **Sem retomar partida**, apenas `recorde.labirinto_veloz` (`Nível N`)? *(recomendado: **sim**, igual `Cobrinha` e `Quebra-Tijolos`)*
4. **Sons:** `toque` (avançar pelo corredor), `erro` (bater em parede), `vitoria` (chegar à saída), `derrota` (tempo esgotado)? *(recomendado: **sim**)*
