import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaBlocosWidget extends StatelessWidget {
  const MiniaturaBlocosWidget({super.key});

  static const int _qtLado = 4;
  static const List<int> _listaCorExemplo = <int>[5, 5, -1, 2, 5, -1, 2, 2, 1, 1, 1, 2, -1, 1, -1, -1];

  Widget _montarCelula(BuildContext context, int cdCor) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final bool preenchida = cdCor >= 0;
    final Color corFundo = preenchida ? cores.buscarCorPecaBlocos(cdCor) : cores.corTextoSobreDestaque.withValues(alpha: cores.usaNeon ? 0.14 : 0.35);

    return Container(
      width: 15.0,
      height: 15.0,
      decoration: BoxDecoration(
        color: corFundo,
        borderRadius: BorderRadius.circular(4.0),
        boxShadow: preenchida && cores.usaNeon ? <BoxShadow>[BoxShadow(color: corFundo.withValues(alpha: 0.4), blurRadius: 5.0)] : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> listaLinha = <Widget>[];

    for (int nrLinha = 0; nrLinha < _qtLado; nrLinha++) {
      if (nrLinha > 0) {
        listaLinha.add(
          const SizedBox(
            height: 3.0,
          ),
        );
      }

      final List<Widget> listaCelula = <Widget>[];

      for (int nrColuna = 0; nrColuna < _qtLado; nrColuna++) {
        if (nrColuna > 0) {
          listaCelula.add(
            const SizedBox(
              width: 3.0,
            ),
          );
        }

        final int cdCor = _listaCorExemplo[nrLinha * _qtLado + nrColuna];

        listaCelula.add(_montarCelula(context, cdCor));
      }

      listaLinha.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: listaCelula,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: listaLinha,
    );
  }
}
