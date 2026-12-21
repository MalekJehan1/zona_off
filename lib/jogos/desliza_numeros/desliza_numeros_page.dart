import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/componentes/cabecalho_jogo.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/componentes/dialogo_resultado.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/componentes/seletor_opcao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/tema/fundo_app.dart';
import 'package:zona_off/jogos/desliza_numeros/desliza_numeros_estado.dart';
import 'package:zona_off/jogos/desliza_numeros/desliza_numeros_notifier.dart';
import 'package:zona_off/jogos/desliza_numeros/desliza_numeros_regras.dart';
import 'package:zona_off/jogos/desliza_numeros/widgets/tabuleiro_desliza_widget.dart';

class DeslizaNumerosPage extends ConsumerWidget {
  const DeslizaNumerosPage({super.key});

  static const List<OpcaoSeletor<int>> _listaTamanho = <OpcaoSeletor<int>>[
    OpcaoSeletor<int>(valor: 3, dsRotulo: '3×3'),
    OpcaoSeletor<int>(valor: 4, dsRotulo: '4×4'),
    OpcaoSeletor<int>(valor: 5, dsRotulo: '5×5'),
    OpcaoSeletor<int>(valor: 6, dsRotulo: '6×6'),
    OpcaoSeletor<int>(valor: 7, dsRotulo: '7×7'),
    OpcaoSeletor<int>(valor: 8, dsRotulo: '8×8'),
  ];

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _trocarTamanho(WidgetRef ref, int qtLado) {
    ref.read(deslizaNumerosProvider.notifier).trocarTamanho(qtLado);
  }

  void _tocarPeca(WidgetRef ref, int indice) {
    ref.read(deslizaNumerosProvider.notifier).deslizarPeca(indice);
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(deslizaNumerosProvider.notifier).reiniciarPartida();
  }

  void _jogarNovamenteDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    _reiniciar(ref);
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, DeslizaNumerosEstado? anterior, DeslizaNumerosEstado proximo) {
    if (!proximo.resolvido || (anterior?.resolvido ?? false)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, ref, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, WidgetRef ref, DeslizaNumerosEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _jogarNovamenteDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: estado.novoRecorde ? 'Novo recorde!' : 'Você resolveu!',
          dsSubtitulo: 'Tabuleiro ${estado.qtLado}×${estado.qtLado}',
          listaEstatistica: <EstatisticaResultado>[
            EstatisticaResultado(
              dsRotulo: 'Movimentos',
              dsValor: '${estado.qtMovimento}',
            ),
            EstatisticaResultado(dsRotulo: 'Tempo', dsValor: DeslizaNumerosRegras.formatarTempo(estado.qtSegundo)),
          ],
        );
      },
    );
  }

  String _formatarRecorde(RecordeDesliza? recorde) {
    if (recorde == null) {
      return '—';
    }

    return '${recorde.qtMovimento} mov · ${DeslizaNumerosRegras.formatarTempo(recorde.qtSegundo)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<DeslizaNumerosEstado>(
      deslizaNumerosProvider,
      (DeslizaNumerosEstado? anterior, DeslizaNumerosEstado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo),
    );

    final ThemeData tema = Theme.of(context);
    final DeslizaNumerosEstado estado = ref.watch(deslizaNumerosProvider);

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
                  dsTitulo: 'Desliza Números',
                  acaoDireita: PilulaInfo(dsTexto: DeslizaNumerosRegras.formatarTempo(estado.qtSegundo), icone: Icons.timer_rounded),
                ),
                SeletorOpcao<int>(onSelecionar: (int qtLado) => _trocarTamanho(ref, qtLado), listaOpcao: _listaTamanho, valorSelecionado: estado.qtLado),
                const SizedBox(
                  height: 12.0,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    PilulaInfo(
                      dsTexto: '${estado.qtMovimento} mov',
                    ),
                    PilulaInfo(
                      dsTexto: 'Recorde: ${_formatarRecorde(estado.recordeAtual)}',
                      icone: Icons.emoji_events_rounded,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 12.0,
                ),
                CartaoTabuleiro(
                  child: TabuleiroDeslizaWidget(onTocarPeca: (int indice) => _tocarPeca(ref, indice), qtLado: estado.qtLado, listaPeca: estado.listaPeca),
                ),
                const SizedBox(
                  height: 14.0,
                ),
                Text(
                  'Toque numa peça na linha ou coluna do espaço vazio',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(
                  height: 14.0,
                ),
                BotaoJogo(onTap: () => _reiniciar(ref), dsRotulo: 'Embaralhar', icone: Icons.shuffle_rounded, expandido: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
