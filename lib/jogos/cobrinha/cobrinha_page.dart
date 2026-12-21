import 'dart:async';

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
import 'package:zona_off/jogos/cobrinha/cobrinha_estado.dart';
import 'package:zona_off/jogos/cobrinha/cobrinha_notifier.dart';
import 'package:zona_off/jogos/cobrinha/cobrinha_regras.dart';
import 'package:zona_off/jogos/cobrinha/widgets/controle_direcional_widget.dart';
import 'package:zona_off/jogos/cobrinha/widgets/tabuleiro_cobrinha_widget.dart';

class CobrinhaPage extends ConsumerStatefulWidget {
  const CobrinhaPage({super.key});

  @override
  ConsumerState<CobrinhaPage> createState() => _CobrinhaPageState();
}

class _CobrinhaPageState extends ConsumerState<CobrinhaPage> with WidgetsBindingObserver {
  Timer? _temporizador;
  final FocusNode _focoTeclado = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _cancelarTemporizador();
    WidgetsBinding.instance.removeObserver(this);
    _focoTeclado.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _cancelarTemporizador();
      ref.read(cobrinhaProvider.notifier).pausarPartida();
    }
  }

  void _cancelarTemporizador() {
    _temporizador?.cancel();
    _temporizador = null;
  }

  void _agendarProximoPasso(CobrinhaEstado estado) {
    _cancelarTemporizador();

    if (!estado.emExecucao || estado.pausada || estado.fimDeJogo || estado.venceu) {
      return;
    }

    final int vlIntervaloMs = CobrinhaRegras.calcularIntervaloMs(estado.qtComida);

    _temporizador = Timer(Duration(milliseconds: vlIntervaloMs), () => _executarPasso());
  }

  void _executarPasso() {
    if (!mounted) {
      return;
    }

    ref.read(cobrinhaProvider.notifier).avancarPasso();
  }

  void _voltar(BuildContext context) {
    _cancelarTemporizador();
    context.pop();
  }

  void _mudarDirecao(DirecaoCobrinha direcao) {
    ref.read(cobrinhaProvider.notifier).mudarDirecao(direcao);
  }

  void _acionarBotaoPrincipal(CobrinhaEstado estado) {
    if (estado.fimDeJogo || estado.venceu) {
      ref.read(cobrinhaProvider.notifier).reiniciarPartida();
      return;
    }

    if (!estado.emExecucao) {
      ref.read(cobrinhaProvider.notifier).iniciarPartida();
      return;
    }

    ref.read(cobrinhaProvider.notifier).alternarPausa();
  }

  void _reiniciar() {
    ref.read(cobrinhaProvider.notifier).reiniciarPartida();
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

    if (evento.logicalKey == LogicalKeyboardKey.arrowUp) {
      _mudarDirecao(DirecaoCobrinha.cima);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.arrowDown) {
      _mudarDirecao(DirecaoCobrinha.baixo);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _mudarDirecao(DirecaoCobrinha.esquerda);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.arrowRight) {
      _mudarDirecao(DirecaoCobrinha.direita);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.space) {
      ref.read(cobrinhaProvider.notifier).alternarPausa();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _tratarMudancaEstado(BuildContext context, CobrinhaEstado? anterior, CobrinhaEstado proximo) {
    final bool terminouAgora = (proximo.fimDeJogo || proximo.venceu) && !(anterior?.fimDeJogo ?? false) && !(anterior?.venceu ?? false);

    if (proximo.emExecucao && !proximo.pausada && !proximo.fimDeJogo && !proximo.venceu) {
      final bool mudouExecucao = !(anterior?.emExecucao ?? false) || (anterior?.pausada ?? false);
      final bool mudouCorpo = anterior?.listaCorpo != proximo.listaCorpo;

      if (mudouExecucao || mudouCorpo || _temporizador == null) {
        _agendarProximoPasso(proximo);
      }
    } else {
      _cancelarTemporizador();
    }

    if (!terminouAgora) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, CobrinhaEstado estado) {
    final String dsTitulo = estado.venceu ? 'Você venceu!' : 'Fim de jogo!';
    final String dsSubtitulo = estado.venceu
        ? 'Tabuleiro 14×14 completo!'
        : (estado.novoRecorde ? 'Novo recorde!' : 'Cuidado com as paredes e o próprio corpo');

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _reiniciarDoDialogo(dialogoContext),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: dsTitulo,
          dsSubtitulo: dsSubtitulo,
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

  String _montarMensagem(CobrinhaEstado estado) {
    if (estado.venceu) {
      return 'Incrível! Você preencheu todo o tabuleiro.';
    }

    if (estado.fimDeJogo) {
      return 'Fim de jogo! Toque em Jogar de novo.';
    }

    if (estado.pausada) {
      return 'Jogo pausado';
    }

    if (!estado.emExecucao) {
      return 'Toque em Jogar ou deslize para começar';
    }

    return 'Deslize ou use os botões abaixo';
  }

  String _montarRotuloBotao(CobrinhaEstado estado) {
    if (!estado.emExecucao) {
      return 'Jogar';
    }

    return estado.pausada ? 'Retomar' : 'Pausar';
  }

  IconData _montarIconeBotao(CobrinhaEstado estado) {
    if (!estado.emExecucao || estado.pausada) {
      return Icons.play_arrow_rounded;
    }

    return Icons.pause_rounded;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CobrinhaEstado>(cobrinhaProvider, (CobrinhaEstado? anterior, CobrinhaEstado proximo) => _tratarMudancaEstado(context, anterior, proximo));

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final CobrinhaEstado estado = ref.watch(cobrinhaProvider);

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
                    dsTitulo: 'Cobrinha',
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
                      PilulaInfo(
                        dsTexto: '${estado.listaCorpo.length} seg',
                        icone: Icons.linear_scale_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 12.0,
                  ),
                  Text(
                    _montarMensagem(estado),
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall?.copyWith(color: estado.fimDeJogo ? cores.corCoral : cores.corTintaSuave),
                  ),
                  const SizedBox(
                    height: 12.0,
                  ),
                  CartaoTabuleiro(
                    child: TabuleiroCobrinhaWidget(
                      onMudarDirecao: (DirecaoCobrinha direcao) => _mudarDirecao(direcao),
                      listaCorpo: estado.listaCorpo,
                      direcaoAtual: estado.direcaoAtual,
                      posicaoComida: estado.posicaoComida,
                    ),
                  ),
                  const SizedBox(
                    height: 16.0,
                  ),
                  Center(child: ControleDirecionalWidget(onMudarDirecao: (DirecaoCobrinha direcao) => _mudarDirecao(direcao))),
                  const SizedBox(
                    height: 16.0,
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
