---
tipo: spec
tamanho: <M | G>
status: rascunho   # rascunho → aprovada → implementada
data: <AAAA-MM-DD>
branch: <branch>
commit_base: <hash curto do HEAD ao começar>
pesquisa: <caminho da pesquisa.md ou ->
---

# <Título>

## 1. Objetivo

<2 a 4 frases: o que muda para quem joga e por quê.>

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | <comportamento observável> | <teste de regras / tela no claro e no escuro / grep> |

## 3. Fora de escopo

- <o que parece fazer parte mas não entra>

## 4. Decisões

- <decisão> — <por quê, em uma linha>. Descartado: <qual>.

## 5. Persistência (só se houver)

<chave nova em chaves.dart + JSON exato; migração se mudar formato existente.>

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `lib/jogos/<jogo>/<jogo>_regras.dart` | criar | … | `desliza_numeros_regras.dart` |

Regras invioláveis tocadas: <Z1, Z3…>.

## 7. Fases (G) — ou execução única (M)

### Fase 1 — <nome>
- Entrega: <o que fica testável>
- Arquivos: <subconjunto da tabela 6>
- Verificação automática:
  - [ ] `flutter analyze` — No issues found!
  - [ ] checador sem achado
  - [ ] revisão de padrão sem achado pendente
  - [ ] `flutter test` (<R-xx>)
- Teste manual (o dono marca):
  - [ ] <cenário — R-01> (claro e escuro)

## 8. Bloqueios externos

- [ ] <asset, conta, licença… — quem — antes da Fase N>

## 9. Riscos

- <o que pode dar errado e como percebemos>
