---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-21
branch: main
commit_base: ae41565
pesquisa: docs/specs/2026-12-21-parafusos/pesquisa.md
---

# Parafusos (v4, Etapa 4.2)

## 1. Objetivo

Entregar o jogo **Parafusos** como o segundo jogo novo da v4, saindo de "Em breve" no catálogo. Quem joga move parafusos entre furos livres limitados para soltar placas coloridas empilhadas em camadas na ordem certa, revelando furos escondidos sob as barras sólidas, com níveis determinísticos garantidos por resolvedor em Dart puro, `Desfazer`, sons e retomada automática de partida nos temas claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Grade de furos **4×4** (níveis 1–10) e **5×4** (níveis 11+, 5 linhas × 4 colunas); placas em camadas (`nrCamada`: 0..2), cada uma com `listaFuro` (furos onde parafusos atravessam) e `listaFuroBloqueado` (células sólidas da placa que bloqueiam acesso enquanto ela estiver ativa) | teste de regras |
| R-02 | Um furo é **acessível** somente se não pertencer a `listaFuroBloqueado` de nenhuma placa ativa; um parafuso pode ser selecionado se estiver em um furo acessível; um furo de destino é válido se estiver vazio e acessível | teste de regras |
| R-03 | Mover um parafuso de `origem` para `destino` soma 1 movimento; sempre que uma placa ativa ficar com **0** parafusos em `listaFuro`, ela é removida (cai do tabuleiro), liberando imediatamente os furos de seu `listaFuroBloqueado` | teste de regras + manual |
| R-04 | Gerador determinístico por `nrNivel >= 1` com progressão suave (níveis 1–10: 3–4 placas; 11–30: 4–6 placas; 31+: 5–7 placas), sempre com ≥ 2 furos livres acessíveis no início, nunca já resolvido e **sempre solúvel** segundo o resolvedor em Dart puro | teste de regras (níveis 1 a 60) |
| R-05 | Vitória detectada quando não restar nenhuma placa ativa; `DialogoResultado` exibe `Movimentos` e `Placas`, com botão **Próximo nível** | teste de regras + manual |
| R-06 | Botão **Desfazer** restaura o estado anterior (pilha em memória); botão **Reiniciar nível** restaura parafusos/placas iniciais do nível e zera movimentos/histórico | teste de regras + manual |
| R-07 | Persistência de recorde em `recorde.parafusos` (`qt_nivel_concluido`, mantém sempre o maior); Hub e Recordes exibem `Nível N` | teste de repositório + manual |
| R-08 | Retomar partida via `partida.parafusos` gravada a cada movimento válido, apagada ao concluir, reiniciar ou desfazer até `qt_movimento == 0`; Hub exibe selo `CONTINUAR` | teste de repositório + manual |
| R-09 | Sons via `SomServico`: `toque` ao selecionar/mover parafuso ou desfazer; `acerto` ao soltar uma placa (sem vitória); `erro` ao tocar em parafuso/furo bloqueado; `vitoria` ao soltar a última placa | manual (ligado e desligado) |
| R-10 | Visual nos dois temas (Brinquedo claro e Neon escuro): painel com furos rebaixados, placas arredondadas coloridas por camada com sombra/borda neon, parafusos metálicos com fenda e destaque ao selecionar, além de animação suave de queda quando uma placa se solta | manual (claro e escuro) |
| R-11 | Miniatura `MiniaturaParafusosWidget` nos dois temas; cartão sai de "Em breve" na categoria Lógica e abre `/jogo/parafusos` | manual |
| R-12 | Regras puras em Dart (`parafusos_regras.dart`, sem Flutter/Riverpod), cores só em `lib/core/tema/cores_jogo.dart`, zero rede e `flutter analyze` limpo | checador + `flutter test` |

## 3. Fora de escopo

- Motor físico de rotação/colisão (`flame`/Box2D) — queda é animada com widgets Flutter puros.
- Caixas de destino por cor / mecânica *match-3* (Opção B descartada na pesquisa).
- Temporizador, vidas ou dicas automáticas.
- Persistir pilha de `Desfazer` entre sessões.
- Jogos 4.3 a 4.5 da v4.

## 4. Decisões

- **Opção A — Mover parafusos para furos livres para soltar placas em camadas** (confirmada na pesquisa). Descartado: Opção B (bandeja por cor).
- **Barras com `listaFuro` + `listaFuroBloqueado`** — dá sentido real às camadas (a parte sólida de uma placa superior esconde/bloqueia furos inferiores até cair), criando um quebra-cabeça tático legível visualmente.
- **Resolvedor com máscara de bits (até 20 bits para furos)** — um `int` representa todo o estado de parafusos e outro as placas ativas, tornando a busca rápida em Dart puro (com teto de nós `_vlLimiteEstadoResolvedor`).
- **Tabuleiros reserva determinísticos verificados** — caso a semente exceda tentativas, cai em tabuleiros próprios testados pelo mesmo resolvedor (garantia absoluta de solução e resposta rápida).
- **Sem `Meta` rígida no diálogo** — para não exigir busca exaustiva de caminho ótimo quando há mais placas, `DialogoResultado` exibe `Movimentos` e `Placas` (resolvedor garante existência de solução).

## 5. Persistência

Duas chaves novas em `lib/core/persistencia/chaves.dart` (incluídas em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.parafusos"
{ "qt_nivel_concluido": 0 }

// "partida.parafusos"
{
  "versao": 1,
  "nr_nivel": 1,
  "qt_movimento": 2,
  "lista_parafuso": [0, 2, 5, 7],
  "lista_id_placa_ativa": [0, 1, 2]
}
```

- `RecordeRepositorio`: `RecordeParafusos`, `lerRecordeParafusos()`, `salvarRecordeParafusos(...)` via `LeitorJson.lerInt`.
- `PartidaRepositorio`: `PartidaParafusos`, `lerPartidaParafusos()`, `salvarPartidaParafusos(...)`, `apagarPartidaParafusos()`, validando `versao == 1`, `nr_nivel > 0`, `qt_movimento >= 0`, `lista_parafuso` não vazia e `lista_id_placa_ativa` não vazia (ao restaurar, o Notifier também confere se os índices/IDs pertencem ao `NivelParafuso` gerado e se ainda há placas ativas).

Sem migração de chaves existentes nem alteração de `versao_dados`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/tema/cores_jogo.dart` | editar | adicionar `corCartaoParafusosInicio`, `corCartaoParafusosFim`, `buscarCorPlacaParafuso(int cdCor)` (+ `copyWith`/`lerp`) | `corCartaoEstacionamento*` / `buscarCorCarroEstacionamento` |
| `lib/core/persistencia/chaves.dart` | editar | adicionar `recordeParafusos` e `partidaParafusos` em `Chaves` e `listarTodasPermitidas()` | `recordeEstacionamento` / `partidaEstacionamento` |
| `lib/core/persistencia/recorde_repositorio.dart` | editar | adicionar `RecordeParafusos`, `lerRecordeParafusos`, `salvarRecordeParafusos` | `RecordeEstacionamento` |
| `lib/core/persistencia/partida_repositorio.dart` | editar | adicionar `PartidaParafusos`, `lerPartidaParafusos`, `salvarPartidaParafusos`, `apagarPartidaParafusos` | `PartidaEstacionamento` |
| `lib/jogos/parafusos/parafusos_regras.dart` | criar | regras puras (`PlacaParafuso`, `NivelParafusos`, `ResultadoMovimentoParafuso`, furos bloqueados/acessíveis, mover parafuso, soltar placas, resolvedor por máscara de bits e gerador determinístico) | `estacionamento_regras.dart` |
| `lib/jogos/parafusos/parafusos_estado.dart` | criar | estado imutável (`nrNivel`, `qtLinha`, `qtColuna`, `listaPlaca`, `conjuntoPlacaAtiva`, `conjuntoPlacaCaindo`, `conjuntoParafuso`, `indiceSelecionado`, `listaHistorico`, `qtMovimento`, `qtPlacaTotal`, `dsMensagem`, `resolvido`) | `estacionamento_estado.dart` |
| `lib/jogos/parafusos/parafusos_notifier.dart` | criar | Notifier `.autoDispose` orquestrando toque em furo, animação de queda, `Desfazer`, reinício, avanço, `SomServico`, `Vibracao`, `RecordeRepositorio`, `PartidaRepositorio` e sequência diária | `estacionamento_notifier.dart` |
| `lib/jogos/parafusos/widgets/tabuleiro_parafusos_widget.dart` | criar | grade de furos, placas em camadas com sombra/brilho neon, barras sólidas visíveis, parafusos com fenda/seleção e animação suave de queda | `tabuleiro_estacionamento_widget.dart` |
| `lib/jogos/parafusos/parafusos_page.dart` | criar | tela usando `CabecalhoJogo`, `PilulaInfo`, `CartaoTabuleiro`, `BotaoJogo` (`Desfazer` + `Reiniciar nível`) e `DialogoResultado` | `estacionamento_page.dart` |
| `lib/hub/miniaturas/miniatura_parafusos_widget.dart` | criar | miniatura 68×68 com placas cruzadas e parafusos nos dois temas | `miniatura_estacionamento_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | editar | ativar `parafusos` (`disponivel: true`), ligar página, miniatura, cores do cartão, `_formatarRecordeParafusos` e `dsChavePartida: Chaves.partidaParafusos` | entrada `estacionamento` |
| `test/jogos/parafusos_regras_test.dart` | criar | testes de R-01, R-02, R-03, R-04 (níveis 1 a 60 + reservas), R-05 | `estacionamento_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | editar | teste de `lerRecordeParafusos` / `salvarRecordeParafusos` (R-07) | testes existentes |
| `test/core/persistencia/partida_repositorio_test.dart` | editar | teste de ida/volta e invalidação de `PartidaParafusos` (R-08) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z6, Z7, Z8.

## 7. Fases

### Fase 1 — Regras, resolvedor, gerador, persistência e tema
- Entrega: regras puras testadas (bloqueio por camada, movimento, queda de placas, resolvedor por máscara de bits e gerador determinístico níveis 1–60 + reservas), chaves/repositórios e tokens em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `partida_repositorio.dart`, `parafusos_regras.dart`, `parafusos_regras_test.dart`, `recorde_repositorio_test.dart`, `partida_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test` (R-01, R-02, R-03, R-04, R-05, R-07, R-08)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — Estado, Notifier, tela, miniatura e catálogo
- Entrega: Parafusos jogável de ponta a ponta com placas em camadas, animação de queda, `Desfazer`, sons, retomada automática com selo `CONTINUAR`, miniatura e recorde.
- Arquivos: `parafusos_estado.dart`, `parafusos_notifier.dart`, `widgets/tabuleiro_parafusos_widget.dart`, `parafusos_page.dart`, `miniatura_parafusos_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test`
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Lógica) e conferir miniatura nos modos claro e escuro — R-11
  - [ ] selecionar parafusos e mover para furos livres; testar bloqueio em furo coberto por barra sólida (`erro`), queda de placa (`acerto`), `Desfazer` e `Reiniciar` — R-02, R-03, R-06, R-09
  - [ ] sair no meio de um nível e voltar pelo Hub verificando o selo `CONTINUAR` e retomada exata — R-08
  - [ ] concluir nível conferindo som de vitória, `DialogoResultado`, avanço e recorde em Hub/Recordes — R-05, R-07, R-09
  - [ ] conferir visual nos modos claro/escuro e modo avião — R-10, R-12

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **Crescimento combinatório do resolvedor em níveis 31+ (muitos furos livres)** → usar máscara de bits (`int`) + poda por limite de nós (`_vlLimiteEstadoResolvedor = 12000`) + tabuleiros reserva verificados pelo mesmo teste unitário.
- **Ambiguidade visual entre furo acessível e furo bloqueado** → desenhar barras sólidas **sem furo** sobre `listaFuroBloqueado` e renderizar apenas uma sombra/contorno escuro sob a placa superior, deixando imediatamente óbvio quais parafusos e furos estão livres.
- **Toque rápido durante animação de queda da placa** → ignorar novos toques enquanto `conjuntoPlacaCaindo.isNotEmpty` (igual ao travamento curto de animação em `Blocos`).
