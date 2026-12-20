---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-20
branch: main
commit_base: 1671b51
card: -
pesquisa: docs/specs/2026-12-20-app-base-v1/pesquisa.md
---

# Zona Off v1 — base do app + 5 jogos

## 1. Objetivo

Criar o app Flutter "Zona Off": uma coleção de minijogos que funciona 100% offline. A v1 entrega a estrutura completa (tela inicial, temas claro/escuro, recordes, ajustes, persistência local) e 5 jogos: Desliza Números, 2048, Sudoku, Jogo da Velha e Memória. A estrutura tem que deixar cada jogo novo das próximas versões custando só uma pasta e uma linha no catálogo.

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | O app abre e todos os jogos funcionam em modo avião, sem nenhum acesso à rede | aparelho em modo avião; `grep -r "http\|google_fonts" lib/` vazio |
| R-02 | Tema segue o sistema por padrão; em Ajustes dá para escolher Sistema / Claro / Escuro, e a escolha persiste | trocar tema do aparelho; trocar em Ajustes, fechar e reabrir |
| R-03 | Modo claro = estilo Brinquedo; modo escuro = estilo Neon, com os tokens da pesquisa (cores, fontes, botão com degrau × contorno com brilho) | comparar lado a lado com `docs/previas/estilo-brinquedo-claro.html` e `docs/previas/estilo-neon-escuro.html` |
| R-04 | Tela inicial: saudação pelo horário (Bom dia/Boa tarde/Boa noite), sequência de dias jogados (🔥 N), card "Desafio do dia", filtros por categoria e grade de cartões com miniatura desenhada + recorde | visual |
| R-05 | "Desafio do dia" escolhe um jogo disponível de forma determinística pela data (mesmo jogo o dia todo, muda à meia-noite) | teste unitário com datas fixas |
| R-06 | Sequência de dias: +1 ao jogar em dia seguido ao último; volta a 1 se pulou um dia; não muda se jogar de novo no mesmo dia | teste unitário |
| R-07 | Jogos "Em breve" (Tubos de Cor, Blocos, Liga Cores, Cobrinha, Estacionamento, Parafusos, Labirinto Veloz, Hexágonos, Quebra-Tijolos, Pula-Degraus) aparecem desbotados, com selo, e não abrem | visual |
| R-08 | Tela Recordes lista o recorde de cada jogo disponível, lido da persistência | jogar, abrir Recordes |
| R-09 | **Desliza Números**: tamanhos 3×3 a 8×8; embaralhado sempre solúvel; tocar numa peça da linha/coluna do vazio desliza a fileira; peça no lugar certo muda de cor; cronômetro começa no 1º movimento; recorde por tamanho (menos movimentos, tempo desempata) | teste de regras + manual |
| R-10 | **2048**: deslizar (gesto e setas de teclado), mescla única por movimento, pontuação, recorde; detecta **vitória** (peça 2048, com opção de continuar) e **fim de jogo** (sem movimento possível) | teste de regras |
| R-11 | **Sudoku**: 3 dificuldades (Fácil 40, Médio 32, Difícil 26 casas dadas); todo jogo gerado tem **solução única**; conflitos em vermelho; destaque de linha/coluna/número; apagar; vitória ao completar sem conflito; contador de resolvidos por dificuldade | teste de regras (unicidade) + manual |
| R-12 | **Jogo da Velha**: contra CPU (Normal = heurística da prévia; Difícil = minimax, nunca perde) ou 2 jogadores no mesmo aparelho; placar de vitórias/derrotas/empates contra CPU | teste de regras (minimax nunca perde) |
| R-13 | **Memória**: 16 cartas (8 pares); erro desvira após 0,7 s com toque bloqueado; contador de jogadas; recorde = menos jogadas | teste de regras + manual |
| R-14 | Fim de partida mostra o mesmo diálogo de resultado em todos os jogos (título, estatísticas, "Jogar de novo" e "Voltar") | visual |
| R-15 | Vibração leve em ações de jogo (mover, acertar, vencer), desligável em Ajustes | aparelho |
| R-16 | Recordes, ajustes e sequência sobrevivem a fechar o app e reiniciar o aparelho | fechar/reabrir |
| R-17 | Regras de cada jogo e do hub (desafio, sequência) cobertas por teste unitário | `flutter test` |

## 3. Fora de escopo

- Os 10 jogos "Em breve" (Tubos, Blocos, Liga Cores e Cobrinha são a v2/v3, ver §10).
- Sons e música (o ajuste "Sons" não aparece na v1).
- Retomar partida interrompida (sair do jogo descarta a partida).
- Ícone definitivo, splash personalizada, nome na loja, publicação, anúncios, compras, online.
- Tablet/paisagem: a v1 trava em retrato.

## 4. Decisões

- **Riverpod 3 sem codegen** (`NotifierProvider`, `.autoDispose` nas partidas) — escolha do dono; sem `build_runner`. Descartado: GetX, setState puro.
- **Regras em Dart puro com métodos estáticos** (`*_regras.dart`) — testáveis sem Flutter; o Notifier só orquestra. Descartado: lógica dentro do Notifier.
- **go_router** para navegação, com uma rota por jogo vinda do catálogo. Descartado: `Navigator` com rotas nomeadas (pior para deep link futuro).
- **shared_preferences** (`SharedPreferencesWithCache`) com JSON por chave — volume pequeno, sem consulta. Descartado: sqflite/hive (exagero para recordes).
- **Fontes embutidas** (Fredoka, Nunito, Chakra Petch, Inter — todas OFL) em `assets/fonts/` — R-01. Descartado: `google_fonts` (baixa em tempo de execução).
- **Tokens visuais numa `ThemeExtension<CoresJogo>`** (cores extras, degrau, brilho, raio) + `ColorScheme` próprio por modo. Componentes leem o estilo do tema, então trocar de modo troca degrau por brilho sem `if` na tela.
- **Miniaturas do hub desenhadas com widgets** (como na prévia), não imagens — leve, nítido e acompanha o tema.
- **Sudoku com gerador por backtracking + remoção com checagem de unicidade**, rodando em `Isolate.run` para não travar a tela. Descartado: gerador por padrão da prévia (não garante solução única).
- **`applicationId` / bundle `com.zonaoff.app`** — pode mudar até a primeira publicação.
- **Só retrato**, Android `minSdk` padrão do Flutter 3.41.

## 5. Contrato e dados

Chaves em `lib/core/persistencia/chaves.dart`. Todo valor é JSON (string). Campos seguem os prefixos da R8 (`padrao.md`).

```jsonc
// "versao_dados"
1
// "ajustes"
{ "ds_modo_tema": "sistema", "vibrar": true }          // ds_modo_tema: sistema | claro | escuro
// "sequencia_dia"
{ "qt_dia": 3, "dt_ultimo_jogo": "2026-12-20" }
// "recorde.desliza_numeros.4"   (um por tamanho, 3 a 8)
{ "qt_movimento": 118, "qt_segundo": 95 }
// "recorde.2048"
{ "vl_pontuacao": 5120, "vl_maior_peca": 512 }
// "recorde.sudoku"
{ "qt_resolvido_facil": 4, "qt_resolvido_medio": 1, "qt_resolvido_dificil": 0 }
// "recorde.jogo_da_velha"
{ "qt_vitoria": 7, "qt_derrota": 2, "qt_empate": 5 }
// "recorde.memoria"
{ "qt_jogada_minima": 11 }
```

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar / padrão |
|---|---|---|---|
| `pubspec.yaml` | criar (flutter create) | deps `flutter_riverpod`, `go_router`, `shared_preferences`; fontes | — |
| `analysis_options.yaml` | alterar | `flutter_lints` + `prefer_const_constructors`, `require_trailing_commas` | — |
| `assets/fonts/*.ttf` | criar | Fredoka, Nunito, Chakra Petch, Inter (+ `OFL.txt` de cada) | — |
| `lib/main.dart` | criar | `ProviderScope`, carrega `ArmazenamentoLocal` antes do `runApp`, trava retrato | — |
| `lib/app.dart` | criar | `MaterialApp.router`, `theme`/`darkTheme`/`themeMode` vindos de `ajustesProvider` | — |
| `lib/core/tema/cores_jogo.dart` | criar | `ThemeExtension<CoresJogo>` com tokens + `lerp`/`copyWith` | — |
| `lib/core/tema/tema_claro.dart`, `tema_escuro.dart` | criar | `ThemeData` de cada estilo (tokens da pesquisa) | — |
| `lib/core/tema/fundo_app.dart` | criar | fundo com manchas (claro) / grade + brilho (escuro) | — |
| `lib/core/componentes/` | criar | `botao_jogo.dart` (degrau/brilho), `cartao_tabuleiro.dart`, `pilula_info.dart`, `cabecalho_jogo.dart`, `seletor_opcao.dart` (chips), `dialogo_resultado.dart` | exemplar: `botao_jogo.dart` |
| `lib/core/persistencia/armazenamento_local.dart` | criar | único ponto que toca `SharedPreferencesWithCache` (`lerJson`, `salvarJson`) | — |
| `lib/core/persistencia/leitor_json.dart` | criar | `lerInt`, `lerBool`, `lerString`, `lerMapa` com padrão | — |
| `lib/core/persistencia/chaves.dart` | criar | todas as chaves do §5 | — |
| `lib/core/persistencia/recorde_repositorio.dart` | criar | ler/gravar recorde por jogo | exemplar de repositório |
| `lib/core/persistencia/ajustes_repositorio.dart` | criar | ler/gravar `ajustes` | `recorde_repositorio.dart` |
| `lib/core/feedback/vibracao.dart` | criar | `vibrarLeve`/`vibrarSucesso` respeitando ajuste | — |
| `lib/core/rotas/rotas.dart` | criar | `GoRouter`: `/`, `/recordes`, `/ajustes`, `/jogo/:id` pelo catálogo | — |
| `lib/catalogo/jogo_info.dart` | criar | model: id, nome, categoria, disponível, construtor da página e da miniatura, texto do recorde | — |
| `lib/catalogo/catalogo_jogos.dart` | criar | lista única dos 15 jogos (5 disponíveis + 10 em breve) | — |
| `lib/hub/` | criar | `hub_page.dart`, `hub_notifier.dart` (filtro), `hub_regras.dart` (desafio do dia, saudação, sequência), `widgets/cartao_jogo_widget.dart`, `widgets/cartao_desafio_widget.dart`, `widgets/navegacao_inferior_widget.dart` | tela/notifier/regras: exemplar de jogo |
| `lib/hub/miniaturas/` | criar | uma miniatura por jogo disponível | `cartao_tabuleiro.dart` |
| `lib/recordes/recordes_page.dart` | criar | lista de recordes | `hub_page.dart` |
| `lib/ajustes/` | criar | `ajustes_page.dart`, `ajustes_notifier.dart` (tema, vibração) | exemplar de jogo |
| `lib/jogos/desliza_numeros/` | criar | `_page`, `_notifier`, `_estado`, `_regras`, `widgets/` | **é o exemplar** |
| `lib/jogos/jogo_2048/` | criar | idem | `desliza_numeros/` |
| `lib/jogos/sudoku/` | criar | idem + `sudoku_gerador.dart` (Dart puro, usado via `Isolate.run`) | `desliza_numeros/` |
| `lib/jogos/jogo_da_velha/` | criar | idem | `desliza_numeros/` |
| `lib/jogos/memoria/` | criar | idem | `desliza_numeros/` |
| `test/hub/hub_regras_test.dart`, `test/jogos/*_regras_test.dart` | criar | R-05, R-06, R-09…R-13 | exemplar de teste |

Regras invioláveis tocadas: todas, Z1–Z9 (projeto novo).

## 7. Fases

### Fase 1 — Fundação
- Entrega: app abre com o fundo e a navegação inferior nos dois temas; Ajustes troca o tema e a vibração e persiste; telas Início e Recordes vazias.
- Arquivos: pubspec, analysis_options, fontes, `main`, `app`, `core/` inteiro, `rotas`, `ajustes/`, `catalogo/jogo_info.dart`.
- Verificação automática:
  - [x] `flutter analyze` sem problema
  - [ ] checador sem achado (0 achados reais; 77 R2 por conflito com `dart format` tall style do Dart 3.11 + 12 R13 falsos positivos em `ColorScheme` — aguardando decisão do dono)
  - [x] revisão de padrão sem achado pendente
  - [x] teste de `leitor_json` e `ajustes_repositorio` (com `ArmazenamentoLocal.criarEmMemoria`, pois `SharedPreferencesWithCache` não usa o mock legado `setMockInitialValues`)
- Teste manual (o dono marca):
  - [ ] alternar Sistema/Claro/Escuro em Ajustes, fechar e reabrir — R-02, R-16
  - [ ] botão com degrau no claro e contorno brilhante no escuro — R-03

### Fase 2 — Tela inicial + Desliza Números (exemplar)
- Entrega: tela inicial completa com catálogo, filtros, desafio do dia e sequência; Recordes funcionando; Desliza Números jogável de ponta a ponta. **Ao fim desta fase o dono aprova os arquivos de `desliza_numeros/` como exemplares** antes da Fase 3.
- Arquivos: `catalogo_jogos.dart`, `hub/`, `recordes/`, `jogos/desliza_numeros/`, testes do hub e do jogo.
- Verificação automática: as 3 de sempre + `flutter test` (R-05, R-06, R-09).
- Teste manual:
  - [ ] filtros, cartões "Em breve" não abrem — R-04, R-07
  - [ ] resolver um 3×3, ver o recorde no cartão e em Recordes — R-08, R-09
  - [ ] 8×8 desliza sem engasgar no aparelho mais fraco que você tiver

### Fase 3 — 2048, Memória e Jogo da Velha
- Entrega: os três jogáveis, com diálogo de resultado e recordes.
- Arquivos: `jogos/jogo_2048/`, `jogos/memoria/`, `jogos/jogo_da_velha/`, miniaturas, testes.
- Verificação automática: as 3 de sempre + `flutter test` (R-10, R-12, R-13; minimax testado contra todas as respostas possíveis).
- Teste manual:
  - [ ] 2048: travar o tabuleiro e ver "fim de jogo" — R-10
  - [ ] Velha no Difícil: tentar ganhar da CPU; 2 jogadores alternando — R-12
  - [ ] Memória: tocar rápido em 3 cartas não quebra o jogo — R-13

### Fase 4 — Sudoku
- Entrega: Sudoku com 3 dificuldades e solução única.
- Arquivos: `jogos/sudoku/`, miniatura, testes.
- Verificação automática: as 3 de sempre + teste gerando 20 jogos por dificuldade e conferindo unicidade e quantidade de casas dadas (R-11).
- Teste manual:
  - [ ] gerar um Difícil: a tela não trava enquanto gera — R-11
  - [ ] errar de propósito, ver conflito em vermelho, apagar — R-11
  - [ ] passada final em modo avião por todos os jogos — R-01, R-14, R-15

## 8. Bloqueios externos

- [ ] `flutter doctor --android-licenses` — quem: o dono, antes de rodar no Android.
- [ ] Baixar os `.ttf` das 4 fontes (Google Fonts, licença OFL) — eu baixo na Fase 1 se você autorizar o acesso à internet nesse passo; senão, o dono coloca em `assets/fonts/`.

## 9. Riscos

- **Riverpod é padrão novo para o dono** → o exemplar da Fase 2 fixa a forma; a revisão de padrão compara todo jogo novo com ele.
- **Gerar Sudoku Difícil com unicidade pode levar segundos em aparelho fraco** → roda em `Isolate.run` com indicador; se passar de ~2 s no teste, pré-gerar um lote ao abrir o jogo.
- **Brilho neon (sombras desfocadas) custa GPU** em tabuleiro 8×8 → brilho só em peças estáticas; medir com o Performance Overlay na Fase 2.
- **4 famílias de fonte aumentam o APK** (~1–1,5 MB) → só os pesos usados (ver pesquisa).
- **Checador herdado de projetos com GetX/setState** → falso positivo com Riverpod vira ajuste no `checar.json` ou aprendido em `docs/specs/aprendidos.md`.

## 10. Depois da v1 (fora desta spec)

- v2: Tubos de Cor, Blocos, Liga Cores (com gerador de fases).
- v3: Cobrinha e Quebra-Tijolos com `flame`.
- v4: restantes "Em breve", sons, retomar partida, ícone/splash, publicação.
- Online: só depois da publicação.
