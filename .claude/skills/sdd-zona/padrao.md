# Padrão do Zona Off

**Ordem de autoridade:** `docs/specs/aprendidos.md` > este arquivo > o código que já existe. Código antigo não é exemplo: imite o **arquivo exemplar** da tabela no fim.

## Projeto

App de minijogos offline. Pacote Dart `zona_off`. Flutter 3.41.9 global (sem fvm). Android e iOS, só retrato. Modo claro = estilo **Brinquedo**; modo escuro = estilo **Neon** (prévias em `docs/previas/`).

| O quê | Comando |
|---|---|
| Analyze | `flutter analyze` → **"No issues found!"** (baseline zero, sempre) |
| Format | `dart format <só os arquivos tocados>` (largura 160 e `trailing_commas: preserve` vêm do `analysis_options.yaml`) |
| Testes | `flutter test` — toda regra de jogo tem teste; tela é validada à mão |
| Padrão | `python .claude/skills/sdd-zona/scripts/checar_padrao.py` (compara com HEAD; `--base <ref>` para várias fases) |

## Arquitetura

```
lib/
  main.dart, app.dart
  core/tema/          ThemeData claro/escuro + ThemeExtension<CoresJogo> (único lugar com Color(0x…))
  core/componentes/   botões, cartões, pílulas, cabeçalho de jogo, diálogo de resultado
  core/persistencia/  armazenamento_local (único que toca SharedPreferences), leitor_json, chaves, repositórios
  core/rotas/         GoRouter
  catalogo/           JogoInfo + catalogo_jogos.dart (lista única de jogos)
  hub/ recordes/ ajustes/
  jogos/<jogo>/       <jogo>_page, <jogo>_notifier, <jogo>_estado, <jogo>_regras, widgets/
test/                 espelha lib/
```

- **Riverpod 3 sem geração de código.** Estado em `Notifier` + `NotifierProvider` (`.autoDispose` nas partidas). Estado imutável com `copyWith`. Tela é `ConsumerWidget`; `ConsumerStatefulWidget` só com `AnimationController`/`Timer`.
- **Regras em Dart puro** (`<jogo>_regras.dart`, métodos estáticos, sem Flutter/Riverpod). O Notifier só orquestra: chama a regra, troca o estado, grava recorde, vibra.
- **Pacotes permitidos:** `flutter_riverpod`, `go_router`, `shared_preferences` (`flame` a partir da v3; `flame_audio` a partir da v4). Outro pacote: perguntar e registrar na spec.

## Regras de código

Coluna "Como pega": **auto** = o checador detecta; **revisão** = só o revisor pega.

| # | Regra | Como pega |
|---|---|---|
| R1 | Padrão só no código da tarefa. Não reformate, não renomeie o que já existia | revisão |
| R2 | Vírgula final em todo argumento **nomeado**, mesmo único. Exceção: um único posicional e `EdgeInsets.fromLTRB` (ver aprendido #2; `trailing_commas: preserve` no `analysis_options.yaml`) | auto (parcial) |
| R3 | Linha vazia entre blocos lógicos, depois de guarda (`if … { return; }`) e depois de atribuição de várias linhas | auto (parcial) |
| R4 | `if` sempre com `{}`. Exceção: `if` dentro da árvore de widgets ou de literal de coleção | auto |
| R5 | Função/método começa com verbo em português terminado em **-ar** (`moverPeca`, `gerarTabuleiro`, `salvarRecorde`). Exceções: `get`/`set`, getters, `build…` que retorna Widget, métodos do framework | auto (parcial) |
| R6 | Nome sem ambiguidade: sem sigla inventada, sem jargão inglês (`Temp`, `Flag`, `Helper`), preposição certa | revisão |
| R7 | Literal `double` sempre com ponto: `10.0`, `EdgeInsets.all(8.0)` | auto |
| R8 | Prefixo semântico: `qt` `vl` `nr` `ds` `cd` `nm` `dt` `id`, `lista` + singular (`listaPeca`). Booleano sem prefixo, pelo sentido (`resolvido`, `podeMover`, `estaSelecionada`). **Nunca `bl…` nem `is…`** | auto (parcial) |
| R9 | Sem arrow function (`=>`) em Notifier, regras e repositórios. Na árvore de widgets pode | auto |
| R10 | Callback é método da classe; nada de lógica inline nem função local dentro do `build()` | auto (parcial) |
| R11 | `build()` é o último método da classe | auto |
| R12 | `super.key` é o primeiro parâmetro do construtor | auto |
| R13 | Callback por lambda (`onTap: () => _tocarPeca(ref, indice)`), nunca por referência, e é o **primeiro** argumento | auto (parcial) |
| R14 | Privado (`_`) quando não é usado fora | revisão |
| R15 | Tipo explícito em variável local quando não é óbvio pela direita. Sem `var` | auto (parcial) |
| R16 | Comentário só quando o código não diz sozinho: uma linha, verbo + consequência, sem ponto final | revisão |
| R17 | Sem getter booleano que só embrulha um `==` | auto (parcial) |

```dart
// R2/R7 — Bom
SizedBox(
  height: 10.0,
)

// R8 — Bom
final bool resolvido = DeslizaNumerosRegras.verificarResolvido(listaPeca);
final List<int> listaPeca = [];

// R9 — Notifier: Bom
void moverPeca(int indice) {
  if (state.resolvido) {
    return;
  }

  state = state.copyWith(listaPeca: DeslizaNumerosRegras.moverFileira(state.listaPeca, indice, state.qtLado));
}

// R13 — Bom
onTap: () => _tocarPeca(ref, indice),
```

## Regras invioláveis

| # | Regra | Como pega |
|---|---|---|
| Z1 | Cor e fonte só pelo tema: `colorScheme`, `extension<CoresJogo>()!`, `textTheme`. `Color(0x…)` só em `lib/core/tema/` | auto |
| Z2 | Import sempre `package:zona_off/…` | auto |
| Z3 | `SharedPreferences` só em `core/persistencia/armazenamento_local.dart`; chaves só em `chaves.dart`; toda chave nova entra na spec com o JSON exato e não muda de formato sem migração (`versao_dados`) | auto + revisão |
| Z4 | Só pacotes da lista permitida | auto |
| Z5 | JSON lido só por `leitor_json.dart` (`lerInt`, `lerBool`, `lerString`, `lerMapa`); nunca `as int` nem `?? 0` espalhado | auto |
| Z6 | `*_regras.dart` é Dart puro (sem import de Flutter/Riverpod) e tem teste | auto + revisão |
| Z7 | Offline: nenhuma rede, `google_fonts` ou imagem remota | auto + revisão |
| Z8 | Jogo novo só por pasta `lib/jogos/<jogo>/` + entrada no catálogo; nada de `if (id == …)` fora do catálogo | revisão |
| Z9 | Componente visual repetido entre jogos vai para `core/componentes/` antes do segundo uso | revisão |

## Checklist de jogo novo (G)

1. Regras em Dart puro com teste (inclui o gerador de fases/tabuleiros e a garantia de solução, se houver).
2. Estado imutável + Notifier `.autoDispose`.
3. Tela usando `cabecalho_jogo`, `cartao_tabuleiro`, `botao_jogo` e `dialogo_resultado`.
4. Miniatura em `hub/miniaturas/` funcionando nos dois temas.
5. Chave de recorde em `chaves.dart` + método no `RecordeRepositorio` + linha na tela Recordes.
6. Entrada no `catalogo_jogos.dart` (sai de "Em breve").
7. Conferido no claro e no escuro, em modo avião.

## Arquivos exemplares

Criados na Fase 2 da spec `2026-12-20-app-base-v1`. Até lá, siga a spec.

| Artefato | Exemplar |
|---|---|
| Tela de jogo | `lib/jogos/desliza_numeros/desliza_numeros_page.dart` |
| Notifier | `lib/jogos/desliza_numeros/desliza_numeros_notifier.dart` |
| Estado | `lib/jogos/desliza_numeros/desliza_numeros_estado.dart` |
| Regras | `lib/jogos/desliza_numeros/desliza_numeros_regras.dart` |
| Teste de regras | `test/jogos/desliza_numeros_regras_test.dart` |
| Componente | `lib/core/componentes/botao_jogo.dart` |
| Repositório | `lib/core/persistencia/recorde_repositorio.dart` |
