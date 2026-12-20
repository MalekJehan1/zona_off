# Especificar (M e G)

Entrega: `docs/specs/<AAAA-MM-DD>-<slug>/spec.md`, a partir de `templates/spec.md`. Sem editar código até a aprovação.

## Princípios

- **Enxuta.** M: até ~120 linhas; G: até ~300. O que não é lido não alinha nada.
- **Sem código inteiro.** Arquivo, ação e intenção. Código só onde a forma é a decisão: JSON de persistência, assinatura pública nova, fórmula de pontuação, algoritmo de geração.
- **Padrão explícito:** todo arquivo novo diz qual exemplar imita.
- **Requisitos com ID** (`R-01`…), cada um testável.
- **Zero pergunta aberta** na versão aprovada.
- **Bloqueios externos** separados (asset que o dono precisa fornecer, conta de loja, licença…).

## Passos

1. Leia a `pesquisa.md` (G) ou o código envolvido (M), com o padrão e os aprendidos carregados.
2. Mais de um caminho viável: 2 opções em poucas linhas, com recomendação. Espere a escolha.
3. G: fases entregáveis sozinhas, na ordem regras → estado/notifier → tela → ligação (catálogo, recorde, miniatura).
4. Escreva pelo template.
5. Mostre e peça aprovação. Aprovada: `status: aprovada` e linha no `docs/specs/ESTADO.md`.
