# Aprendidos — Zona Off

Correções de padrão feitas pelo dono. **Têm prioridade sobre o `padrao.md`.** Formato em `.claude/skills/sdd-zona/references/aprender.md`.

## #1 — Commit e push ao concluir cada fase ou jogo (2026-12-20)

O dono autorizou explicitamente fazer commit e push ao finalizar cada fase ou jogo verificado ("pode ir fazendo commit e push, anota isso"). Não é necessário esperar novo pedido para commitar/subir entregas prontas e verdes (`flutter analyze` + `flutter test` + checador/revisão).

## #2 — R2 vale de verdade: vírgula final em todo argumento nomeado, com o formatter preservando (2026-12-21)

O dono manteve a R2 em vez de abrandá-la para o estilo "tall" do `dart format` (Dart 3.11), que tira a vírgula quando a chamada cabe numa linha. Para o formatter não desfazer a regra, `analysis_options.yaml` usa `formatter: trailing_commas: preserve`. O código antigo foi (ou será) acertado numa passada mecânica única, com aval explícito do dono — exceção pontual à R1.

```dart
// Ruim
const SizedBox(height: 12.0),

// Bom
const SizedBox(
  height: 12.0,
),
```

## #3 — Perguntar decisões em formato de diálogo (2026-12-21)

Sempre que houver decisões de produto, arquitetura ou opções em aberto para o dono escolher, apresentar em formato de diálogo interativo de múltipla escolha (`ask_question`), e não apenas em texto solto no chat.
