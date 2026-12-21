import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/componentes/cabecalho_jogo.dart';
import 'package:zona_off/core/componentes/dialogo_resultado.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/tema/fundo_app.dart';
import 'package:zona_off/jogos/jogo_2048/jogo_2048_estado.dart';
import 'package:zona_off/jogos/jogo_2048/jogo_2048_notifier.dart';
import 'package:zona_off/jogos/jogo_2048/jogo_2048_regras.dart';
import 'package:zona_off/jogos/jogo_2048/widgets/tabuleiro_2048_widget.dart';

class Jogo2048Page extends ConsumerWidget {
  const Jogo2048Page({super.key});

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(jogo2048Provider.notifier).reiniciarPartida();
  }

  void _deslizar(WidgetRef ref, Direcao2048 direcao) {
    ref.read(jogo2048Provider.notifier).deslizar(direcao);
  }

  void _continuarDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    ref.read(jogo2048Provider.notifier).continuarPartida();
  }

  void _reiniciarDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    _reiniciar(ref);
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, Jogo2048Estado? anterior, Jogo2048Estado proximo) {
    final bool abrirVitoria = proximo.dialogoVitoriaPendente && !(anterior?.dialogoVitoriaPendente ?? false);
    final bool abrirFim = proximo.fimDeJogo && !(anterior?.fimDeJogo ?? false);

    if (!abrirVitoria && !abrirFim) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) {
        return;
      }

      if (abrirVitoria) {
        _mostrarDialogoVitoria(context, ref, proximo);
        return;
      }

      _mostrarDialogoFim(context, ref, proximo);
    });
  }

  void _mostrarDialogoVitoria(BuildContext context, WidgetRef ref, Jogo2048Estado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _continuarDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: 'Você chegou a 2048!',
          dsSubtitulo: 'Continue jogando para bater seu recorde',
          dsBotaoPrincipal: 'Continuar',
          listaEstatistica: <EstatisticaResultado>[
            EstatisticaResultado(
              dsRotulo: 'Pontuação',
              dsValor: '${estado.vlPontuacao}',
            ),
            EstatisticaResultado(
              dsRotulo: 'Recorde',
              dsValor: '${estado.vlRecorde}',
            ),
          ],
        );
      },
    );
  }

  void _mostrarDialogoFim(BuildContext context, WidgetRef ref, Jogo2048Estado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _reiniciarDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: 'Fim de jogo',
          dsSubtitulo: 'Não há mais movimentos possíveis',
          listaEstatistica: <EstatisticaResultado>[
            EstatisticaResultado(
              dsRotulo: 'Pontuação',
              dsValor: '${estado.vlPontuacao}',
            ),
            EstatisticaResultado(
              dsRotulo: 'Maior peça',
              dsValor: '${estado.vlMaiorPeca}',
            ),
            EstatisticaResultado(
              dsRotulo: 'Recorde',
              dsValor: '${estado.vlRecorde}',
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<Jogo2048Estado>(jogo2048Provider, (Jogo2048Estado? anterior, Jogo2048Estado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo));

    final ThemeData tema = Theme.of(context);
    final Jogo2048Estado estado = ref.watch(jogo2048Provider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FundoApp(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18.0, 4.0, 18.0, 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                CabecalhoJogo(
                  onVoltar: () => _voltar(context),
                  dsTitulo: '2048',
                  acaoDireita: PilulaInfo(
                    dsTexto: '${estado.vlPontuacao} pts',
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    PilulaInfo(
                      dsTexto: 'Maior: ${estado.vlMaiorPeca}',
                    ),
                    PilulaInfo(
                      dsTexto: 'Recorde: ${estado.vlRecorde} pts',
                      icone: Icons.emoji_events_rounded,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 14.0,
                ),
                Tabuleiro2048Widget(onDeslizar: (Direcao2048 direcao) => _deslizar(ref, direcao), listaPeca: estado.listaPeca),
                const SizedBox(
                  height: 14.0,
                ),
                Text(
                  'Deslize no tabuleiro ou use as setas do teclado',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(
                  height: 14.0,
                ),
                BotaoJogo(onTap: () => _reiniciar(ref), dsRotulo: 'Novo jogo', icone: Icons.refresh_rounded, expandido: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
