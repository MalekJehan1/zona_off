import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/componentes/cabecalho_jogo.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/componentes/dialogo_resultado.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/componentes/seletor_opcao.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/core/tema/fundo_app.dart';
import 'package:zona_off/jogos/sudoku/sudoku_estado.dart';
import 'package:zona_off/jogos/sudoku/sudoku_notifier.dart';
import 'package:zona_off/jogos/sudoku/sudoku_regras.dart';
import 'package:zona_off/jogos/sudoku/widgets/tabuleiro_sudoku_widget.dart';

class SudokuPage extends ConsumerWidget {
  const SudokuPage({super.key});

  static const List<OpcaoSeletor<DificuldadeSudoku>> _listaDificuldade = <OpcaoSeletor<DificuldadeSudoku>>[
    OpcaoSeletor<DificuldadeSudoku>(valor: DificuldadeSudoku.facil, dsRotulo: 'Fácil'),
    OpcaoSeletor<DificuldadeSudoku>(valor: DificuldadeSudoku.medio, dsRotulo: 'Médio'),
    OpcaoSeletor<DificuldadeSudoku>(valor: DificuldadeSudoku.dificil, dsRotulo: 'Difícil'),
  ];

  void _voltar(BuildContext context) {
    context.pop();
  }

  void _trocarDificuldade(WidgetRef ref, DificuldadeSudoku dificuldade) {
    ref.read(sudokuProvider.notifier).trocarDificuldade(dificuldade);
  }

  void _selecionarCasa(WidgetRef ref, int indice) {
    ref.read(sudokuProvider.notifier).selecionarCasa(indice);
  }

  void _preencherNumero(WidgetRef ref, int nrDigito) {
    ref.read(sudokuProvider.notifier).preencherNumero(nrDigito);
  }

  void _reiniciar(WidgetRef ref) {
    ref.read(sudokuProvider.notifier).reiniciarPartida();
  }

  void _jogarNovamenteDoDialogo(BuildContext dialogoContext, WidgetRef ref) {
    Navigator.of(dialogoContext).pop();
    _reiniciar(ref);
  }

  void _voltarDoDialogo(BuildContext dialogoContext, BuildContext pageContext) {
    Navigator.of(dialogoContext).pop();
    _voltar(pageContext);
  }

  void _tratarMudancaEstado(BuildContext context, WidgetRef ref, SudokuEstado? anterior, SudokuEstado proximo) {
    if (!proximo.resolvido || (anterior?.resolvido ?? false)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _mostrarResultado(context, ref, proximo);
      }
    });
  }

  void _mostrarResultado(BuildContext context, WidgetRef ref, SudokuEstado estado) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogoContext) {
        return DialogoResultado(
          onJogarNovamente: () => _jogarNovamenteDoDialogo(dialogoContext, ref),
          onVoltar: () => _voltarDoDialogo(dialogoContext, context),
          dsTitulo: 'Sudoku resolvido!',
          dsSubtitulo: 'Dificuldade: ${SudokuRegras.buscarRotuloDificuldade(estado.dificuldade)}',
          listaEstatistica: <EstatisticaResultado>[
            EstatisticaResultado(
              dsRotulo: 'Fácil',
              dsValor: '${estado.recorde.qtResolvidoFacil}',
            ),
            EstatisticaResultado(
              dsRotulo: 'Médio',
              dsValor: '${estado.recorde.qtResolvidoMedio}',
            ),
            EstatisticaResultado(
              dsRotulo: 'Difícil',
              dsValor: '${estado.recorde.qtResolvidoDificil}',
            ),
          ],
        );
      },
    );
  }

  int _contarResolvidosDificuldade(SudokuEstado estado) {
    switch (estado.dificuldade) {
      case DificuldadeSudoku.facil:
        return estado.recorde.qtResolvidoFacil;
      case DificuldadeSudoku.medio:
        return estado.recorde.qtResolvidoMedio;
      case DificuldadeSudoku.dificil:
        return estado.recorde.qtResolvidoDificil;
    }
  }

  Widget _montarBotaoNumero(BuildContext context, WidgetRef ref, int nrDigito) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final bool apagar = nrDigito == 0;

    return GestureDetector(
      onTap: () => _preencherNumero(ref, nrDigito),
      child: Container(
        height: 46.0,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cores.corSuperficie,
          borderRadius: BorderRadius.circular(13.0),
          border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
          boxShadow: cores.usaNeon ? null : <BoxShadow>[BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 4.0))],
        ),
        child: apagar
            ? Icon(Icons.backspace_outlined, size: 20.0, color: cores.corTinta)
            : Text('$nrDigito', style: tema.textTheme.titleLarge?.copyWith(color: cores.corTinta, height: 1.0)),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<SudokuEstado>(sudokuProvider, (SudokuEstado? anterior, SudokuEstado proximo) => _tratarMudancaEstado(context, ref, anterior, proximo));

    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final SudokuEstado estado = ref.watch(sudokuProvider);
    final int qtResolvido = _contarResolvidosDificuldade(estado);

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
                  dsTitulo: 'Sudoku',
                  acaoDireita: PilulaInfo(
                    dsTexto: '$qtResolvido resolvidos',
                  ),
                ),
                SeletorOpcao<DificuldadeSudoku>(
                  onSelecionar: (DificuldadeSudoku dificuldade) => _trocarDificuldade(ref, dificuldade),
                  listaOpcao: _listaDificuldade,
                  valorSelecionado: estado.dificuldade,
                  rolavel: false,
                ),
                const SizedBox(
                  height: 12.0,
                ),
                CartaoTabuleiro(
                  child: estado.gerando
                      ? AspectRatio(
                          aspectRatio: 1.0,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                CircularProgressIndicator(
                                  color: cores.corDestaqueTexto,
                                ),
                                const SizedBox(
                                  height: 12.0,
                                ),
                                Text(
                                  'Gerando tabuleiro único...',
                                  style: tema.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        )
                      : TabuleiroSudokuWidget(
                          onSelecionarCasa: (int indice) => _selecionarCasa(ref, indice),
                          listaDada: estado.listaDada,
                          listaAtual: estado.listaAtual,
                          listaConflito: estado.listaConflito,
                          indiceSelecionado: estado.indiceSelecionado,
                        ),
                ),
                const SizedBox(
                  height: 14.0,
                ),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 5,
                  mainAxisSpacing: 8.0,
                  crossAxisSpacing: 8.0,
                  childAspectRatio: 1.25,
                  children: <Widget>[
                    for (int nrDigito = 1; nrDigito <= 9; nrDigito++) _montarBotaoNumero(context, ref, nrDigito),
                    _montarBotaoNumero(context, ref, 0),
                  ],
                ),
                const SizedBox(
                  height: 14.0,
                ),
                BotaoJogo(onTap: estado.gerando ? null : () => _reiniciar(ref), dsRotulo: 'Novo tabuleiro', icone: Icons.refresh_rounded, expandido: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
