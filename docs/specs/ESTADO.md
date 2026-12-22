# Estado — Zona Off

Uma linha por evento, mais recente em cima.

## Ativo

- **v4** — roteiro em `docs/specs/2026-12-21-plano-v4/plano.md` (ordem "base primeiro").
- **Próxima ação:** validação manual no aparelho (jogos + ícone/splash claro e escuro) ou resolver as dívidas pequenas abaixo. **Etapa 6 (publicação)** só inicia com pedido explícito.
- Em paralelo (dono): validação manual no aparelho de `tubos-de-cor`, `blocos`, `liga-cores`, `cobrinha`, `quebra-tijolos`, `retomar-partida`, `sons`, `estacionamento`, `parafusos`, `hexagonos`, `labirinto-veloz` e `pula-degraus` (+ smoke rápido pós-R2 em 2–3 jogos).
- Dívidas pequenas anotadas para tarefa P:
  - pontos cegos do regex R2 no `checar_padrao.py` (genéricos `<T>`, parênteses aninhados, construtores privados `_Nome`, métodos em minúscula como `copyWith` e atribuição/retorno) — 35 ocorrências na amostra `desliza_numeros` + `blocos`; confirmar se `withValues(alpha: ...)` entra ou não;
  - 1 achado R3 em `test/core/persistencia/ajustes_repositorio_test.dart:38` (linha vazia após atribuição multilinha).

## Histórico

| Data | Tam. | Spec / tarefa | Resultado |
|---|---|---|---|
| 2026-12-21 | — | anotação | requisitos de anúncios (AdMob) e publicação na Play Store registrados em `plano.md` ("Depois"); sem iniciar por enquanto |
| 2026-12-21 | M | icone-e-splash | implementada: arte original 2×2 (`#7C5DFF`), `flutter_launcher_icons 0.14.4` + `flutter_native_splash 2.4.4` gerando ícones Android/iOS (adaptativo + sem alpha no iOS) e splash claro (`#FFF8F1`) / escuro (`#0B0920`) + Android 12; analyze limpo e 103 testes passando (pendente validação manual no aparelho) |
| 2026-12-21 | M | icone-e-splash | spec aprovada via diálogo (grade 2×2 estilo Brinquedo `#7B5CFF`, splash claro `#FFF8F1` / escuro `#0B0920`, dev deps `flutter_launcher_icons` + `flutter_native_splash`) |
| 2026-12-21 | G | pula-degraus | Fase 2 implementada (`PulaDegrausJogo` em `flame` com raposinha, 4 tipos de degrau, partículas de quebra, *wrap-around*, estado/notifier com `SomServico`, tela, miniatura e catálogo — 15/15 jogos ativos!) — spec concluída; 103 testes passando (pendente validação manual no aparelho) |
| 2026-12-21 | G | pula-degraus | Fase 1 implementada (física normalizada, degraus fixo/móvel/frágil/mola, *wrap-around*, colisão contínua, tema e `recorde.pula_degraus`); 103 testes passando |
| 2026-12-21 | G | pula-degraus | pesquisa + spec aprovadas via diálogo (`flame`, arraste + teclado, degraus fixo/móvel/frágil/mola, *wrap-around*, `recorde.pula_degraus`, sons); iniciando Fase 1 |
| 2026-12-21 | G | labirinto-veloz | Fase 2 implementada (`ControleDirecional` compartilhado em `core/componentes/` por Z9 e reutilizado em Cobrinha, `LabirintoVelozJogo` em `flame` com deslize animado/portal/swipe, estado/notifier com `SomServico` e `PartidaRepositorio`, tela, miniatura e catálogo) — spec concluída; 98 testes passando (pendente validação manual no aparelho) |
| 2026-12-21 | G | labirinto-veloz | Fase 1 implementada (gerador em profundidade iterativo + BFS níveis 1–60, *auto-corridor*, `verificarPartidaValida`, tema, `recorde.labirinto_veloz` e `partida.labirinto_veloz`) + aprendido #3 (diálogo `ask_question` para decisões); 98 testes passando |
| 2026-12-21 | G | labirinto-veloz | pesquisa + spec aprovadas (Opção B: `flame`, *auto-corridor* + rastro, cronômetro imediato, `partida.labirinto_veloz`, D-pad compartilhado); iniciando Fase 1 |
| 2026-12-21 | G | hexagonos | Fase 2 implementada (estado, notifier com `SomServico` e `PartidaRepositorio`, tabuleiro/área de arraste hexagonais com prévia, `BandejaPecas` extraído para `core/componentes/` por Z9 e reutilizado em Blocos, tela, miniatura e catálogo) — spec concluída; 90 testes passando (pendente validação manual no aparelho) |
| 2026-12-21 | G | hexagonos | Fase 1 implementada (grade axial 61 células com `cube round`, 18 polihexes, limpeza nos 3 eixos, `verificarPartidaValida`, tema, `recorde.hexagonos` e `partida.hexagonos`); 90 testes passando |
| 2026-12-21 | G | hexagonos | pesquisa + spec aprovadas (Opção A: polihexes em grade raio 4 com 61 células e 3 eixos, arraste + toque, `partida.hexagonos`, `SomServico`); iniciando Fase 1 |
| 2026-12-21 | G | parafusos | Fase 2 implementada (estado, notifier com `SomServico` e `PartidaRepositorio`, tabuleiro em camadas com queda animada, tela, miniatura e catálogo; `verificarPartidaValida` extraído para `ParafusosRegras`) — spec concluída; 82 testes passando (pendente validação manual no aparelho) |
| 2026-12-21 | G | parafusos | Fase 1 implementada (regras em camadas, resolvedor por máscara de bits, gerador 1–60, tema, `recorde.parafusos` e `partida.parafusos`); 81 testes passando |
| 2026-12-21 | G | parafusos | pesquisa + spec aprovadas (Opção A: camadas com `listaFuroBloqueado`, resolvedor por máscara de bits, `Desfazer`, `partida.parafusos`, `SomServico`); iniciando Fase 1 |
| 2026-12-21 | G | estacionamento | Fase 2 implementada (estado, notifier com `SomServico` e `PartidaRepositorio`, tabuleiro interativo, tela, miniatura e catálogo) — spec concluída; 75 testes passando (pendente validação manual no aparelho) |
| 2026-12-21 | G | estacionamento | Fase 1 implementada (regras BFS, gerador 1–60, tema, `recorde.estacionamento` e `partida.estacionamento`); 75 testes passando |
| 2026-12-21 | G | estacionamento | pesquisa + spec aprovadas (6×6 BFS, `Desfazer`, meta visível, `partida.estacionamento`, `SomServico`); iniciando Fase 1 |
| 2026-12-21 | G | sons | Fase 3 implementada (efeitos ligados nos 10 jogos) — spec concluída; 69 testes passando (pendente validação manual no aparelho) |
| 2026-12-21 | G | sons | Fase 2 implementada (campo `som` em `ajustes` com padrão `true`, `somServicoProvider` ligado ao ajuste, interruptor **Sons** em Ajustes e teste retrocompatível); 69 testes passando |
| 2026-12-21 | G | sons | Fase 1 implementada (`flame_audio`, 5 `.wav` próprios ~74 KB, `SomServico` e testes); 68 testes passando |
| 2026-12-21 | G | sons | pesquisa + spec aprovadas (`flame_audio`, 5 `.wav` próprios, padrão ligado); iniciando Fase 1 |
| 2026-12-21 | G | retomar-partida | Fase 3 implementada (selo `CONTINUAR` no Hub + refresh ao voltar) — spec concluída; 65 testes passando (pendente validação manual no aparelho) |
| 2026-12-21 | G | retomar-partida | Fase 2 implementada (persistência nos 5 notifiers: Desliza, 2048, Sudoku, Blocos, Liga Cores); 65 testes passando |
| 2026-12-21 | G | retomar-partida | Fase 1 implementada (`PartidaRepositorio`, `apagar`, helpers `LeitorJson`, 5 chaves); 65 testes passando |
| 2026-12-21 | G | retomar-partida | pesquisa + spec aprovadas (5 jogos, gravação por jogada, selo `CONTINUAR`); iniciando Fase 1 |
| 2026-12-21 | M | ajustes-padrao | implementada: checador corrigido no Windows + `r13_isentos` para `ColorScheme`, `trailing_commas: preserve`, 362 R2 aplicadas em 67 arquivos (`lib/` e `test/`), `padrao.md` e specs do Blocos/v1 atualizadas; analyze limpo, 56 testes passando |
| 2026-12-21 | M | ajustes-padrao + plano-v4 | retomada: checador quebrava no Windows, 251 achados R2, spec do Blocos desatualizada; dono manteve R2 (aprendido #2) e escolheu v4 "base primeiro"; spec e plano escritos |
| 2026-12-21 | P | blocos | ajusta sensibilidade do arraste (1.40× X / 1.58× Y, offset 96 px) |
| 2026-12-21 | P | blocos | sensibilidade acelerada no arraste (1.25× X / 1.38× Y, offset 76 px) e prévia instantânea sem atraso; 56 testes passando |
| 2026-12-21 | P | blocos | corrige precisão de soltura no arraste (`calcularOrigemPorCentro` + sem reajustar origem já validada); 56 testes passando |
| 2026-12-21 | M | blocos | arraste direto da bandeja com peça flutuante e prévia ao vivo das linhas/colunas que vão limpar; 55 testes passando |
| 2026-12-21 | P | blocos | destaque (280 ms) e animação de saída (240 ms) ao completar linhas/colunas; 55 testes passando |
| 2026-12-20 | P | blocos | ajuste de encaixe inteligente (centraliza, prende nas bordas e cobre célula tocada); 55 testes passando |
| 2026-12-20 | G | quebra-tijolos | Fases 1 e 2 implementadas (`flame 1.38.2`); 54 testes passando (pendente validação manual no aparelho) |
| 2026-12-20 | G | quebra-tijolos | Fase 1 implementada (`flame 1.38.2`); 54 testes passando |
| 2026-12-20 | G | quebra-tijolos | spec aprovada (Opção B: `flame`); iniciando Fase 1 |
| 2026-12-20 | G | cobrinha | Fases 1 e 2 implementadas; 49 testes passando (pendente validação manual no aparelho) |
| 2026-12-20 | G | cobrinha | Fase 1 implementada; 49 testes passando |
| 2026-12-20 | G | cobrinha | spec aprovada (Opção A: Flutter puro); iniciando Fase 1 |
| 2026-12-20 | G | cobrinha | pesquisa + spec escritas (rascunho) |
| 2026-12-20 | G | liga-cores | Fases 1 e 2 implementadas; 44 testes passando (pendente validação manual no aparelho) |
| 2026-12-20 | G | liga-cores | Fase 1 implementada; 44 testes passando |
| 2026-12-20 | G | liga-cores | spec aprovada; iniciando Fase 1 |
| 2026-12-20 | G | liga-cores | pesquisa + spec escritas (rascunho) |
| 2026-12-20 | G | blocos | Fases 1 e 2 implementadas; 39 testes passando (pendente validação manual no aparelho) |
| 2026-12-20 | G | blocos | spec aprovada; iniciando Fase 1 |
| 2026-12-20 | G | blocos | pesquisa + spec escritas (rascunho) |
| 2026-12-20 | G | tubos-de-cor | Fases 1 e 2 implementadas; 34 testes passando (pendente validação manual no aparelho) |
| 2026-12-20 | G | tubos-de-cor | spec aprovada; iniciando Fase 1 |
| 2026-12-20 | G | tubos-de-cor | pesquisa + spec escritas (rascunho) |
| 2026-12-20 | G | app-base-v1 | implementada e validada no aparelho (Fases 1–4 + fontes OFL); 28 testes passando |
| 2026-12-20 | — | estrutura do repositório | fluxo `/sdd-zona`, padrão, prévias e spec v1 versionados; repositório no GitHub |
| 2026-12-20 | G | app-base-v1 | pesquisa + spec escritas (rascunho) |
