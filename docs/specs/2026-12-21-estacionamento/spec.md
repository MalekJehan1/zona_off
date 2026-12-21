---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-21
branch: main
commit_base: 009926e
pesquisa: docs/specs/2026-12-21-estacionamento/pesquisa.md
---

# Estacionamento (v4, Etapa 4.1)

## 1. Objetivo

Entregar o jogo **Estacionamento** como o primeiro jogo novo da v4, saindo de "Em breve" no catálogo. Quem joga desliza carros e caminhões em uma grade 6×6 para abrir caminho até o portão de saída à direita, com níveis determinísticos garantidos por BFS, contador e meta de movimentos, `Desfazer`, sons e retomada automática de partida nos temas claro (Brinquedo) e escuro (Neon).

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Grade fixa **6×6** com portão de saída na borda direita da linha 2; carro principal horizontal (tamanho 2) sempre na linha 2; demais veículos horizontais ou verticais de tamanho 2 (carro) ou 3 (caminhão) | teste de regras |
| R-02 | Gerador determinístico por `nrNivel >= 1`: níveis 1–10 (6–7 veículos, meta 4–9 mov), 11–30 (7–9 veículos, meta 7–15 mov) e 31+ (9–11 veículos, meta ≥ 10 mov), sempre **solúvel** segundo BFS e nunca já resolvido no início | teste de regras (níveis 1 a 60) |
| R-03 | Veículo só desliza no próprio eixo, respeitando bordas `0..5` e bloqueio por outros veículos; mover ≥ 1 casa na mesma arrastada conta como **1 movimento** (soltar na mesma casa não soma nem altera histórico) | teste de regras + manual |
| R-04 | Vitória detectada quando o carro principal alcança `nrColuna == 4` (encostado na saída da linha 2); `DialogoResultado` exibe `Movimentos` e `Meta`, com botão **Próximo nível** | teste de regras + manual |
| R-05 | Botão **Desfazer** restaura o estado anterior (pilha em memória); botão **Reiniciar nível** volta às posições iniciais do nível e zera movimentos/histórico | teste de regras + manual |
| R-06 | Persistência de recorde em `recorde.estacionamento` (`qt_nivel_concluido`, mantém sempre o maior); Hub e Recordes exibem `Nível N` | teste de repositório + manual |
| R-07 | Retomar partida via `partida.estacionamento` gravada a cada movimento válido, apagada ao concluir ou reiniciar o nível; Hub exibe selo `CONTINUAR` | teste de repositório + manual |
| R-08 | Sons via `SomServico`: `toque` ao mover veículo ou desfazer (sem vitória); `vitoria` ao liberar a saída; respeita o ajuste **Sons** | manual (ligado e desligado) |
| R-09 | Visual nos dois temas (Brinquedo claro e Neon escuro): veículos desenhados com `CustomPainter`/widgets arredondados com janelas/faróis e destaque no carro principal; marcador visual de **SAÍDA** à direita da linha 2; transição suave ao liberar saída | manual (claro e escuro) |
| R-10 | Miniatura `MiniaturaEstacionamentoWidget` nos dois temas; cartão sai de "Em breve" na categoria Lógica e abre `/jogo/estacionamento` | manual |
| R-11 | Regras puras em Dart (`estacionamento_regras.dart`, sem Flutter/Riverpod), cores só em `lib/core/tema/cores_jogo.dart`, zero rede e `flutter analyze` limpo | checador + `flutter test` |

## 3. Fora de escopo

- Botão de dica mostrando o próximo movimento da solução BFS.
- Sistema de estrelas, tempo limite ou seleção livre de fases anteriores.
- Persistir pilha completa de `Desfazer` entre sessões (apenas o estado atual é salvo em `partida.estacionamento`).
- Jogos 4.2 a 4.5 da v4.

## 4. Decisões

- **Retomar partida no lançamento** (`partida.estacionamento`) — segue a diretriz "base primeiro" do plano v4. Descartado: adiar para spec futura.
- **Meta de movimentos (BFS) visível** (`Mov: X · Meta: Y`) — incentiva otimização sem impedir avanço com mais movimentos. Descartado: ocultar a meta.
- **Botões `Desfazer` + `Reiniciar nível`** — padrão já validado em `Tubos de Cor`. Descartado: apenas reiniciar.
- **Chave compacta de BFS (coordenada livre de cada veículo)** — como cada veículo só desliza em 1 eixo (`0..4`), o estado é uma sequência curta de inteiros, tornando o BFS rápido em Dart puro sem precisar de `Isolate`. Descartado: matriz 6×6 inteira como chave.
- **Fallback determinístico verificado** — caso uma semente ultrapasse o limite de tentativas/nós do BFS, o gerador recorre a uma lista pequena de layouts base próprios (verificados no teste) para garantir que nenhum nível jamais trave ou fique insolúvel. Descartado: laço infinito de geração.
- **Um movimento = 1 arraste válido de qualquer distância no eixo** — corresponde exatamente ao custo unitário do BFS (padrão clássico do gênero). Descartado: contar célula a célula.

## 5. Persistência

Duas chaves novas em `lib/core/persistencia/chaves.dart` (ambas incluídas em `Chaves.listarTodasPermitidas()`):

```jsonc
// "recorde.estacionamento"
{ "qt_nivel_concluido": 0 }

// "partida.estacionamento"
{
  "versao": 1,
  "nr_nivel": 1,
  "qt_movimento": 3,
  "qt_meta": 6,
  "lista_veiculo": [
    {
      "id_veiculo": 0,
      "nr_linha": 2,
      "nr_coluna": 1,
      "qt_tamanho": 2,
      "horizontal": true,
      "cd_cor": 0
    }
  ]
}
```

- `RecordeRepositorio`: `RecordeEstacionamento`, `lerRecordeEstacionamento()`, `salvarRecordeEstacionamento(...)` via `LeitorJson.lerInt`.
- `PartidaRepositorio`: `PartidaEstacionamento`, `lerPartidaEstacionamento()`, `salvarPartidaEstacionamento(...)`, `apagarPartidaEstacionamento()` validando `versao == 1`, `nr_nivel > 0`, `qt_movimento >= 0`, `qt_meta >= 0`, `lista_veiculo` não vazia e integridade geométrica (sem sobreposição / fora de `0..5`).

Sem migração de chaves existentes nem alteração de `versao_dados`.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/core/tema/cores_jogo.dart` | editar | adicionar `corCartaoEstacionamentoInicio`, `corCartaoEstacionamentoFim`, `buscarCorCarroEstacionamento(int cdCor)` (+ `copyWith`/`lerp`) | `corCartaoLigaCores*` / `buscarCorLigaCores` |
| `lib/core/persistencia/chaves.dart` | editar | adicionar `recordeEstacionamento` e `partidaEstacionamento` em `Chaves` e `listarTodasPermitidas()` | `recordeLigaCores` / `partidaLigaCores` |
| `lib/core/persistencia/recorde_repositorio.dart` | editar | adicionar `RecordeEstacionamento`, `lerRecordeEstacionamento`, `salvarRecordeEstacionamento` | `RecordeLigaCores` |
| `lib/core/persistencia/partida_repositorio.dart` | editar | adicionar `PartidaEstacionamento`, `lerPartidaEstacionamento`, `salvarPartidaEstacionamento`, `apagarPartidaEstacionamento` | `PartidaLigaCores` |
| `lib/jogos/estacionamento/estacionamento_regras.dart` | criar | regras puras (`VeiculoEstacionamento`, `NivelEstacionamento`, limites de movimento, deslizar, colisão, vitória, BFS e gerador determinístico) | `tubos_de_cor_regras.dart` |
| `lib/jogos/estacionamento/estacionamento_estado.dart` | criar | estado imutável (`nrNivel`, `listaVeiculo`, `listaVeiculoInicial`, `listaHistorico`, `qtMovimento`, `qtMeta`, `resolvido`, `saindo`) | `liga_cores_estado.dart` |
| `lib/jogos/estacionamento/estacionamento_notifier.dart` | criar | Notifier `.autoDispose` orquestrando deslize, desfazer, reinício, avanço, `SomServico`, `Vibracao`, `RecordeRepositorio`, `PartidaRepositorio` e sequência diária | `liga_cores_notifier.dart` |
| `lib/jogos/estacionamento/widgets/tabuleiro_estacionamento_widget.dart` | criar | grade 6×6 interativa com arraste restrito ao eixo do veículo, prévia em tempo real do deslocamento, veículos estilizados e marcador de saída | `tabuleiro_liga_cores_widget.dart` |
| `lib/jogos/estacionamento/estacionamento_page.dart` | criar | tela usando `CabecalhoJogo`, `PilulaInfo`, `CartaoTabuleiro`, `BotaoJogo` (`Desfazer` + `Reiniciar nível`) e `DialogoResultado` | `tubos_de_cor_page.dart` |
| `lib/hub/miniaturas/miniatura_estacionamento_widget.dart` | criar | miniatura com `CustomPainter` de carrinhos coloridos em grade e saída à direita nos dois temas | `miniatura_liga_cores_widget.dart` |
| `lib/catalogo/catalogo_jogos.dart` | editar | ativar `estacionamento` (`disponivel: true`), ligar página, miniatura, cores do cartão, `_formatarRecordeEstacionamento` e `dsChavePartida: Chaves.partidaEstacionamento` | entrada `liga_cores` |
| `test/jogos/estacionamento_regras_test.dart` | criar | testes de R-01, R-02 (níveis 1 a 60), R-03, R-04, R-05 | `tubos_de_cor_regras_test.dart` |
| `test/core/persistencia/recorde_repositorio_test.dart` | editar | teste de `lerRecordeEstacionamento` / `salvarRecordeEstacionamento` (R-06) | testes existentes |
| `test/core/persistencia/partida_repositorio_test.dart` | editar | teste de ida/volta e invalidação de `PartidaEstacionamento` (R-07) | testes existentes |

Regras invioláveis tocadas: Z1, Z2, Z3, Z5, Z6, Z7, Z8.

## 7. Fases

### Fase 1 — Regras, gerador BFS, persistência e tema
- Entrega: regras puras testadas (movimento, colisão, vitória, BFS e gerador determinístico níveis 1–60), chaves/repositórios de recorde e partida, tokens em `CoresJogo`.
- Arquivos: `cores_jogo.dart`, `chaves.dart`, `recorde_repositorio.dart`, `partida_repositorio.dart`, `estacionamento_regras.dart`, `estacionamento_regras_test.dart`, `recorde_repositorio_test.dart`, `partida_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test` (R-01, R-02, R-03, R-04, R-06, R-07)
- Teste manual: nenhum (camada sem tela ainda).

### Fase 2 — Estado, Notifier, tela, miniatura e catálogo
- Entrega: Estacionamento jogável de ponta a ponta com arraste suave no eixo, animação de saída, `Desfazer`, sons, retomada automática com selo `CONTINUAR` no Hub, miniatura e recorde.
- Arquivos: `estacionamento_estado.dart`, `estacionamento_notifier.dart`, `widgets/tabuleiro_estacionamento_widget.dart`, `estacionamento_page.dart`, `miniatura_estacionamento_widget.dart`, `catalogo_jogos.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test`
- Teste manual (o dono marca):
  - [ ] abrir pelo Hub (categoria Lógica) e conferir miniatura nos modos claro e escuro — R-10
  - [ ] arrastar veículos horizontais e verticais sem atravessar outros nem sair da grade; conferir contagem de movimentos e `Desfazer`/`Reiniciar` — R-03, R-05
  - [ ] sair no meio de um nível e voltar pelo Hub verificando o selo `CONTINUAR` e retomada exata — R-07
  - [ ] concluir nível conferindo som de vitória, `DialogoResultado` (`Movimentos` e `Meta`), avanço e recorde em Hub/Recordes — R-04, R-06, R-08
  - [ ] conferir visual nos modos claro/escuro e modo avião — R-09, R-11

## 8. Bloqueios externos

Nenhum.

## 9. Riscos

- **BFS ficar lento em níveis 31+ (muitos veículos móveis)** → teto de nós (`_vlLimiteEstadoBfs = 10000`) por candidato + fallback determinístico verificado; cronometrar geração dos níveis 1–60 no teste unitário.
- **Imprecisão do arraste em células pequenas ou toque rápido** → rastrear deslocamento acumulado desde `onPanStart`, travar movimento no eixo do veículo e limitar ao intervalo livre `[nrInicioMinimo, nrInicioMaximo]` já calculado pelas regras puras.
- **Colisão entre fallback de layout e regra de `qt_nivel_concluido`** → todos os layouts de fallback também são validados pelo mesmo BFS no teste unitário (garantia de solução em 100% dos casos).
