---
tipo: spec
tamanho: G
status: implementada   # rascunho → aprovada → implementada
data: 2026-12-21
branch: main
commit_base: 11ddf1d
pesquisa: docs/specs/2026-12-21-sons/pesquisa.md
---

# Sons (v4, Etapa 3)

## 1. Objetivo

Adicionar efeitos sonoros curtos, próprios e 100% offline a todos os 10 jogos do Zona Off, com interruptor **Sons** na tela de Ajustes. O `SomServico` centralizado em `core/som/` segue o mesmo padrão da vibração (`Vibracao`), deixando os 5 jogos novos da Etapa 4 prontos para nascer com áudio.

## 2. Requisitos

| ID | Requisito | Como verificar |
|---|---|---|
| R-01 | Dependência `flame_audio` adicionada ao `pubspec.yaml` e registrada na lista de pacotes permitidos do `padrao.md` (Z4) | leitura do `pubspec.yaml` e `padrao.md` |
| R-02 | 5 arquivos `.wav` próprios e leves embutidos em `assets/sons/` (`toque.wav`, `acerto.wav`, `erro.wav`, `vitoria.wav`, `derrota.wav`), gerados localmente por síntese em Python, acompanhados de `assets/sons/LICENCA.txt` e registrados no `pubspec.yaml` (Z7) | checagem dos arquivos e modo avião |
| R-03 | `SomServico` em `lib/core/som/som_servico.dart` exposto por `somServicoProvider`, com `tocarToque()`, `tocarAcerto()`, `tocarErro()`, `tocarVitoria()`, `tocarDerrota()`, `inicializar()` (pré-carrega o cache de forma tolerante a falhas) e respeito ao ajuste `som` | teste unitário com reprodutor injetável |
| R-04 | Falha de inicialização ou reprodução no dispositivo/emulador nunca lança exceção nem trava a jogada | teste unitário + manual |
| R-05 | Campo booleano `"som"` adicionado ao JSON de `ajustes` com padrão `true` quando ausente (retrocompatível com instalações antigas, sem migração de `versao_dados`) | teste de `AjustesRepositorio` |
| R-06 | Tela de Ajustes exibe o interruptor **Sons** logo abaixo de **Vibração**, persistindo ao fechar e reabrir o app; ligar o som toca um clique de confirmação (`tocarToque()`) | manual (claro e escuro) |
| R-07 | Os 10 jogos atuais tocam os 5 eventos de forma coerente (toque, acerto, erro, vitória, derrota), diferenciando vitória de derrota onde antes havia apenas `vibrarSucesso()` | manual nos jogos + checador |
| R-08 | Offline: zero rede, zero áudio baixado em execução; `flutter analyze` limpo e testes verdes | `flutter analyze`, `flutter test`, modo avião |

## 3. Fora de escopo

- Música de fundo e controle fino de volume (apenas efeitos curtos + liga/desliga).
- Sons diferentes por jogo ou por tema (claro/escuro) — biblioteca única leve de 5 efeitos.
- Vibração nova além dos pontos que já existem.
- Jogos novos da Etapa 4.

## 4. Decisões

- **`flame_audio`** (escolha do dono) — pacote oficial do ecossistema Flame já usado no projeto, reexporta `audioplayers`. Descartado: `audioplayers` direto.
- **5 arquivos `.wav` gerados localmente via Python** (escolha do dono) — autoria 100% própria, sem rede, sem licença de terceiros, sons curtos e leves (16-bit PCM mono, 22050 Hz). O script gerador fica no scratchpad (não versionado); `assets/sons/LICENCA.txt` documenta origem e uso.
- **Padrão `"som": true`** (escolha do dono) — quem já tem `"ajustes"` salvo sem o campo passa a ter sons ligados até desligar manualmente.
- **Injeção de função `Future<void> Function(String nmArquivo)` no `SomServico`** — mantém o serviço 100% testável sem hardware de áudio no `flutter test`, no mesmo estilo de `Vibracao(bool Function() _verificarAtivo)`.
- **Prefixo explícito `prefix: 'assets/sons/'` em `FlameAudio.audioCache`** — alinha o caminho com a pasta `assets/sons/` do projeto (em vez do padrão `assets/audio/`).
- **Chamada tolerante (`try/catch` interno, sem `await` obrigatório nos Notifiers)** — o som nunca atrasa nem interrompe a jogada.

## 5. Persistência

Nenhuma chave nova. Alteração retrocompatível na chave existente `"ajustes"` em `AjustesRepositorio`:

```jsonc
// "ajustes"
{
  "ds_modo_tema": "sistema",
  "vibrar": true,
  "som": true
}
```

Leitura via `LeitorJson.lerBool(mapa, 'som', padrao: AjustesDados.padrao.som)` (Z5).

## 6. Arquivos

| Arquivo | Ação | O quê | Imitar |
|---|---|---|---|
| `pubspec.yaml` | editar | adicionar `flame_audio` e seção `assets: [assets/sons/]` | seção `fonts:` |
| `.claude/skills/sdd-zona/padrao.md` | editar | incluir `flame_audio` nos pacotes permitidos (Z4) | lista existente |
| `assets/sons/toque.wav`, `acerto.wav`, `erro.wav`, `vitoria.wav`, `derrota.wav` | criar | 5 efeitos curtos sintetizados localmente (PCM 16-bit mono 22050 Hz) | — |
| `assets/sons/LICENCA.txt` | criar | origem autoral dos 5 arquivos | `assets/fonts/*-OFL.txt` |
| `lib/core/som/som_servico.dart` | criar | `SomServico`, `inicializar()`, 5 métodos `tocar*()` e `somServicoProvider` | `lib/core/feedback/vibracao.dart` |
| `lib/main.dart` | editar | pré-carregar cache de som sem bloquear abertura em caso de falha | `ArmazenamentoLocal.criar()` |
| `lib/core/persistencia/ajustes_repositorio.dart` | editar | adicionar campo `som` em `AjustesDados` e ler/salvar `'som'` (padrão `true`) | campo `vibrar` |
| `lib/ajustes/ajustes_notifier.dart` | editar | adicionar `som` em `AjustesEstado` e `alternarSom()` | `alternarVibracao()` |
| `lib/ajustes/ajustes_page.dart` | editar | interruptor **Sons** abaixo de **Vibração** | bloco `Vibração` |
| `lib/jogos/blocos/blocos_notifier.dart` | editar | toque ao selecionar/encaixar; acerto ao limpar linha; erro se não cabe; derrota no fim de jogo | `vibracaoProvider` |
| `lib/jogos/cobrinha/cobrinha_notifier.dart` | editar | acerto ao comer; vitória ao preencher; derrota ao colidir | `vibracaoProvider` |
| `lib/jogos/desliza_numeros/desliza_numeros_notifier.dart` | editar | toque ao deslizar; vitória ao resolver | `vibracaoProvider` |
| `lib/jogos/jogo_2048/jogo_2048_notifier.dart` | editar | toque ao deslizar; vitória ao chegar em 2048; derrota no fim de jogo | `vibracaoProvider` |
| `lib/jogos/jogo_da_velha/jogo_da_velha_notifier.dart` | editar | toque ao jogar; vitória (X ou 2P); derrota (CPU vence); erro? não se aplica (empate = toque) | `vibracaoProvider` |
| `lib/jogos/liga_cores/liga_cores_notifier.dart` | editar | toque ao iniciar traço; acerto ao ligar par; vitória ao resolver | `vibracaoProvider` |
| `lib/jogos/memoria/memoria_notifier.dart` | editar | toque ao virar; acerto ao combinar par; erro ao errar par; vitória ao concluir | `vibracaoProvider` |
| `lib/jogos/quebra_tijolos/quebra_tijolos_notifier.dart` | editar | toque ao lançar; acerto ao pontuar/quebrar tijolo; erro ao perder vida; vitória ao concluir fase; derrota com 0 vidas | `vibracaoProvider` |
| `lib/jogos/sudoku/sudoku_notifier.dart` | editar | toque ao preencher sem conflito; erro ao gerar conflito; vitória ao resolver | `vibracaoProvider` |
| `lib/jogos/tubos_de_cor/tubos_de_cor_notifier.dart` | editar | toque ao selecionar/despejar/desfazer; vitória ao resolver | `vibracaoProvider` |
| `test/core/som/som_servico_test.dart` | criar | testa disparo dos 5 eventos, respeito a `som == false` e tolerância a exceção (R-03, R-04) | `test/core/persistencia/ajustes_repositorio_test.dart` |
| `test/core/persistencia/ajustes_repositorio_test.dart` | editar | testa leitura retrocompatível sem `'som'` (padrão `true`) e gravação de `'som'` (R-05) | testes existentes |

Regras invioláveis tocadas: Z2, Z3, Z4, Z5, Z7.

## 7. Fases

### Fase 1 — Dependência, assets e serviço de som
- Entrega: `flame_audio` instalado, 5 `.wav` + `LICENCA.txt` em `assets/sons/`, `SomServico` + `somServicoProvider`, pré-carga no `main.dart` e testes unitários.
- Arquivos: `pubspec.yaml`, `padrao.md`, `assets/sons/*`, `som_servico.dart`, `main.dart`, `som_servico_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test` (R-03, R-04)
- Teste manual: nenhum ainda (sem UI de controle/gatilhos).

### Fase 2 — Ajuste "Sons" persistido
- Entrega: campo `som` (padrão `true`) em `AjustesDados`/`AjustesRepositorio`/`AjustesNotifier` e interruptor **Sons** em `AjustesPage`.
- Arquivos: `ajustes_repositorio.dart`, `ajustes_notifier.dart`, `ajustes_page.dart`, `ajustes_repositorio_test.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test` (R-05)
- Teste manual (o dono marca):
  - [ ] alternar **Sons** em Ajustes, fechar e reabrir o app — preferência persiste e toca clique ao ligar — R-06 (claro e escuro)

### Fase 3 — Integração nos 10 jogos
- Entrega: todos os 10 jogos tocam `toque`, `acerto`, `erro`, `vitoria` e `derrota` conforme a tabela da seção 6.
- Arquivos: os 10 `*_notifier.dart`.
- Verificação automática:
  - [x] `flutter analyze` — No issues found!
  - [x] checador sem achado
  - [x] revisão de padrão sem achado pendente
  - [x] `flutter test`
- Teste manual (o dono marca):
  - [ ] testar áudio ligado e desligado em modo avião nos jogos de tabuleiro (Desliza, 2048, Sudoku, Blocos, Liga Cores, Tubos, Velha, Memória) — R-02, R-07, R-08
  - [ ] testar áudio em sequência rápida nos jogos de ação (Cobrinha e Quebra-Tijolos) sem engasgos — R-04, R-07

## 8. Bloqueios externos

- Nenhum (os 5 `.wav` são gerados localmente).

## 9. Riscos

- **`flame_audio` puxar dependências/minSdk incompatíveis no Android** → conferir versão compatível com Flutter 3.41 / `flame 1.38.2` ao rodar `flutter pub get`; se houver conflito, parar e avisar o dono.
- **Volume/timbre dos `.wav` sintetizados soar metálico ou alto demais** → gerar envelopes suaves (ataque curto, decaimento exponencial, amplitude controlada ~0.45–0.60) e validar no aparelho na Fase 3 (fácil regenerar depois sem mudar código).
- **Concorrência de players em eventos rápidos (ex.: Quebra-Tijolos)** → `FlameAudio.play` curto e sem loop; se falhar, captura silenciosa em `try/catch` (R-04).
