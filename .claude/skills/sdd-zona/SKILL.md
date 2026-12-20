---
name: sdd-zona
description: Fluxo de spec-driven development do app Zona Off (coleção de minijogos offline em Flutter). Dimensiona a demanda (P, M, G), escreve pesquisa e spec em docs/specs/, implementa por fases e passa TODA mudança pelo ciclo de padrão (cartão + exemplar → checador mecânico → revisão por subagente limpo) antes de mostrar. Use quando o usuário invocar /sdd-zona, pedir para especificar, planejar, implementar ou retomar algo neste repositório (jogo novo, tela, tema, persistência), ou disser que o código não seguiu o padrão.
---

# SDD — Zona Off

O objetivo é entregar código que **já chega no padrão do projeto**, para o dono não ter que revisar a mesma coisa várias vezes. A spec alinha o *o quê* antes de escrever; o ciclo de padrão garante o *como*. O ciclo de padrão nunca se pula.

Tudo deste fluxo é versionado no próprio repositório: specs em `docs/specs/`, regras em `.claude/skills/sdd-zona/`.

## 0. Carregar o contexto (toda execução)

Leia, nesta ordem e por inteiro:

1. `docs/specs/aprendidos.md` — correções que o dono já fez. **Têm prioridade sobre o resto.**
2. `.claude/skills/sdd-zona/padrao.md` — cartão de regras, comandos, regras invioláveis, arquivos exemplares.
3. `docs/specs/ESTADO.md` — spec ativa e histórico.
4. `CLAUDE.md` da raiz.

Rode `git status` e `git log --oneline -5`.

## 1. Dimensionar

Diga em uma linha o tamanho escolhido e por quê. O dono pode trocar.

| Tamanho | Quando | Documentos | Fases |
|---|---|---|---|
| **P** | Ajuste localizado: até ~3 arquivos, sem chave nova de persistência, sem jogo novo | nenhum (uma linha no `ESTADO.md`) | 1, direto |
| **M** | Uma tela, um ajuste de jogo existente, um componente | `spec.md` curta | 1 a 3 |
| **G** | Jogo novo, várias telas, chave nova ou migração de persistência, mudança de tema/arquitetura, online | `pesquisa.md` + `spec.md` | por fase, com pausa |

Na dúvida, o maior. **Jogo novo é sempre G** (regras + gerador de fases + tela + miniatura + recorde). Persistência e online puxam para G.

## 2. Pesquisar (só G)

`references/pesquisar.md`. Somente leitura. Entrega: `docs/specs/<AAAA-MM-DD>-<slug>/pesquisa.md`.

## 3. Especificar (M e G)

`references/especificar.md`, a partir de `templates/spec.md`. Entrega: `docs/specs/<AAAA-MM-DD>-<slug>/spec.md`. Enxuta: requisitos com ID, chaves de persistência exatas, arquivos e ação, decisões, e **qual exemplar cada arquivo novo imita**. Mostre e espere aprovação.

## 4. Implementar com o ciclo de padrão

`references/implementar.md` + `references/revisar-padrao.md`. Por fase:

1. **Carregar o padrão**: cartão, aprendidos e o **exemplar** do tipo de artefato.
2. **Escrever.**
3. **Formatar** só os arquivos tocados: `dart format -l 160 <arquivos>`.
4. **Checar**: `python .claude/skills/sdd-zona/scripts/checar_padrao.py`. Corrija ou justifique cada achado.
5. **Revisar com subagente limpo** (prompt em `revisar-padrao.md`). Máximo 2 rodadas.
6. **Verificar**: `flutter analyze` (alvo: "No issues found!") e `flutter test`.
7. **Pausar** (M e G): o que mudou, o que o checador e o revisor pegaram, o que testar na tela.

Só mostre código depois dos passos 3 a 6.

## 5. Aprender com cada correção

Correção de padrão do dono (na conversa ou com `/sdd-zona aprendi: …`) vira registro **na hora** em `docs/specs/aprendidos.md`, e regra no `scripts/checar.json` se der para pegar por regex. Ver `references/aprender.md`.

## Atalhos

- `/sdd-zona retomar` — `ESTADO.md` → spec ativa → `git status`/`git log -5` → primeiro item não marcado.
- `/sdd-zona status` — specs de `docs/specs/` com tamanho, status e próxima ação.
- `/sdd-zona jogo <nome>` — atalho para um jogo novo (G): a pesquisa começa pela prévia em `docs/previas/` e pela checklist de jogo novo do `padrao.md`.

## Travas

- **Escopo (R1):** padrão vale para o código da tarefa; não reformate o que já existia.
- **Sem push, build de release, assinatura ou mudança de dependência fora da spec** sem pedido explícito. Commit: só quando o dono pedir; sugira a mensagem ao fim de cada fase.
- **Offline primeiro:** nada de rede, fonte ou imagem baixada em tempo de execução, enquanto uma spec "online" não for aprovada.
- **Nome e arte próprios:** mecânica de gênero pode; nome, personagem, arte ou nível de jogo existente não.
- Tudo em português do Brasil. Identificadores e literais técnicos ficam como estão.
