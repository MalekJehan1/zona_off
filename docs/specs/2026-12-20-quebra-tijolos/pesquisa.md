---
tipo: pesquisa
data: 2026-12-20
---

# Pesquisa — Quebra-Tijolos (v3, jogo 2/2)

## Pedido

Implementar o segundo e último jogo da v3 na ordem definida na spec da v1 (§10): **Quebra-Tijolos** (após Cobrinha). O jogo já consta no catálogo como "Em breve" (`idJogo: 'quebra_tijolos'`).

## O que já existe e pode ser reaproveitado

- **Catálogo (`lib/catalogo/catalogo_jogos.dart`)**: entrada `quebra_tijolos` já cadastrada com `nmJogo: 'Quebra-Tijolos'`, `dsResumo: 'Rebata a bola e limpe a parede'`, `dsEmoji: '🏓'`, `categoria: CategoriaJogo.acao`, `disponivel: false`.
- **Roteamento (`lib/core/rotas/rotas.dart`)**: rota dinâmica `/jogo/:id` abre o jogo automaticamente ao marcar `disponivel: true`. Sem alteração.
- **Tela de Recordes (`lib/recordes/recordes_page.dart`)** e **Tela Inicial (`lib/hub/hub_page.dart`)**: leem `listarJogosDisponiveis()` e `listaJogo` automaticamente. Sem alteração.
- **Componentes prontos (`lib/core/componentes/`)**:
  - `cabecalho_jogo.dart` (voltar + título + `PilulaInfo` de pontuação)
  - `pilula_info.dart` (pontuação, vidas e fase/recorde)
  - `cartao_tabuleiro.dart` (área de jogo)
  - `botao_jogo.dart` ("Lançar" / "Pausar" / "Novo jogo")
  - `dialogo_resultado.dart` (fim de jogo / fase concluída)
- **Feedback (`lib/core/feedback/vibracao.dart`)**: `vibrarLeve()` e `vibrarSucesso()`.
- **Sequência de dias (`lib/hub/hub_notifier.dart`)**: `registrarPartidaJogada()`.
- **Persistência (`lib/core/persistencia/`)**: `chaves.dart`, `recorde_repositorio.dart`, `armazenamento_local.dart`, `leitor_json.dart`.
- **Tema (`lib/core/tema/cores_jogo.dart`)**: já oferece `corFundo`, `corSuperficie`, `corLinha`, `corCoral`, `corSol`, `corMenta`, `corCeu`, `corVioleta`, `corCiano`, `corMagenta`, `corLima`, `corTextoSobreDestaque`, `usaNeon`, mas **não possui** as cores do cartão `quebra_tijolos` nem a paleta de tijolos (`buscarCorTijolo(int nrResistenciaOuLinha)`).
- **Dependências (`pubspec.yaml`)**: atualmente só `flutter_riverpod`, `go_router`, `shared_preferences`. `flame` ainda não está instalado (`padrao.md` permite `flame` a partir da v3, se registrado na spec).

## Regra/mecânica na prévia e lacunas

As prévias (`docs/previas/estilo-brinquedo-claro.html` e `estilo-neon-escuro.html`) só listam o cartão `Quebra-Tijolos` como "Em breve" (fundo `#FFB3A8`, emoji `🏓`), **sem implementação de referência**.

Portanto, a mecânica segue o clássico do gênero (com arte e fases próprias):

- **Área lógica normalizada** (ex.: largura `1.0` × altura `1.25`, mantendo física independente da resolução do aparelho).
- **Raquete** horizontal controlada por arraste direto na área do jogo (ou setas do teclado).
- **Bola** rebate nas paredes esquerda, direita e topo, na raquete (ângulo varia conforme o ponto de impacto na raquete, evitando loop vertical infinito) e nos tijolos.
- **Tijolos em grade** (ex.: 6 colunas × 5 linhas iniciais, com resistência 1 ou 2 conforme a fase).
- **3 vidas** por partida; perder todas encerra o jogo.
- **Fases contínuas** geradas deterministicamente por `nrFase` (padrões geométricos simétricos: parede cheia, xadrez, pirâmide, arcos, bordas, alternando tijolos de resistência 1 e 2 e aumentando levemente a velocidade da bola até um teto justo).
- **Pontuação**: `+10` por tijolo destruído, `+5` ao danificar tijolo de resistência 2, `+50` bônus ao limpar a fase.

## Impacto em persistência

Chave nova em `lib/core/persistencia/chaves.dart` (incluída em `listarTodasPermitidas()`):

- `recorde.quebra_tijolos`: `{ "vl_pontuacao": 0 }` (inteiro ≥ 0; mantém sempre a maior pontuação).

Sem migração de chaves existentes nem alteração de `versao_dados`.

## Regras invioláveis tocadas

- **Z1**: cores dos tijolos, bola, raquete e gradiente do cartão apenas em `lib/core/tema/cores_jogo.dart`.
- **Z2**: imports `package:zona_off/…`.
- **Z3**: chave `recorde.quebra_tijolos` em `chaves.dart`, lida/gravada apenas por `RecordeRepositorio`.
- **Z4**: se adotar `flame`, atualizar `pubspec.yaml` explicitamente após aprovação.
- **Z5**: leitura JSON com `LeitorJson.lerInt`.
- **Z6**: `quebra_tijolos_regras.dart` em Dart puro (sem Flutter/Riverpod/Flame) e com testes unitários cobrindo física, ângulo da raquete, colisão de tijolo, perda de vida e geração de fases.
- **Z7**: 100% offline.
- **Z8**: jogo isolado em `lib/jogos/quebra_tijolos/` + entrada no catálogo.

## Exemplares a imitar

- Regras: `lib/jogos/cobrinha/cobrinha_regras.dart`
- Estado: `lib/jogos/cobrinha/cobrinha_estado.dart`
- Notifier: `lib/jogos/cobrinha/cobrinha_notifier.dart`
- Tela: `lib/jogos/cobrinha/cobrinha_page.dart`
- Widget de tabuleiro: `lib/jogos/cobrinha/widgets/tabuleiro_cobrinha_widget.dart`
- Miniatura: `lib/hub/miniaturas/miniatura_cobrinha_widget.dart`
- Repositório: `lib/core/persistencia/recorde_repositorio.dart`
- Teste de regras: `test/jogos/cobrinha_regras_test.dart`

## EM ABERTO

1. **Motor**: **Flutter puro (`Ticker` + `CustomPainter`)** (zero dependência nova, mais simples de testar e estilizar nos dois temas) ou adicionar **`flame`** ao `pubspec.yaml`?
