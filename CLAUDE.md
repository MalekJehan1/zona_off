# Zona Off

App Flutter com uma coleção de minijogos que funcionam **offline** (online pode vir depois). Pessoal, sem relação com projetos de trabalho.

## Como trabalhar aqui

- Toda mudança passa pelo fluxo **`/sdd-zona`** (`.claude/skills/sdd-zona/SKILL.md`): dimensionar → (pesquisa) → spec → implementar com ciclo de padrão. Não use outros fluxos de SDD instalados na máquina para este repositório.
- Padrão de código, regras invioláveis, comandos e arquivos exemplares: `.claude/skills/sdd-zona/padrao.md`.
- Specs, estado e aprendidos: `docs/specs/` (versionados). Comece por `docs/specs/ESTADO.md`.
- Prévias HTML de referência visual e de regra de jogo: `docs/previas/` (claro = `estilo-brinquedo-claro.html`, escuro = `estilo-neon-escuro.html`).

## Comandos

- `flutter analyze` — tem que dar "No issues found!"
- `dart format -l 160 <arquivos tocados>`
- `flutter test`
- `python .claude/skills/sdd-zona/scripts/checar_padrao.py`

## Nunca sem pedido explícito

Push, build de release, assinatura, mudança de dependência fora da spec, acesso à rede pelo app.
