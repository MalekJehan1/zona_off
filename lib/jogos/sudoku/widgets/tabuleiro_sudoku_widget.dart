import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/sudoku/sudoku_regras.dart';

class TabuleiroSudokuWidget extends StatelessWidget {
  final ValueChanged<int> onSelecionarCasa;
  final List<int> listaDada;
  final List<int> listaAtual;
  final Set<int> listaConflito;
  final int? indiceSelecionado;

  const TabuleiroSudokuWidget({
    super.key,
    required this.onSelecionarCasa,
    required this.listaDada,
    required this.listaAtual,
    required this.listaConflito,
    required this.indiceSelecionado,
  });

  void _tocarCasa(int indice) {
    onSelecionarCasa(indice);
  }

  Widget _montarCasa(BuildContext context, int indice) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final int nrLinha = indice ~/ SudokuRegras.qtLado;
    final int nrColuna = indice % SudokuRegras.qtLado;
    final int vlCasa = listaAtual[indice];
    final bool dada = listaDada[indice] != 0;
    final bool selecionada = indice == indiceSelecionado;
    final bool emConflito = listaConflito.contains(indice);
    final int? indiceAlvo = indiceSelecionado;
    final int nrLinhaAlvo = indiceAlvo == null ? -1 : indiceAlvo ~/ SudokuRegras.qtLado;
    final int nrColunaAlvo = indiceAlvo == null ? -1 : indiceAlvo % SudokuRegras.qtLado;
    final int vlAlvo = indiceAlvo == null ? 0 : listaAtual[indiceAlvo];
    final bool destacada = !selecionada && (nrLinha == nrLinhaAlvo || nrColuna == nrColunaAlvo || (vlAlvo != 0 && vlCasa == vlAlvo));
    final Color corBordaForte = cores.usaNeon ? cores.corCiano : cores.corTinta;

    Color corFundo = cores.usaNeon ? cores.corFundo : cores.corSuperficie;

    if (destacada) {
      corFundo = cores.buscarCorSudokuDestaque();
    }

    if (emConflito) {
      corFundo = cores.buscarCorSudokuConflitoFundo();
    }

    if (selecionada) {
      corFundo = cores.usaNeon ? cores.corCiano : cores.corVioleta;
    }

    Color corTexto = dada ? cores.corTinta : cores.corDestaqueTexto;

    if (emConflito) {
      corTexto = cores.buscarCorSudokuConflitoTexto();
    }

    if (selecionada) {
      corTexto = cores.buscarCorSudokuSelecionadoTexto();
    }

    final double vlBordaDireita = nrColuna == 2 || nrColuna == 5 ? 2.0 : (nrColuna == 8 ? 0.0 : 0.8);
    final double vlBordaBaixo = nrLinha == 2 || nrLinha == 5 ? 2.0 : (nrLinha == 8 ? 0.0 : 0.8);

    return GestureDetector(
      onTap: () => _tocarCasa(indice),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: corFundo,
          border: Border(
            right: vlBordaDireita == 0.0
                ? BorderSide.none
                : BorderSide(
                    color: nrColuna == 2 || nrColuna == 5 ? corBordaForte : cores.corLinha,
                    width: vlBordaDireita,
                  ),
            bottom: vlBordaBaixo == 0.0
                ? BorderSide.none
                : BorderSide(
                    color: nrLinha == 2 || nrLinha == 5 ? corBordaForte : cores.corLinha,
                    width: vlBordaBaixo,
                  ),
          ),
        ),
        child: Text(
          vlCasa == 0 ? '' : '$vlCasa',
          style: tema.textTheme.titleMedium?.copyWith(color: corTexto, fontSize: 18.0, fontWeight: dada ? FontWeight.w800 : FontWeight.w600, height: 1.0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Color corBordaForte = cores.usaNeon ? cores.corCiano : cores.corTinta;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: corBordaForte,
            width: 2.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: SudokuRegras.qtTotalCasa,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: SudokuRegras.qtLado,
          ),
          itemBuilder: (BuildContext context, int indice) => _montarCasa(context, indice),
        ),
      ),
    );
  }
}
