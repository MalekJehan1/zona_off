# Implementar

Vale para P, M e G. O que muda por tamanho é só a pausa: P entrega no fim; M e G pausam a cada fase.

## Antes da primeira edição

1. `git status` — mudança não commitada que não é da tarefa: pergunte antes (o checador mistura as linhas).
2. Anote o commit de partida (`git rev-parse --short HEAD`) no cabeçalho da spec (`commit_base`).
3. `flutter analyze` e `flutter test` — anote o que já falhava (o alvo é zero).
4. Crie tarefas para as fases da spec.

## Para cada fase

1. **Carregar o padrão** (`revisar-padrao.md`, seção 1), mesmo que já tenha lido na fase anterior.
2. **Conferir o estado:** os arquivos que a fase altera ainda são o que a spec supôs? Se divergiu, pare e diga o quê.
3. **Escrever.** Procure o componente/regra que já existe antes de criar. Siga a spec na intenção: ajuste cosmético não precisa perguntar; lógica, arquitetura, chave de persistência ou pacote novo precisa.
4. **Formatar** só os arquivos tocados: `dart format -l 160 <arquivos>`.
5. **Ciclo de padrão** (`revisar-padrao.md`, seções 2 e 3).
6. **Verificar:** `flutter analyze` sem nenhum problema, `flutter test` passando, e os greps das regras invioláveis que a fase toca. Erro: até 2 tentativas; depois, leve ao dono.
7. **Marcar** na spec os itens automáticos que passaram (`- [x]`). Itens manuais só o dono marca.
8. **Pausa (M e G):**

```
Fase <N> — <nome> pronta para revisão.

Mudou:
- <arquivo>: <o quê, em uma linha>

Verificação:
- analyze: <No issues found! | problemas>
- testes: <N passaram | falhas>
- regras invioláveis: <Z1, Z3… conferidas>

Padrão:
- checador: <N achados corrigidos (regras) | ok>
- revisor: <N achados corrigidos (regras) | SEM ACHADOS>
- dúvidas de padrão: <lista ou nenhuma>

Para você testar (claro e escuro):
- [ ] <cenário — R-xx>

Commit sugerido: <tipo>: <mensagem>
Próxima: Fase <N+1> — <nome>.
```

Se o dono pedir para encadear fases, pule só a espera; ciclo de padrão e verificação continuam em todas.

## Ao terminar

- Verificação final: format, `checar_padrao.py --base <commit_base>`, analyze, testes.
- Spec `status: implementada`; linha no `docs/specs/ESTADO.md`.
- Atualize `padrao.md` se a spec criou exemplar, componente ou regra nova.
- Correção de padrão do dono ainda não registrada: registre agora (`aprender.md`).

## Tamanho P

Carregar padrão → escrever → formatar → ciclo de padrão → verificar → entregar com o bloco "Padrão". Uma linha no `ESTADO.md`.
