---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-21
branch: main
commit_base: 7bd366a
pesquisa: docs/specs/2026-12-21-hexagonos/pesquisa.md
---

# Hexágonos (v4, Etapa 4.3)

## 1. Objetivo

Entregar o jogo **Hexágonos** como o terceiro jogo novo da v4, saindo de "Em breve" no catálogo. Quem joga encaixa peças hexagonais (polihexes) em um tabuleiro de raio 4 (61 células) para completar e limpar linhas em qualquer um dos **3 eixos diagonais**, com arraste fluido e prévia instantânea (além de toque), retomada automática de partida, sons e recorde nos temas claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Tabuleiro hexagonal regular (`pointy-top`) de raio `R = 4` com coordenadas axiais `(q, r)` (`max(|q|, |r|, |q + r|) <= 4`), exatamente **61 células** mapeadas deterministicamente para índices `0..60` | teste de regras |
| R-02 | Bandeja com **3 peças** (polihexes de 1 a 4 células, sem rotação), sorteadas de conjunto próprio com ~18 formatos em 6 cores (`0..5`), limitando no máximo 1 linha reta de 4 células por bandeja | teste de regras |
| R-03 | Verificação de encaixe (`verificarPecaCabe`), busca de melhor origem próxima (`buscarMelhorOrigemEncaixe`) e conversão axial com arredondamento cúbico para encaixe/prévia precisos | teste de regras |
| R-04 | Detecção de linhas completas nos **3 eixos** (`q`, `r` e `s = -q - r`, 27 linhas no total); ao encaixar uma peça, limpa simultaneamente todas as linhas completas nos 3 eixos | teste de regras |
| R-05 | Pontuação: `vlPontuacaoGanha = qtCelulaPeca + (qtLinhaLimpa * qtLinhaLimpa * 10)`; exibe combo na mensagem quando `qtLinhaLimpa >= 2` | teste de regras + manual |
| R-06 | Fim de jogo detectado quando nenhuma peça restante da bandeja couber em nenhuma célula válida; `DialogoResultado` exibe `Pontuação` e `Recorde` (com destaque de novo recorde) e botão **Jogar novamente** | teste de regras + manual |
| R-07 | Persistência de recorde em `recorde.hexagonos` (`vl_pontuacao`, mantém sempre o maior); Hub e Recordes exibem `Recorde: N pts` | teste de repositório + manual |
| R-08 | Retomar partida via `partida.hexagonos` gravada a cada encaixe válido (estado pós-limpeza) e apagada no fim de jogo ou reinício; Hub exibe selo `CONTINUAR`; validação de integridade da partida salva em `HexagonosRegras.verificarPartidaValida(...)` | teste de regras + teste de repositório + manual |
| R-09 | Arraste direto da bandeja com peça flutuante acima do dedo (`offset`), prévia instantânea das células de encaixe e das linhas que serão limpas, além de suporte alternativo por toque na peça + toque na célula | manual (claro e escuro) |
| R-10 | Animação de destaque (`280 ms`) e saída (`240 ms`) ao limpar linhas nos 3 eixos, travando toques/arrastes durante a animação | manual |
| R-11 | Sons via `SomServico`: `toque` ao selecionar/encaixar sem limpar; `acerto` ao limpar 1+ linhas; `erro` ao tentar soltar onde não cabe; `derrota` no fim de jogo | manual (ligado e desligado) |
| R-12 | Miniatura `MiniaturaHexagonosWidget` nos dois temas (claro e escuro); cartão sai de "Em breve" na categoria Lógica com fundo azul-ciano (`#9fdcff` no claro, neon no escuro) e abre `/jogo/hexagonos` | manual |
| R-13 | Regras puras em Dart (`hexagonos_regras.dart`, sem Flutter/Riverpod), cores só em `lib/core/tema/cores_jogo.dart`, zero rede, `checar_padrao.py` e `flutter analyze` limpos | checador + `flutter test` |

## 3. Fora de escopo

- Rotação manual de peças.
- Power-ups, bombas, vidas ou temporizador.
- Fusão numérica / *match-3* por cor (Opção B descartada na pesquisa).
- Refatoração da lógica/arraste de `lib/jogos/blocos/` (apenas o componente visual repetido da bandeja foi extraído para `lib/core/componentes/bandeja_pecas.dart` para cumprir Z9).
- Jogos 4.4 e 4.5 da v4.

## 4. Decisões

- **Opção A — Encaixe de polihexes em grade hexagonal raio 4 (3 eixos)** (proposta recomendada; confirmar na aprovação). Descartado: Opção B (fusão por cor/número).
- **Coordenadas axiais `(q, r)` com ponta para cima (`pointy-top`)** — conversão tela ↔ hex exata com `cube round`, e 3 eixos triviais (`q`, `r` e `q + r` constantes).
- **Estado linear `List<int>` de 61 posições** — mesmo padrão compacto de `Blocos`, com tabela canônica estática em `HexagonosRegras` convertendo entre `indice (0..60)` e `CoordenadaHexagono(nrQ, nrR)`.
- **Arraste acelerado + toque** — replica o aprendizado de UX do `Blocos` (offset acima do dedo, prévia instantânea das células e linhas completas, destaque 280 ms + saída 240 ms).
- **Validação de partida salva nas regras (`HexagonosRegras.verificarPartidaValida`)** — aplica diretamente a lição da revisão de `Parafusos` (Z6).

## 5. Persistência

Duas chaves novas em `lib/core/persistencia/chaves.dart` (incluídas em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.hexagonos"
{ "vl_pontuacao": 0 }

// "partida.hexagonos"
{
  "versao": 1,
  "lista_celula": [-1, 0, -1], // 61 inteiros (-1 vazio, 0..5 cor)
  "lista_peca": [
    {
      "cd_cor": 2,
      "lista_coordenada": [
        { "nr_q": 0, "nr_r": 0 },
        { "nr_q": 1, "nr_r": 0 }
      ]
    },
    null,
    {
      "cd_cor": 4,
      "lista_coordenada": [
        { "nr_q": 0, "nr_r": 0 }
      ]
    }
  ],
  "vl_pontuacao": 45,
  "novo_recorde": false
}
```

- `RecordeRepositorio`: `RecordeHexagonos`, `lerRecordeHexagonos()`, `salvarRecordeHexagonos(...)` via `LeitorJson.lerInt`.
- `PartidaRepositorio`: `PartidaHexagonos`, `lerPartidaHexagonos()`, `salvarPartidaHexagonos(...)`, `apagarPartidaHexagonos()`, validando `versao == 1`, `lista_celula.length == 61`, `lista_peca.length == 3`, `vl_pontuacao >= 0`, `cd_cor` em `0..5` e `lista_coordenada` não vazia.
- `HexagonosNotifier` valida via `HexagonosRegras.verificarPartidaValida(...)` se as cores estão em faixa, se a bandeja não está vazia, se todas as coordenadas resultam em peças válidas e se o jogo ainda não acabou.

Sem migração de chaves existentes nem alteração de `versao_dados`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/tema/cores_jogo.dart` | editar | adicionar `corCartaoHexagonosInicio`, `corCartaoHexagonosFim`, `buscarCorPecaHexagonos(int cdCor)` (+ `copyWith`/`lerp`) | `corCartaoParafusos*` / `buscarCorPecaBlocos` |
| `lib/core/persistencia/chaves.dart` | editar | adicionar `recordeHexagonos` e `partidaHexagonos` em `Chaves` e `listarTodasPermitidas()` | `recordeParafusos` / `partidaParafusos` |
| `lib/core/persistencia/recorde_repositorio.dart` | editar | adicionar `RecordeHexagonos`, `lerRecordeHexagonos`, `salvarRecordeHexagonos` | `RecordeBlocos` |
| `lib/core/persistencia/partida_repositorio.dart` | editar | adicionar `PartidaHexagonos`, `lerPartidaHexagonos`, `salvarPartidaHexagonos`, `apagarPartidaHexagonos` | `PartidaBlocos` |
| `lib/jogos/hexagonos/hexagonos_regras.dart` | criar | regras puras (`CoordenadaHexagono`, `PecaHexagono`, `ResultadoEncaixeHexagonos`, grade 61 células, conversão axial/pixel e `cube round`, ~18 polihexes, limpeza nos 3 eixos, pontuação, fim de jogo e `verificarPartidaValida`) | `blocos_regras.dart` |
| `lib/jogos/hexagonos/hexagonos_estado.dart` | criar | estado imutável (`listaCelula`, `listaPeca`, `listaIndiceLimpando`, `indiceSelecionado`, `vlPontuacao`, `vlRecorde`, `dsMensagem`, `animandoSaida`, `fimDeJogo`, `novoRecorde`) | `blocos_estado.dart` |
| `lib/jogos/hexagonos/hexagonos_notifier.dart` | criar | Notifier `.autoDispose` orquestrando seleção, encaixe por arraste/toque, destaque (`280 ms`) + saída (`240 ms`), `SomServico`, `Vibracao`, `RecordeRepositorio`, `PartidaRepositorio` e sequência diária | `blocos_notifier.dart` |
| `lib/jogos/hexagonos/widgets/tabuleiro_hexagonos_widget.dart` | criar | renderização `CustomPaint` da grade hexagonal de 61 células nos dois temas, prévia de encaixe/limpeza e animação de saída | `tabuleiro_blocos_widget.dart` |
| `lib/core/componentes/bandeja_pecas.dart` | criar | bandeja/slots compartilhada entre `Blocos` e `Hexágonos` (Z9) | `bandeja_pecas_widget.dart` |
| `lib/jogos/blocos/widgets/bandeja_pecas_widget.dart` | editar | reutilizar `BandejaPecas` mantendo apenas o desenho quadrado das peças de `Blocos` | `bandeja_pecas.dart` |
| `lib/jogos/hexagonos/widgets/bandeja_hexagonos_widget.dart` | criar | reutilizar `BandejaPecas` com desenho hexagonal das 3 peças | `bandeja_pecas.dart` |
| `lib/jogos/hexagonos/widgets/area_jogo_hexagonos_widget.dart` | criar | coordenação de arraste direto com peça flutuante acima do dedo, conversão para célula axial, prévia ao vivo e toque | `area_jogo_blocos_widget.dart` |
| `lib/jogos/hexagonos/hexagonos_page.dart` | criar | tela usando `CabecalhoJogo`, `PilulaInfo`, `BotaoJogo` (`Reiniciar`) e `DialogoResultado` | `blocos_page.dart` |
| `lib/hub/miniaturas/miniatura_hexagonos_widget.dart` | criar | miniatura 68×68 com agrupamento de hexágonos coloridos nos dois temas | `miniatura_parafusos_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | editar | ativar `hexagonos` (`disponivel: true`), ligar página, miniatura, cores do cartão, `_formatarRecordeHexagonos` e `dsChavePartida: Chaves.partidaHexagonos` | entrada `parafusos` / `blocos` |
| `test/jogos/hexagonos_regras_test.dart` | criar | testes de R-01, R-02, R-03, R-04 (os 3 eixos), R-05, R-06 e `verificarPartidaValida` (R-08) | `blocos_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | editar | teste de `lerRecordeHexagonos` / `salvarRecordeHexagonos` (R-07) | testes existentes |
| `test/core/persistencia/partida_repositorio_test.dart` | editar | teste de ida/volta e invalidação de `PartidaHexagonos` (R-08) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z6, Z7, Z8.

## 7. Fases

### Fase 1 — Regras hexagonais, persistência e tema
- Entrega: grade axial de 61 células, conversão pixel ↔ hex (`cube round`), catálogo de ~18 polihexes, encaixe, limpeza nos 3 eixos, pontuação, fim de jogo, `verificarPartidaValida`, chaves/repositórios e tokens em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `partida_repositorio.dart`, `hexagonos_regras.dart`, `hexagonos_regras_test.dart`, `recorde_repositorio_test.dart`, `partida_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test` (R-01, R-02, R-03, R-04, R-05, R-06, R-07, R-08)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — Estado, Notifier, widgets hexagonais, tela, miniatura e catálogo
- Entrega: Hexágonos jogável de ponta a ponta com arraste direto e toque, prévia instantânea, animação de limpeza nos 3 eixos, sons, retomada automática com selo `CONTINUAR`, miniatura e recorde.
- Arquivos: `hexagonos_estado.dart`, `hexagonos_notifier.dart`, `widgets/tabuleiro_hexagonos_widget.dart`, `widgets/bandeja_hexagonos_widget.dart`, `widgets/area_jogo_hexagonos_widget.dart`, `hexagonos_page.dart`, `miniatura_hexagonos_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test`
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Lógica) e conferir miniatura nos modos claro e escuro — R-12
  - [ ] arrastar peças da bandeja com prévia ao vivo e também testar toque na peça + toque na célula — R-09
  - [ ] completar linha em cada um dos 3 eixos (`q`, `r`, `s`) e conferir destaque/saída, pontuação e som `acerto` — R-04, R-05, R-10, R-11
  - [ ] tentar soltar onde não cabe (`erro`), sair no meio e retomar pelo selo `CONTINUAR` — R-08, R-11
  - [ ] atingir fim de jogo conferindo som `derrota`, `DialogoResultado`, recorde em Hub/Recordes e modo avião — R-06, R-07, R-13

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **Precisão de toque/arraste entre hexágonos vizinhos** → usar conversão matemática exata `pointy-top` + arredondamento cúbico (`cube round`) na mesma função em `HexagonosRegras` usada tanto pela renderização quanto pelo hit-test, com teste unitário de ida/volta.
- **Cabeça da peça flutuante fora da grade em telas estreitas** → calcular `vlRaioHex` dinamicamente por `constraints.maxWidth` para as 9 células da linha central caberem com folga dentro do `CartaoTabuleiro`, mantendo offset vertical confortável no arraste.
- **R2 em `withValues(alpha: ...,)` e `Duration(milliseconds: ...,)`** → aplicar desde o primeiro rascunho para zerar achados na revisão limpa.
