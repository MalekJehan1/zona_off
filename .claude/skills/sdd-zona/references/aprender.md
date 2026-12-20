# Aprender com cada correção do dono

Correção de **padrão** (nome, estrutura, onde a lógica mora, componente que devia ser reaproveitado, formatação) vira registro na hora, em `docs/specs/aprendidos.md`. Sem registro, o erro volta na próxima sessão.

Gatilhos: o dono aponta um problema de padrão; reescreve um trecho seu e o diff mostra a diferença de forma; ou usa `/sdd-zona aprendi: <correção>`.

Bug ou regra de jogo não entra aqui: vai para a spec ou para o `ESTADO.md`.

## Formato

```markdown
## #<n> — <regra curta e afirmativa> (<AAAA-MM-DD>)

<uma ou duas frases: o porquê, nas palavras do dono quando possível>

```dart
// Ruim
<trecho>

// Bom
<trecho>
```
```

Numere em sequência. Se refina uma entrada existente, **atualize-a**. Se contradiz o `padrao.md`, o aprendido vale; pergunte ao dono se o `padrao.md` deve mudar também.

## Se der para pegar por regex

Adicione em `.claude/skills/sdd-zona/scripts/checar.json`:

```json
{"id": "A<n>", "regex": "<padrão>", "msg": "<regra curta> (aprendido #<n>)", "arquivos": "<regex de caminho, opcional>", "linha_crua": false}
```

`linha_crua: true` quando o regex precisa ver conteúdo de strings (imports); por padrão o script apaga strings e comentários antes de comparar. Teste: o checador tem que acusar o "Ruim" e não o "Bom".

Feche com: "Registrei como aprendido #<n>" (+ "e regra no checador").
