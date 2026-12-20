---
tipo: pesquisa
data: 2026-12-20
---

# Pesquisa — app base v1 (projeto novo)

## Pedido

App de celular com vários minijogos para jogar offline, inspirado na coleção do Numpuz (o dono mostrou a tela inicial com 14 jogos). Online pode vir depois. Visual escolhido: **estilo 1 "Brinquedo" no modo claro e estilo 2 "Neon Noturno" no modo escuro**. A v1 entrega a base do app + 5 jogos simples.

## O que já existe

Não há código Flutter. Existem **prévias HTML interativas** que valem como referência de visual e de regra de jogo (não de código):

- `docs/previas/estilo-brinquedo-claro.html` — estilo 1 (claro). Tokens no bloco `:root` e regras de cada jogo no `<script>`.
- `docs/previas/estilo-neon-escuro.html` — estilo 2 (escuro). Tokens no bloco `/* ===== tema: Neon Noturno ===== */`.

Regras de jogo já validadas nas prévias (testadas por script em 2026-12-20):

| Jogo | Regra pronta na prévia | Lacuna para a v1 |
|---|---|---|
| Desliza Números | embaralhar por movimentos válidos a partir do resolvido (sempre solúvel); deslizar fileira inteira; recorde por tamanho | nenhuma |
| 2048 | deslizar/mesclar por linha; nova peça 90% "2" / 10% "4" | **não detecta fim de jogo nem vitória** |
| Sudoku | gerador por padrão + embaralhamento de linhas/colunas/dígitos; vitória por regras | **não garante solução única**; sem dificuldade |
| Jogo da Velha | CPU: ganhar > bloquear > centro > aleatório | sem dificuldade nem 2 jogadores |
| Memória | 8 pares, trava 0,7 s no erro, recorde = menos jogadas | nenhuma |

## Tokens visuais (extraídos das prévias)

**Claro — Brinquedo:** fundo `#FFF8F1` com manchas radiais rosa `#FFE0EC`, lilás `#E3DCFF`, menta `#D8F6EC`; tinta `#2B2140` / `#6F6690`; linha `#ECE6F7`; coral `#FF6B5B`/`#E04A3A`, violeta `#7B5CFF`/`#5A3DE0`, menta `#22C993`/`#12A477`, sol `#FFBF2E`/`#E09A00`, céu `#34AAFF`/`#1585D8`, rosa `#FF5FA8`/`#DB3A86`. Fontes Fredoka (títulos) + Nunito (texto). Botão com "degrau" inferior (sombra sólida 5 px da cor escura) que afunda ao toque.

**Escuro — Neon:** fundo `#0B0920` com grade ciano 5% a cada 22 px e brilhos radiais magenta/ciano; superfície `#15122F`, borda `#2E2862`; tinta `#EEF0FF` / `#8B88B8`; ciano `#22E6FF`, magenta `#FF3CAC`, lima `#B6FF3C`, violeta `#A855FF`. Fontes Chakra Petch (títulos, caixa alta) + Inter (texto). Contorno de 1,5 px + brilho (sombra desfocada da mesma cor) no lugar do degrau.

## Ambiente

- Flutter 3.41.9 / Dart 3.11.5 global em `C:/src/flutter`, **sem fvm**. Android SDK 36; `flutter doctor` pede `flutter doctor --android-licenses`.
- Repositório `C:/dev/zona_off`, privado no GitHub. O commit inicial (fluxo, padrão, prévias e esta spec) é a base do checador.

## Regras do padrão que o pedido toca

Todas as invioláveis (Z1–Z9) do `.claude/skills/sdd-zona/padrao.md` nascem aqui: offline, cor/fonte só pelo tema, persistência só por repositório, chaves na spec, catálogo único, import `package:`.

## EM ABERTO

Nada. As decisões de local, padrão, estado e escopo foram tomadas pelo dono em 2026-12-20.
