---
tipo: spec
tamanho: M
status: implementada   # decisões tomadas pelo dono em 2026-12-21 (R2 mantida + preserve)
data: 2026-12-21
branch: main
commit_base: 32edaef
pesquisa: -
---

# Ajustes de padrão e de documentação antes da v4

## 1. Objetivo

Deixar a base pronta para a v4: o checador de padrão volta a rodar no Windows, a regra R2 passa a valer de verdade (com o `dart format` preservando a vírgula final) e as specs voltam a descrever o que o app faz. Quem joga não vê diferença; quem desenvolve para de acumular dívida silenciosa.

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | `checar_padrao.py` roda no Windows sem `PYTHONUTF8=1`: `subprocess.run(..., encoding="utf-8", errors="replace")` em `rodar_git`, e saída `None` tratada como vazia | rodar o checador com `--base 3eb3938~1` no PowerShell e no Git Bash |
| R-02 | `analysis_options.yaml` ganha `formatter: { page_width: 160, trailing_commas: preserve }` | `dart format` em arquivo com vírgula final não junta a chamada numa linha |
| R-03 | Passada mecânica única: os 251 achados R2 de todo `lib/` e `test/` corrigidos (vírgula final + `dart format`) | checador com `--base 3eb3938~1` → 0 achados R2 |
| R-04 | Os 12 falsos positivos de R13 em `ColorScheme` (anotados na v1) conferidos: se ainda aparecerem, regra ajustada no `checar.json` | checador → 0 R13 falso |
| R-05 | `padrao.md` atualizado: comando de format passa a ser `dart format <arquivos>` (largura vem do `analysis_options`), R2 cita o aprendido #2 | leitura |
| R-06 | Spec do Blocos atualizada: R-05 descreve o arraste direto da bandeja, peça flutuante com deslocamento, sensibilidade acelerada (1.40× X / 1.58× Y, offset 96 px), prévia ao vivo das linhas/colunas a limpar e animação de destaque (280 ms) + saída (240 ms) | leitura + checklist manual da spec |
| R-07 | Spec v1: item "checador sem achado" e bloqueio `flutter doctor --android-licenses` resolvidos/marcados (o app já roda no aparelho) | leitura |
| R-08 | `flutter analyze` e os 56 testes continuam verdes; nenhum comportamento muda | `flutter analyze`, `flutter test` |

## 3. Fora de escopo

- Qualquer mudança de comportamento de jogo.
- Validação manual dos jogos da v2/v3 (é do dono; ver `docs/specs/2026-12-21-plano-v4/plano.md`, Etapa 1).
- Outros achados de padrão além de R2/R13 (se a passada revelar algo, anota como próxima tarefa P).

## 4. Decisões

- Manter R2 e configurar o formatter com `trailing_commas: preserve` — decisão do dono (aprendido #2). Descartado: abrandar R2 para o estilo tall.
- Passada de formatação em **commit próprio** (`style: aplica R2 em todo o código`), separado da correção do checador, para o diff de lógica ficar legível. Exceção explícita à R1.
- Correção da vírgula por script de apoio (no scratchpad, não versionado) que usa a saída do checador; depois `dart format` nos arquivos tocados. Conferir à mão as chamadas `EdgeInsets.fromLTRB` e de um único posicional (exceções da R2).

## 5. Persistência

Nenhuma.

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `.claude/skills/sdd-zona/scripts/checar_padrao.py` | editar | encoding UTF-8 no `subprocess.run`; tratar saída vazia | — |
| `.claude/skills/sdd-zona/scripts/checar.json` | editar (se R-04 pedir) | ajuste do R13 para `ColorScheme` | — |
| `analysis_options.yaml` | editar | bloco `formatter` | — |
| `lib/**/*.dart`, `test/**/*.dart` | editar | só vírgula final + format (R-03) | aprendido #2 |
| `.claude/skills/sdd-zona/padrao.md` | editar | comando de format e nota na R2 | — |
| `docs/specs/2026-12-20-blocos/spec.md` | editar | R-05 e checklist manual | — |
| `docs/specs/2026-12-20-app-base-v1/spec.md` | editar | marcar itens resolvidos | — |

Regras invioláveis tocadas: nenhuma (só formatação e ferramenta).

## 7. Execução única

1. Corrigir o checador (R-01) e rodar com `--base 3eb3938~1` para ter a lista de referência.
2. Ligar o `formatter` (R-02); rodar `dart format lib test` e conferir que **nada** muda ainda (preserve não reformata o que já está sem vírgula).
3. Aplicar vírgulas (R-03), `dart format lib test`, rodar o checador até 0 R2.
4. R-04, R-05, R-06, R-07.
5. Verificação:
   - [x] `flutter analyze` — No issues found!
   - [x] checador `--base 3eb3938~1` sem achado
   - [x] revisão de padrão por subagente limpo (amostra: exemplar Desliza Números + Blocos) — 0 achados nas linhas alteradas; 35 R2 pré-existentes anotados como pontos cegos do regex do checador
   - [x] `flutter test` — 56 passando
6. Commits sugeridos: `fix: checador de padrao roda no Windows`, `style: aplica R2 em todo o codigo`, `docs: atualiza specs do Blocos e da v1`. Push liberado pelo aprendido #1.

- Teste manual (o dono marca):
  - [ ] abrir o app e passar por 2 ou 3 jogos para confirmar que nada mudou

## 8. Bloqueios externos

- Nenhum.

## 9. Riscos

- **Diff gigante esconder mudança de lógica** → commit só de estilo, revisado por `git diff --stat` + `flutter test`; nenhum outro arquivo no mesmo commit.
- **`trailing_commas: preserve` não suportado** pela versão do formatter → Dart 3.11 suporta (opção existe desde o 3.8); se `dart format` reclamar, parar e avisar o dono.
