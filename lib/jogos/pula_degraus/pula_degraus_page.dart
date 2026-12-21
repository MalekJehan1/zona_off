import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/componentes/cabecalho_jogo.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/componentes/dialogo_resultado.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/core/tema/fundo_app.dart';
import 'package:zona_off/jogos/pula_degraus/pula_degraus_estado.dart';
import 'package:zona_off/jogos/pula_degraus/pula_degraus_jogo.dart';
import 'package:zona_off/jogos/pula_degraus/pula_degraus_notifier.dart';
import 'package:zona_off/jogos/pula_degraus/pula_degraus_regras.dart';

class PulaDegrausPage extends ConsumerStatefulWidget {
  const PulaDegrausPage({super.key});

  @override
  ConsumerState<PulaDegrausPage> createState() {
    return _PulaDegrausPageState();
  }
}

class _PulaDegrausPageState extends ConsumerState<PulaDegrausPage> with WidgetsBindingObserver {
  final FocusNode _focoTeclado = FocusNode();
  PulaDegrausJogo? _jogo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focoTeclado.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _jogo?.atualizarPausa(true);
      ref.read(pulaDegrausProvider.notifier).pausarPartida();
    }
  }

  PulaDegrausJogo _buscarJogo(CoresJogo cores) {
    final PulaDegrausJogo? existente = _jogo;

    if (existente != null) {
      existente.atualizarCores(cores);
      return existente;
    }

    final PulaDegrausJogo novoJogo = PulaDegrausJogo(
      onAtualizarPontuacao: (int vlPontuacao) => _registrarPontuacao(vlPontuacao),
      onPuloNormal: () => _registrarPuloNormal(),
      onPuloMola: () => _registrarPuloMola(),
      onQuebraDegrau: () => _registrarQuebraDegrau(),
      onFimDeJogo: (int vlPontuacao) => _registrarFimDeJogo(vlPontuacao),
      cores: cores,
    );

    _jogo = novoJogo;

    return novoJogo;
  }

  void _registrarPontuacao(int vlPontuacao) {
    ref.read(pulaDegrausProvider.notifier).registrarPontuacao(vlPontuacao);
  }

  void _registrarPuloNormal() {
    ref.read(pulaDegrausProvider.notifier).registrarPuloNormal();
  }

  void _registrarPuloMola() {
    ref.read(pulaDegrausProvider.notifier).registrarPuloMola();
  }

  void _registrarQuebraDegrau() {
    ref.read(pulaDegrausProvider.notifier).registrarQuebraDegrau();
  }

  void _registrarFimDeJogo(int vlPontuacao) {
    ref.read(pulaDegrausProvider.notifier).registrarFimDeJogo(vlPontuacao);
  }

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _alternarPausa() {
    ref.read(pulaDegrausProvider.notifier).alternarPausa();
  }

  void _reiniciar() {
    _jogo?.reiniciarPartida();
    ref.read(pulaDegrausProvider.notifier).reiniciarPartida();
  }

  void _reiniciarDoDialogo(BuildContext dialogoContext) {
    Navigator.of(dialogoContext).pop();
    _reiniciar();
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  KeyEventResult _tratarTecla(FocusNode node, KeyEvent evento) {
    if (evento is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    if (evento.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _jogo?.moverPorDeltaX(-0.08);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.arrowRight) {
      _jogo?.moverPorDeltaX(0.08);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.space) {
      _alternarPausa();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _tratarMudancaEstado(BuildContext context, PulaDegrausEstado? anterior, PulaDegrausEstado proximo) {
    _jogo?.atualizarPausa(proximo.pausado);

    if (!proximo.fimDeJogo || (anterior?.fimDeJogo ?? false)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, PulaDegrausEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _reiniciarDoDialogo(dialogoContext),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: 'Fim de jogo!',
          dsSubtitulo: estado.novoRecorde ? 'Novo recorde!' : 'Quase lá, tente subir ainda mais!',
          listaEstatistica: <EstatisticaResultado>[
            EstatisticaResultado(
              dsRotulo: 'Pontuação',
              dsValor: '${estado.vlPontuacao} pts',
            ),
            EstatisticaResultado(
              dsRotulo: 'Recorde',
              dsValor: '${estado.vlRecorde} pts',
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PulaDegrausEstado>(
      pulaDegrausProvider,
      (PulaDegrausEstado? anterior, PulaDegrausEstado proximo) => _tratarMudancaEstado(context, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final PulaDegrausEstado estado = ref.watch(pulaDegrausProvider);
    final PulaDegrausJogo jogo = _buscarJogo(cores);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Focus(
        onKeyEvent: (FocusNode node, KeyEvent evento) => _tratarTecla(node, evento),
        focusNode: _focoTeclado,
        autofocus: true,
        child: FundoApp(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18.0, 4.0, 18.0, 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  CabecalhoJogo(
                    onVoltar: () => _voltar(context),
                    dsTitulo: 'Pula-Degraus',
                    acaoDireita: PilulaInfo(
                      dsTexto: '${estado.vlPontuacao} pts',
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      PilulaInfo(
                        dsTexto: 'Recorde: ${estado.vlRecorde}',
                        icone: Icons.emoji_events_rounded,
                      ),
                      const PilulaInfo(
                        dsTexto: 'Infinito',
                        icone: Icons.arrow_upward_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 12.0,
                  ),
                  Text(
                    estado.dsMensagem,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: estado.fimDeJogo ? cores.corCoral : cores.corTintaSuave,
                    ),
                  ),
                  const SizedBox(
                    height: 12.0,
                  ),
                  CartaoTabuleiro(
                    padding: const EdgeInsets.all(6.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.0),
                      child: AspectRatio(
                        aspectRatio: PulaDegrausRegras.vlLarguraArea / PulaDegrausRegras.vlAlturaArea,
                        child: GameWidget<PulaDegrausJogo>(
                          game: jogo,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 16.0,
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BotaoJogo(
                          onTap: () => _alternarPausa(),
                          dsRotulo: estado.pausado ? 'Retomar' : 'Pausar',
                          icone: estado.pausado ? Icons.play_arrow_rounded : Icons.pause_rounded,
                          expandido: true,
                        ),
                      ),
                      const SizedBox(
                        width: 12.0,
                      ),
                      Expanded(
                        child: BotaoJogo(
                          onTap: () => _reiniciar(),
                          dsRotulo: 'Novo jogo',
                          estilo: EstiloBotaoJogo.secundario,
                          icone: Icons.refresh_rounded,
                          expandido: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
