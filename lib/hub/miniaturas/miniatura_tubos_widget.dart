import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaTubosWidget extends StatelessWidget {
  const MiniaturaTubosWidget({super.key});

  static const List<List<int>> _listaTuboExemplo = <List<int>>[
    <int>[0, 1, 2],
    <int>[1, 3, 0, 1],
    <int>[2, 2],
  ];

  Widget _montarTubo(BuildContext context, List<int> listaSegmento) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Color corBorda = cores.usaNeon ? cores.corCiano : cores.corTextoSobreDestaque;
    final List<Widget> listaCamada = <Widget>[];

    for (int indice = listaSegmento.length - 1; indice >= 0; indice--) {
      final Color corLiquido = cores.buscarCorLiquidoTubos(listaSegmento[indice]);

      listaCamada.add(
        Container(
          height: 10.0,
          margin: const EdgeInsets.only(
            top: 1.5,
          ),
          decoration: BoxDecoration(color: corLiquido, borderRadius: BorderRadius.circular(3.0)),
        ),
      );
    }

    return Container(
      width: 18.0,
      height: 54.0,
      padding: const EdgeInsets.all(2.0),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(9.0)),
        border: Border(
          left: BorderSide(
            color: corBorda,
            width: 2.0,
          ),
          right: BorderSide(
            color: corBorda,
            width: 2.0,
          ),
          bottom: BorderSide(
            color: corBorda,
            width: 2.0,
          ),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: listaCamada,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> listaFilho = <Widget>[];

    for (int indice = 0; indice < _listaTuboExemplo.length; indice++) {
      if (indice > 0) {
        listaFilho.add(
          const SizedBox(
            width: 7.0,
          ),
        );
      }

      listaFilho.add(_montarTubo(context, _listaTuboExemplo[indice]));
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: listaFilho,
    );
  }
}
