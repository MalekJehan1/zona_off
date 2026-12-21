import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/desliza_numeros/desliza_numeros_regras.dart';

class TabuleiroDeslizaWidget extends StatelessWidget {
  final ValueChanged<int> onTocarPeca;
  final int qtLado;
  final List<int> listaPeca;

  const TabuleiroDeslizaWidget({super.key, required this.onTocarPeca, required this.qtLado, required this.listaPeca});

  void _tocarPeca(int indice) {
    onTocarPeca(indice);
  }

  Widget _montarPeca(BuildContext context, int vlPeca, int indice, double vlTamanhoCelula, double vlEspaco) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final bool noLugar = DeslizaNumerosRegras.verificarPecaNoLugar(vlPeca, indice);
    final int nrLinha = indice ~/ qtLado;
    final int nrColuna = indice % qtLado;
    final Color corTexto = noLugar ? cores.corPecaDeslizaOkTexto : cores.corPecaDeslizaTexto;
    final Color corDegrau = noLugar ? cores.corDegrauDeslizaOk : cores.corDegrauDesliza;
    final double vlFonte = (vlTamanhoCelula * 0.44).clamp(13.0, 34.0);
    final double vlRaio = (vlTamanhoCelula * 0.22).clamp(6.0, 12.0);
    final double vlDegrau = qtLado >= 7 ? 2.5 : 4.0;
    final List<BoxShadow> listaSombra = cores.usaNeon
        ? <BoxShadow>[BoxShadow(color: corDegrau.withValues(alpha: 0.35), blurRadius: qtLado >= 7 ? 0.0 : 8.0)]
        : <BoxShadow>[BoxShadow(color: corDegrau, offset: Offset(0.0, vlDegrau))];

    return AnimatedPositioned(
      key: ValueKey<int>(vlPeca),
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      left: nrColuna * vlTamanhoCelula + vlEspaco / 2.0,
      top: nrLinha * vlTamanhoCelula + vlEspaco / 2.0,
      width: vlTamanhoCelula - vlEspaco,
      height: vlTamanhoCelula - vlEspaco,
      child: GestureDetector(
        onTap: () => _tocarPeca(indice),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: cores.corPecaDesliza,
            borderRadius: BorderRadius.circular(vlRaio),
            border: cores.usaNeon ? Border.all(color: corDegrau, width: qtLado >= 7 ? 1.0 : 1.5) : null,
            boxShadow: listaSombra,
          ),
          child: Text(
            '$vlPeca',
            style: tema.textTheme.titleLarge?.copyWith(color: corTexto, fontSize: vlFonte, height: 1.0),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final double vlEspaco = qtLado >= 7 ? 3.5 : 5.0;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        padding: EdgeInsets.all(vlEspaco / 2.0),
        decoration: BoxDecoration(
          color: cores.corFundoDesliza,
          borderRadius: BorderRadius.circular(16.0),
          border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double vlTamanhoCelula = constraints.maxWidth / qtLado;
            final List<Widget> listaFilho = <Widget>[];

            for (int indice = 0; indice < listaPeca.length; indice++) {
              final int vlPeca = listaPeca[indice];

              if (vlPeca == 0) {
                continue;
              }

              listaFilho.add(_montarPeca(context, vlPeca, indice, vlTamanhoCelula, vlEspaco));
            }

            return Stack(
              children: listaFilho,
            );
          },
        ),
      ),
    );
  }
}
