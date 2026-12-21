import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaDeslizaWidget extends StatelessWidget {
  final double vlTamanhoCelula;

  const MiniaturaDeslizaWidget({super.key, this.vlTamanhoCelula = 22.0});

  Widget _montarPeca(BuildContext context, String dsValor) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;

    if (dsValor.isEmpty) {
      return SizedBox(
        width: vlTamanhoCelula,
        height: vlTamanhoCelula,
      );
    }

    return Container(
      width: vlTamanhoCelula,
      height: vlTamanhoCelula,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cores.usaNeon ? cores.corFundo : cores.corTextoSobreDestaque,
        borderRadius: BorderRadius.circular(5.0),
        border: cores.usaNeon ? Border.all(color: cores.corCiano, width: 1.0) : null,
        boxShadow: cores.usaNeon
            ? <BoxShadow>[BoxShadow(color: cores.corCiano.withValues(alpha: 0.45), blurRadius: 6.0)]
            : <BoxShadow>[BoxShadow(color: cores.corTinta.withValues(alpha: 0.16), offset: const Offset(0.0, 2.0))],
      ),
      child: Text(
        dsValor,
        style: tema.textTheme.labelLarge?.copyWith(fontSize: vlTamanhoCelula * 0.5, color: cores.usaNeon ? cores.corCiano : cores.corTinta, height: 1.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const List<List<String>> listaLinha = <List<String>>[
      <String>['1', '2', '3'],
      <String>['4', '5', '6'],
      <String>['7', '8', ''],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(listaLinha.length, (int nrLinha) {
        final double vlMargemInferior = nrLinha < 2 ? 3.0 : 0.0;

        return Padding(
          padding: EdgeInsets.only(
            bottom: vlMargemInferior,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(listaLinha[nrLinha].length, (int nrColuna) {
              final double vlMargemDireita = nrColuna < 2 ? 3.0 : 0.0;

              return Padding(
                padding: EdgeInsets.only(
                  right: vlMargemDireita,
                ),
                child: _montarPeca(context, listaLinha[nrLinha][nrColuna]),
              );
            }),
          ),
        );
      }),
    );
  }
}
