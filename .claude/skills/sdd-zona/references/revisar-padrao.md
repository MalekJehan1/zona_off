# Ciclo de padrão — o passo que nunca se pula

Quem escreveu o código é o pior revisor dele. Por isso o ciclo tem uma parte mecânica (script) e uma parte feita por um **subagente que começa do zero**, só com o diff e as regras.

## 1. Antes de escrever

Para cada tipo de artefato da fase (tela, notifier, estado, regras, componente, repositório):

1. Leia inteiro o **exemplar** da tabela do `padrao.md`.
2. Releia `docs/specs/aprendidos.md`.
3. Releia `padrao.md` (regras R, invioláveis Z, checklist de jogo novo).

## 2. Checagem mecânica

Depois de formatar só os arquivos tocados:

```bash
python .claude/skills/sdd-zona/scripts/checar_padrao.py            # diff contra HEAD + arquivos novos
python .claude/skills/sdd-zona/scripts/checar_padrao.py --base <ref>  # várias fases/commits
```

- Corrija **todos** os achados. "(confira)" é heurístico: corrija ou anote em uma linha por que é falso positivo.
- Falso positivo que se repete vira ajuste no `checar.json` ou no script — avise o dono, não ajuste em silêncio.

## 3. Revisão por subagente limpo

Subagente `general-purpose`, sem a conversa, com:

```
Você é revisor de padrão de código do app Flutter Zona Off. Não implemente nada e não edite arquivos.

Raiz: <caminho da raiz>.
Leia por inteiro, nesta ordem:
1. docs/specs/aprendidos.md — erros que o dono já corrigiu; são os mais importantes.
2. .claude/skills/sdd-zona/padrao.md — regras R1–R17, invioláveis Z1–Z9, checklist de jogo novo, exemplares.
3. O arquivo exemplar de cada tipo de artefato alterado.

Rode `git -C <raiz> diff HEAD -- '*.dart'` e `git -C <raiz> ls-files --others --exclude-standard -- '*.dart'` (leia os novos inteiros).

Revise SÓ linhas adicionadas ou alteradas (R1). Verifique cada regra R, cada Z e cada aprendido. Atenção especial a:
- nomes: verbo em português terminado em -ar, prefixo semântico, booleano sem bl/is, lista no singular;
- lógica de jogo fora do *_regras.dart, ou *_regras.dart com Flutter/Riverpod;
- cor/fonte fora do tema; persistência fora do repositório; chave fora de chaves.dart;
- componente reescrito quando já existe em core/componentes (confira com grep antes de afirmar);
- forma diferente do exemplar (ordem dos membros, como o Notifier troca o estado, como a tela lê o provider).

Responda em português, uma linha por achado:
<arquivo>:<linha> | <regra (R6, Z3, aprendido #2…)> | <o que está errado> | <como deveria ficar>
Sem achados: responda exatamente SEM ACHADOS. Só padrão: sem elogio, resumo ou bug de lógica.
```

Corrija cada achado. Discordou: não ignore, leve para a pausa como "dúvida de padrão" com o argumento. Rode o script de novo. Correção grande: segunda rodada do subagente. **Máximo 2 rodadas.**

## 4. No resumo da pausa

```
Padrão:
- checador: <N> achados corrigidos (<regras>), <M> falsos positivos anotados
- revisor: <N> achados corrigidos (<regras>)
- dúvidas de padrão para você decidir: <lista ou "nenhuma">
```
