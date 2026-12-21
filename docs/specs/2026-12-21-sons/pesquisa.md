---
tipo: pesquisa
tamanho: G
data: 2026-12-21
commit_base: 11ddf1d
---

# Pesquisa — Sons (v4, Etapa 3)

## 1. Pedido

Adicionar efeitos sonoros curtos e leves aos minijogos do Zona Off (100% offline, embutidos no app), com ajuste liga/desliga na tela de Ajustes e serviço único reutilizável para os 10 jogos atuais e os 5 jogos novos da Etapa 4.

## 2. O que já existe e pode ser reaproveitado

- **Serviço de feedback existente (exemplar direto):**
  - `lib/core/feedback/vibracao.dart:1-33` — `Vibracao` recebe `bool Function() _verificarAtivo` e é exposto por `vibracaoProvider`, lendo `ref.read(ajustesProvider).vibrar`. Todo jogo já chama `vibrarLeve()` / `vibrarSucesso()`.
- **Pontos exatos de chamada nos 10 jogos** (onde hoje há `vibracaoProvider`):
  - `lib/jogos/blocos/blocos_notifier.dart:132,170,189,273`
  - `lib/jogos/cobrinha/cobrinha_notifier.dart:100,118,149`
  - `lib/jogos/desliza_numeros/desliza_numeros_notifier.dart:127,172`
  - `lib/jogos/jogo_2048/jogo_2048_notifier.dart:79,92`
  - `lib/jogos/jogo_da_velha/jogo_da_velha_notifier.dart:44,96`
  - `lib/jogos/liga_cores/liga_cores_notifier.dart:106,132,168`
  - `lib/jogos/memoria/memoria_notifier.dart:56,98`
  - `lib/jogos/quebra_tijolos/quebra_tijolos_notifier.dart:36,71,95,107,116`
  - `lib/jogos/sudoku/sudoku_notifier.dart:123,154`
  - `lib/jogos/tubos_de_cor/tubos_de_cor_notifier.dart:40,52,68,83,104`
- **Ajustes e persistência:**
  - `lib/core/persistencia/ajustes_repositorio.dart:7-64` — `AjustesDados` grava `{ "ds_modo_tema": "...", "vibrar": true }` em `Chaves.ajustes`. Novo campo booleano (ex.: `"som_ativo": true` ou `"som": true`) pode ter valor padrão `true` na leitura via `LeitorJson.lerBool`, sem quebrar instalações antigas e sem exigir migração de `versao_dados`.
  - `lib/ajustes/ajustes_notifier.dart:5-71` — `AjustesEstado` + `AjustesNotifier` com `alternarVibracao()`.
  - `lib/ajustes/ajustes_page.dart:49-166` — já tem `_montarCartaoLinha` e `_montarInterruptor` prontos para receber o novo interruptor "Sons" logo abaixo de "Vibração".
- **Dependências e assets atuais:**
  - `pubspec.yaml:36-41` — já inclui `flame: ^1.38.2` (mas **não** tem `flame_audio` nem `audioplayers`).
  - `assets/` — contém apenas `assets/fonts/` (com `.ttf` e `OFL.txt`). Não há seção `assets:` habilitada no `pubspec.yaml` ainda.
- **Inicialização:**
  - `lib/main.dart:7-14` — inicializa `WidgetsFlutterBinding`, trava retrato e cria `ArmazenamentoLocal` antes do `runApp`.

## 3. Regra/mecânica e lacunas encontradas

1. **Dependência nova (Z4):** não existe reprodução de áudio em Flutter puro nem no pacote `flame` base. É necessário adicionar `audioplayers` ou `flame_audio` (e registrar na spec antes de instalar).
2. **Origem e licença dos arquivos de som (Z7):** arquivos de áudio precisam estar embutidos em `assets/sons/` e listados no `pubspec.yaml` (nada baixado em tempo de execução). Nenhuma biblioteca externa de som está presente hoje.
3. **Eventos mínimos:** proposta do plano: `tocar/mover`, `acerto/limpar`, `vitoria`, `derrota` (4 arquivos curtos, reaproveitáveis em todos os jogos).
4. **Concorrência de áudio em jogos rápidos (Quebra-Tijolos, Cobrinha, Memória):** tocar vários cliques em sequência exige cuidado para não bloquear a UI, não acumular players abertos e não quebrar se a plataforma/emulador falhar ao inicializar áudio (tratamento de erro silencioso ou fallback).
5. **Ajuste compatível com JSON antigo:** quem já tem `"ajustes"` salvo sem o campo novo recebe padrão (`true` ou `false`), sem perda do tema nem da vibração.
6. **Diferenciação entre vitória e derrota:** hoje vários jogos chamam `vibrarSucesso()` tanto ao vencer quanto ao perder (`blocos_notifier.dart:273`, `cobrinha_notifier.dart:149`, `jogo_2048_notifier.dart:92`, `quebra_tijolos_notifier.dart:116`). Ao adicionar som, cada Notifier deve distinguir `tocarVitoria()` de `tocarDerrota()` (e `tocarAcerto()` em limpeza/comida/ponto/par).
7. **Sem som de teste automatizado no CI/host:** `SomServico` precisa ser testável sem hardware de áudio (ex.: abstração/função injetável ou checagem do flag `somAtivo` + cobertura de `AjustesRepositorio`).

## 4. Impacto em persistência (chaves novas)

- **Nenhuma chave nova.**
- Alteração retrocompatível na chave existente `"ajustes"`:
  ```jsonc
  { "ds_modo_tema": "sistema", "vibrar": true, "som": true }
  ```
- Leitura via `LeitorJson.lerBool(mapa, 'som', padrao: true)` (se ausente em instalações antigas, assume o padrão escolhido). Sem mudança em `versao_dados`.

## 5. Regras invioláveis tocadas

- **Z2:** imports sempre `package:zona_off/…`.
- **Z3:** persistência só em `AjustesRepositorio` via `ArmazenamentoLocal`.
- **Z4:** pacote de áudio novo (`audioplayers` ou `flame_audio`) precisa ser aprovado e registrado na spec antes de alterar `pubspec.yaml`.
- **Z5:** leitura do novo campo via `LeitorJson.lerBool`.
- **Z7:** 100% offline; arquivos em `assets/sons/` com origem/licença documentada (ex.: `assets/sons/LICENCA.txt`).

## 6. Exemplares a imitar

- Serviço de feedback: `lib/core/feedback/vibracao.dart`
- Repositório de ajustes: `lib/core/persistencia/ajustes_repositorio.dart`
- Teste de ajustes: `test/core/persistencia/ajustes_repositorio_test.dart`
- Tela de ajustes: `lib/ajustes/ajustes_page.dart`

## 7. EM ABERTO

1. **Qual pacote de áudio?** (`audioplayers` direto vs. `flame_audio`)
2. **Origem dos sons em `assets/sons/`?** (gerar `.wav` próprios leves via síntese local em Python vs. você fornecer arquivos CC0/próprios)
3. **Valor padrão do ajuste "Sons" para quem já usa o app?** (ligado `true` vs. desligado `false`)
4. **Escopo de eventos sonoros?** (4 sons: toque, acerto, vitória, derrota — vs. incluir também erro/colisão leve separado)
