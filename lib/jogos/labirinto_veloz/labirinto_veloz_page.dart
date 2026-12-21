import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/componentes/cabecalho_jogo.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/componentes/controle_direcional.dart';
import 'package:zona_off/core/componentes/dialogo_resultado.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/core/tema/fundo_app.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_estado.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_jogo.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_notifier.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_regras.dart';

class LabirintoVelozPage extends ConsumerStatefulWidget {
  const LabirintoVelozPage({super.key});

  @override
  ConsumerState<LabirintoVelozPage> createState() {
    return _LabirintoVelozPageState();
  }
}

class _LabirintoVelozPageState extends ConsumerState<LabirintoVelozPage> with WidgetsBindingObserver {
  final FocusNode _focoTeclado = FocusNode();
  LabirintoVelozJogo? _jogo;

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
      ref.read(labirintoVelozProvider.notifier).pausarPartida();
    }
  }

  LabirintoVelozJogo _buscarJogo(CoresJogo cores, LabirintoVelozEstado estado) {
    final LabirintoVelozJogo? existente = _jogo;

    if (existente != null) {
      existente.atualizarCores(cores);
      return existente;
    }

    final LabirintoVelozJogo novoJogo = LabirintoVelozJogo(
      onSolicitarMovimento: (DirecaoLabirinto direcao, int qtSegundoAtual) => _moverDirecao(direcao, qtSegundoAtual),
      onAtualizarSegundo: (int qtSegundoRestante) => _atualizarSegundoRestante(qtSegundoRestante),
      onTempoEsgotado: () => _esgotarTempo(),
      cores: cores,
      estadoInicial: estado,
    );

    _jogo = novoJogo;

    return novoJogo;
  }

  void _moverDirecao(DirecaoLabirinto direcao, int qtSegundoAtual) {
    final LabirintoVelozEstado estadoAntes = ref.read(labirintoVelozProvider);
    final ResultadoMovimentoLabirinto resultado = ref.read(labirintoVelozProvider.notifier).moverDirecao(direcao, qtSegundoAtual);

    if (resultado.moveu) {
      _jogo?.animarMovimento(estadoAntes.posicaoAtual, resultado);
    }
  }

  void _acionarControle(DirecaoControle direcao) {
    final int qtSegundoAtual = _jogo?.buscarSegundoAtual() ?? ref.read(labirintoVelozProvider).qtSegundoRestante;

    switch (direcao) {
      case DirecaoControle.cima:
        _moverDirecao(DirecaoLabirinto.cima, qtSegundoAtual);
      case DirecaoControle.baixo:
        _moverDirecao(DirecaoLabirinto.baixo, qtSegundoAtual);
      case DirecaoControle.esquerda:
        _moverDirecao(DirecaoLabirinto.esquerda, qtSegundoAtual);
      case DirecaoControle.direita:
        _moverDirecao(DirecaoLabirinto.direita, qtSegundoAtual);
    }
  }

  void _atualizarSegundoRestante(int qtSegundoRestante) {
    ref.read(labirintoVelozProvider.notifier).atualizarSegundoRestante(qtSegundoRestante);
  }

  void _esgotarTempo() {
    ref.read(labirintoVelozProvider.notifier).esgotarTempo();
  }

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _alternarPausa() {
    ref.read(labirintoVelozProvider.notifier).alternarPausa();
  }

  void _reiniciar() {
    ref.read(labirintoVelozProvider.notifier).reiniciarNivel();
  }

  void _avancar() {
    ref.read(labirintoVelozProvider.notifier).avancarNivel();
  }

  void _confirmarDialogoPrincipal(BuildContext dialogoContext, bool venceu) {
    Navigator.of(dialogoContext).pop();

    if (venceu) {
      _avancar();
      return;
    }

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
      _acionarControle(DirecaoControle.cima);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.arrowDown) {
      _acionarControle(DirecaoControle.baixo);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _acionarControle(DirecaoControle.esquerda);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.arrowRight) {
      _acionarControle(DirecaoControle.direita);
      return KeyEventResult.handled;
    }

    if (evento.logicalKey == LogicalKeyboardKey.space) {
      _alternarPausa();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _tratarMudancaEstado(BuildContext context, LabirintoVelozEstado? anterior, LabirintoVelozEstado proximo) {
    _jogo?.sincronizarEstado(proximo);

    final bool terminouAgora = (proximo.venceu || proximo.tempoEsgotado) && !(anterior?.venceu ?? false) && !(anterior?.tempoEsgotado ?? false);

    if (!terminouAgora) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, LabirintoVelozEstado estado) {
    final bool venceu = estado.venceu;
    final int qtSegundoGasto = (estado.qtSegundoLimite - estado.qtSegundoRestante).clamp(0, estado.qtSegundoLimite);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _confirmarDialogoPrincipal(dialogoContext, venceu),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: venceu ? 'Saída encontrada!' : 'Tempo esgotado!',
          dsSubtitulo: 'Nível ${estado.nrNivel}',
          dsBotaoPrincipal: venceu ? 'Próximo nível' : 'Tentar novamente',
          listaEstatistica: venceu
              ? <EstatisticaResultado>[
                  EstatisticaResultado(
                    dsRotulo: 'Tempo',
                    dsValor: LabirintoVelozRegras.formatarTempo(qtSegundoGasto.toDouble()),
                  ),
                  EstatisticaResultado(
                    dsRotulo: 'Passos',
                    dsValor: '${estado.qtPasso}',
                  ),
                ]
              : <EstatisticaResultado>[
                  EstatisticaResultado(
                    dsRotulo: 'Nível',
                    dsValor: '${estado.nrNivel}',
                  ),
                  EstatisticaResultado(
                    dsRotulo: 'Passos',
                    dsValor: '${estado.qtPasso}',
                  ),
                ],
        );
      },
    );
  }

  String _montarMensagem(LabirintoVelozEstado estado) {
    if (estado.venceu) {
      return 'Você escapou antes do tempo acabar!';
    }

    if (estado.tempoEsgotado) {
      return 'O tempo acabou! Tente novamente.';
    }

    if (estado.pausada) {
      return 'Jogo pausado';
    }

    return 'Deslize ou use as setas até o portal verde';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LabirintoVelozEstado>(
      labirintoVelozProvider,
      (LabirintoVelozEstado? anterior, LabirintoVelozEstado proximo) => _tratarMudancaEstado(context, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final LabirintoVelozEstado estado = ref.watch(labirintoVelozProvider);
    final LabirintoVelozJogo jogo = _buscarJogo(cores, estado);
    final bool tempoCritico = estado.qtSegundoRestante <= 5 && !estado.venceu;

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
                    dsTitulo: 'Labirinto Veloz',
                    acaoDireita: PilulaInfo(
                      dsTexto: 'Nível ${estado.nrNivel}',
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      PilulaInfo(
                        dsTexto: LabirintoVelozRegras.formatarTempo(estado.qtSegundoRestante.toDouble()),
                        icone: Icons.timer_rounded,
                        corIcone: tempoCritico ? cores.corCoral : null,
                      ),
                      PilulaInfo(
                        dsTexto: 'Passos: ${estado.qtPasso}',
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 12.0,
                  ),
                  Text(
                    _montarMensagem(estado),
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: (estado.tempoEsgotado || tempoCritico) ? cores.corCoral : cores.corTintaSuave,
                    ),
                  ),
                  const SizedBox(
                    height: 12.0,
                  ),
                  CartaoTabuleiro(
                    padding: const EdgeInsets.all(8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14.0),
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: GameWidget<LabirintoVelozJogo>(
                          game: jogo,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 14.0,
                  ),
                  Center(
                    child: ControleDirecional(
                      onMudarDirecao: (DirecaoControle direcao) => _acionarControle(direcao),
                    ),
                  ),
                  const SizedBox(
                    height: 14.0,
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BotaoJogo(
                          onTap: () => _alternarPausa(),
                          dsRotulo: estado.pausada ? 'Retomar' : 'Pausar',
                          icone: estado.pausada ? Icons.play_arrow_rounded : Icons.pause_rounded,
                          expandido: true,
                        ),
                      ),
                      const SizedBox(
                        width: 12.0,
                      ),
                      Expanded(
                        child: BotaoJogo(
                          onTap: () => _reiniciar(),
                          dsRotulo: 'Reiniciar nível',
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
