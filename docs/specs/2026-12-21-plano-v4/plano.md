---
tipo: plano
status: aprovado   # ordem "base primeiro" escolhida pelo dono em 2026-12-21
data: 2026-12-21
commit_base: 32edaef
---

# Plano da v4 — Zona Off

Roteiro do que falta depois da v3. Cada etapa vira a sua própria spec pelo `/sdd-zona` quando for começar (este arquivo não substitui spec). Ordem decidida pelo dono: **base primeiro** — retomar partida e sons antes dos jogos novos, para os 5 jogos já nascerem com eles.

## Onde estamos (2026-12-21)

- 10 jogos disponíveis: Desliza Números, 2048, Sudoku, Jogo da Velha, Memória (v1); Tubos de Cor, Blocos, Liga Cores (v2); Cobrinha, Quebra-Tijolos com `flame` (v3).
- `flutter analyze` limpo, 56 testes passando, árvore limpa em `main` (`32edaef`).
- Dívidas encontradas na retomada (tratadas na Etapa 0):
  - checador de padrão **quebra no Windows** (`UnicodeDecodeError` cp1252 no `git diff`), então vinha passando sem checar nada;
  - **251 achados R2** em todo o código (inclusive no exemplar), por conflito com o estilo tall do `dart format`; dono decidiu manter a R2 (aprendido #2);
  - spec do Blocos desatualizada depois das 5 mudanças de arraste/animação de 2026-12-21 (a mudança M foi feita sem spec);
  - spec v1 com itens que já estão resolvidos e não foram marcados.
- Validação manual pendente no aparelho: Tubos de Cor, Blocos, Liga Cores, Cobrinha, Quebra-Tijolos (checklists nas specs de cada um).

## Etapa 0 — Ajustes de padrão e documentação (M) · pronta para implementar

Spec: `docs/specs/2026-12-21-ajustes-padrao/spec.md` (aprovada). **Comece a próxima sessão por aqui.**

## Etapa 1 — Validação manual da v2/v3 (dono)

Passar os checklists "Teste manual" de `tubos-de-cor`, `blocos`, `liga-cores`, `cobrinha` e `quebra-tijolos` no aparelho, claro e escuro, em modo avião. Cada problema encontrado vira tarefa P/M no `ESTADO.md` **antes** da Etapa 2, para não carregar bug para a base nova. Pode correr em paralelo com a Etapa 0.

## Etapa 2 — Retomar partida (G)

Sair do jogo (voltar, fechar o app) e reabrir continua a partida de onde parou.

- Pesquisa precisa decidir: quais jogos retomam (proposta: Desliza Números, 2048, Sudoku, Tubos de Cor, Blocos, Liga Cores; **não** Velha, Memória, Cobrinha e Quebra-Tijolos, que são curtos ou em tempo real — confirmar com o dono); quando gravar (a cada jogada vs. ao sair/`AppLifecycleState.paused`); como o Hub mostra "Continuar".
- Persistência: chave nova por jogo, ex. `partida.<id_jogo>` com JSON do estado serializável (+ `versao` dentro do JSON). Entra em `chaves.dart` e em `listarTodasPermitidas()`; formato exato na spec. Leitura só por `leitor_json.dart` (Z5).
- Arquitetura provável: contrato pequeno no estado (`converterParaMapa` / `criarDoMapa`) + `PartidaRepositorio` em `core/persistencia/` (exemplar: `recorde_repositorio.dart`). Notifier `.autoDispose` restaura no `build()`.
- Testes: ida e volta do JSON de cada estado; JSON corrompido/versão antiga cai em partida nova.

## Etapa 3 — Sons (G)

- Dependência nova: proposta `flame_audio` (já usamos `flame`) ou `audioplayers`; decidir na pesquisa e **registrar na spec antes de instalar** (Z4).
- Sons próprios ou CC0, embutidos em `assets/sons/`, com licença anotada (como as fontes OFL). Nada baixado em tempo de execução (Z7).
- Ajuste "Sons" liga/desliga em Ajustes: muda o JSON de `ajustes` → campo novo com valor padrão na leitura (sem migração se ausente = ligado; confirmar na spec).
- Serviço único em `core/` (ex. `core/som/som_servico.dart`) chamado pelos Notifiers, como a vibração. Eventos mínimos: tocar/mover, acerto/limpar, vitória, derrota.

## Etapa 4 — Jogos novos (G cada, uma spec por jogo)

Já nascem com retomar partida (se for jogo de tabuleiro) e sons. Ordem proposta, do mais parecido com o que já existe ao mais novo:

| # | Jogo | Categoria provável | Motor | Observação para a pesquisa |
|---|---|---|---|---|
| 4.1 | Estacionamento | Lógica | Flutter puro | quebra-cabeça de deslizar carros até a saída; gerador com garantia de solução (BFS), como Tubos de Cor |
| 4.2 | Parafusos | Lógica | Flutter puro | tirar parafusos na ordem certa para soltar placas; gerador com solução garantida |
| 4.3 | Hexágonos | Lógica | Flutter puro | definir mecânica na pesquisa (ex. encaixe em grade hexagonal, aproveitando regras do Blocos) |
| 4.4 | Labirinto Veloz | Ação | `flame` ou Flutter puro | gerador de labirinto (DFS/Prim) com tempo; decidir motor na pesquisa |
| 4.5 | Pula-Degraus | Ação | `flame` | plataforma vertical infinita; exemplar de física: Quebra-Tijolos |

Para todos: começar pela prévia em `docs/previas/` e pela checklist de jogo novo do `padrao.md`; nome e arte próprios.

## Etapa 5 — Ícone e splash (M)

Ícone próprio e tela de abertura nos dois temas. Provável dev dependency (`flutter_launcher_icons` / `flutter_native_splash`) — registrar na spec.

## Etapa 6 — Publicação (G) · só com pedido explícito

Build de release, assinatura, ficha da loja, política de privacidade (app offline, sem coleta). Nada disso roda sem o dono pedir na hora (CLAUDE.md).

## Depois

- **Monetização (AdMob) e publicação na Play Store** — anotado em 2026-12-21 para retomar depois (não iniciar agora):
  - **Anúncios (AdMob / `google_mobile_ads`):** requer spec própria revisando Z4/Z7 (os 15 jogos continuam 100% offline; anúncio carrega só com internet), permissão `INTERNET` e `APPLICATION_ID`, serviço único `core/anuncios/anuncio_servico.dart`, consentimento UMP (GDPR/LGPD), `app-ads.txt` em URL pública e *Test IDs* durante desenvolvimento (nunca clicar em anúncio real). Formatos sugeridos: banner discreto no Hub, intersticial com limite de tempo em pausas naturais e vídeo premiado (*rewarded*) para dica/reviver/pular nível (+ futura opção "Remover anúncios").
  - **Google Play Store:** conta Play Console (US$ 25), regra **12 testadores × 14 dias** para contas pessoais, `targetSdk` **API 36** (Android 16), confirmar `applicationId` definitivo (`com.zonaoff.app`), gerar keystore própria e configurar assinatura de release (hoje usa `debug` em `android/app/build.gradle.kts`), gerar `.aab` (`flutter build appbundle --release`), Política de Privacidade pública (GitHub Pages), formulário *Data Safety*, IARC, marcar "Contém anúncios" (evitar público < 13 se não quiser regras *Families*), ícone 512×512, *Feature Graphic* 1024×500 e 2–8 capturas de tela.
- Online: só depois da publicação, com spec própria.
