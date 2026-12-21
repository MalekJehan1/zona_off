import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/componentes/cabecalho_jogo.dart';
import 'package:zona_off/core/componentes/dialogo_resultado.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/core/tema/fundo_app.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_estado.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_notifier.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_regras.dart';
import 'package:zona_off/jogos/hexagonos/widgets/area_jogo_hexagonos_widget.dart';

class HexagonosPage extends ConsumerWidget {
  const HexagonosPage({super.key});

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _selecionarPeca(WidgetRef ref, int indice) {
    ref.read(hexagonosProvider.notifier).selecionarPeca(indice);
  }

  void _encaixarPeca(WidgetRef ref, CoordenadaHexagono origem) {
    ref.read(hexagonosProvider.notifier).encaixarPeca(origem);
  }

  void _encaixarPecaPorIndice(WidgetRef ref, int indicePeca, CoordenadaHexagono origem) {
    ref.read(hexagonosProvider.notifier).encaixarPecaPorIndice(indicePeca, origem);
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(hexagonosProvider.notifier).reiniciarPartida();
  }

  void _reiniciarDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    _reiniciar(ref);
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, HexagonosEstado? anterior, HexagonosEstado proximo) {
    if (!proximo.fimDeJogo || (anterior?.fimDeJogo ?? false)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, ref, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, WidgetRef ref, HexagonosEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _reiniciarDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: 'Fim de jogo!',
          dsSubtitulo: estado.novoRecorde ? 'Novo recorde!' : 'Sem espaço para as peças restantes',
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
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<HexagonosEstado>(
      hexagonosProvider,
      (HexagonosEstado? anterior, HexagonosEstado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final HexagonosEstado estado = ref.watch(hexagonosProvider);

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
                  dsTitulo: 'Hexágonos',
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
                      dsTexto: '3 eixos',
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
                AreaJogoHexagonosWidget(
                  onSelecionarPeca: (int indice) => _selecionarPeca(ref, indice),
                  onEncaixarPeca: (CoordenadaHexagono origem) => _encaixarPeca(ref, origem),
                  onEncaixarPecaPorIndice: (int indicePeca, CoordenadaHexagono origem) => _encaixarPecaPorIndice(ref, indicePeca, origem),
                  listaCelula: estado.listaCelula,
                  listaPeca: estado.listaPeca,
                  listaIndiceLimpando: estado.listaIndiceLimpando,
                  indiceSelecionado: estado.indiceSelecionado,
                  animandoSaida: estado.animandoSaida,
                  fimDeJogo: estado.fimDeJogo,
                ),
                const SizedBox(
                  height: 16.0,
                ),
                BotaoJogo(
                  onTap: () => _reiniciar(ref),
                  dsRotulo: 'Novo jogo',
                  icone: Icons.refresh_rounded,
                  expandido: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
