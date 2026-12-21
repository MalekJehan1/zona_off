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
import 'package:zona_off/jogos/quebra_tijolos/quebra_tijolos_estado.dart';
import 'package:zona_off/jogos/quebra_tijolos/quebra_tijolos_jogo.dart';
import 'package:zona_off/jogos/quebra_tijolos/quebra_tijolos_notifier.dart';
import 'package:zona_off/jogos/quebra_tijolos/quebra_tijolos_regras.dart';

class QuebraTijolosPage extends ConsumerStatefulWidget {
  const QuebraTijolosPage({super.key});

  @override
  ConsumerState<QuebraTijolosPage> createState() => _QuebraTijolosPageState();
}

class _QuebraTijolosPageState extends ConsumerState<QuebraTijolosPage> with WidgetsBindingObserver {
  final FocusNode _focoTeclado = FocusNode();
  QuebraTijolosJogo? _jogo;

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
      ref.read(quebraTijolosProvider.notifier).pausarPartida();
    }
  }

  QuebraTijolosJogo _buscarJogo(CoresJogo cores) {
    final QuebraTijolosJogo? existente = _jogo;

    if (existente != null) {
      existente.atualizarCores(cores);
      return existente;
    }

    final QuebraTijolosJogo novoJogo = QuebraTijolosJogo(
      onLancarBola: () => _lancarBola(),
      onPontuar: (int vlPontuacaoGanha, int qtTijoloRestante) => _registrarPontuacao(vlPontuacaoGanha, qtTijoloRestante),
      onPerderVida: (int qtVidaRestante) => _registrarPerdaVida(qtVidaRestante),
      onConcluirFase: (int nrNovaFase, int qtTijoloNovaFase) => _registrarConclusaoFase(nrNovaFase, qtTijoloNovaFase),
      cores: cores,
    );

    _jogo = novoJogo;

    return novoJogo;
  }

  void _lancarBola() {
    ref.read(quebraTijolosProvider.notifier).lancarBola();
  }

  void _registrarPontuacao(int vlPontuacaoGanha, int qtTijoloRestante) {
    ref.read(quebraTijolosProvider.notifier).registrarPontuacao(vlPontuacaoGanha, qtTijoloRestante);
  }

  void _registrarPerdaVida(int qtVidaRestante) {
    ref.read(quebraTijolosProvider.notifier).registrarPerdaVida(qtVidaRestante);
  }

  void _registrarConclusaoFase(int nrNovaFase, int qtTijoloNovaFase) {
    ref.read(quebraTijolosProvider.notifier).registrarConclusaoFase(nrNovaFase, qtTijoloNovaFase);
  }

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _acionarBotaoPrincipal(QuebraTijolosEstado estado) {
    if (estado.fimDeJogo) {
      _reiniciar();
      return;
    }

    if (estado.bolaPresa && !estado.pausado) {
      _jogo?.lancarBola();
      return;
    }

    final bool novoPausado = !estado.pausado;

    _jogo?.atualizarPausa(novoPausado);
    ref.read(quebraTijolosProvider.notifier).alternarPausa();
  }

  void _reiniciar() {
    _jogo?.reiniciarPartida();
    ref.read(quebraTijolosProvider.notifier).reiniciarPartida();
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
      _jogo?.moverRaquetePorDelta(-0.08);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.arrowRight) {
      _jogo?.moverRaquetePorDelta(0.08);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.space) {
      final QuebraTijolosEstado estado = ref.read(quebraTijolosProvider);

      _acionarBotaoPrincipal(estado);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _tratarMudancaEstado(BuildContext context, QuebraTijolosEstado? anterior, QuebraTijolosEstado proximo) {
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

  void _mostrarResultado(BuildContext context, QuebraTijolosEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _reiniciarDoDialogo(dialogoContext),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: 'Fim de jogo!',
          dsSubtitulo: estado.novoRecorde ? 'Novo recorde!' : 'Fase ${estado.nrFase}',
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

  String _montarRotuloBotao(QuebraTijolosEstado estado) {
    if (estado.pausado) {
      return 'Retomar';
    }

    if (estado.bolaPresa) {
      return 'Lançar';
    }

    return 'Pausar';
  }

  IconData _montarIconeBotao(QuebraTijolosEstado estado) {
    if (estado.pausado || estado.bolaPresa) {
      return Icons.play_arrow_rounded;
    }

    return Icons.pause_rounded;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<QuebraTijolosEstado>(
      quebraTijolosProvider,
      (QuebraTijolosEstado? anterior, QuebraTijolosEstado proximo) => _tratarMudancaEstado(context, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final QuebraTijolosEstado estado = ref.watch(quebraTijolosProvider);
    final QuebraTijolosJogo jogo = _buscarJogo(cores);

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
                    dsTitulo: 'Quebra-Tijolos',
                    acaoDireita: PilulaInfo(
                      dsTexto: '${estado.vlPontuacao} pts',
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      PilulaInfo(
                        dsTexto: 'Fase ${estado.nrFase}',
                      ),
                      PilulaInfo(
                        dsTexto: '${estado.qtVida} vidas',
                        icone: Icons.favorite_rounded,
                      ),
                      PilulaInfo(
                        dsTexto: 'Recorde: ${estado.vlRecorde}',
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 12.0,
                  ),
                  Text(
                    estado.dsMensagem,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall?.copyWith(color: estado.fimDeJogo ? cores.corCoral : cores.corTintaSuave),
                  ),
                  const SizedBox(
                    height: 12.0,
                  ),
                  CartaoTabuleiro(
                    padding: const EdgeInsets.all(6.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.0),
                      child: AspectRatio(
                        aspectRatio: QuebraTijolosRegras.vlLarguraArea / QuebraTijolosRegras.vlAlturaArea,
                        child: GameWidget<QuebraTijolosJogo>(game: jogo),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 18.0,
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BotaoJogo(
                          onTap: () => _acionarBotaoPrincipal(estado),
                          dsRotulo: _montarRotuloBotao(estado),
                          icone: _montarIconeBotao(estado),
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
