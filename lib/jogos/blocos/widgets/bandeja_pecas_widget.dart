import 'package:flutter/material.dart';
import 'package:zona_off/core/componentes/bandeja_pecas.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/blocos/blocos_regras.dart';

class BandejaPecasWidget extends StatelessWidget {
  final ValueChanged<int> onSelecionarPeca;
  final void Function(int indice, Offset posicaoGlobal)? onIniciarArraste;
  final ValueChanged<Offset>? onAtualizarArraste;
  final VoidCallback? onFinalizarArraste;
  final VoidCallback? onCancelarArraste;
  final List<PecaBloco?> listaPeca;
  final int? indiceSelecionado;
  final int? indiceArrastando;

  const BandejaPecasWidget({
    super.key,
    required this.onSelecionarPeca,
    required this.listaPeca,
    required this.indiceSelecionado,
    this.onIniciarArraste,
    this.onAtualizarArraste,
    this.onFinalizarArraste,
    this.onCancelarArraste,
    this.indiceArrastando,
  });

  bool _verificarVazio(int indice) {
    return listaPeca[indice] == null;
  }

  Widget _montarDesenhoPeca(BuildContext context, int indice) {
    final PecaBloco peca = listaPeca[indice]!;
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Color corPeca = cores.buscarCorPecaBlocos(peca.cdCor);
    final double vlTamanhoCelula = (peca.qtLargura >= 4 || peca.qtAltura >= 4) ? 13.0 : 16.0;
    const double vlEspaco = 2.0;
    final double vlPasso = vlTamanhoCelula + vlEspaco;
    final double vlLargura = peca.qtLargura * vlTamanhoCelula + (peca.qtLargura - 1) * vlEspaco;
    final double vlAltura = peca.qtAltura * vlTamanhoCelula + (peca.qtAltura - 1) * vlEspaco;
    final List<Widget> listaQuadrado = <Widget>[];

    for (final PosicaoBloco posicao in peca.listaPosicao) {
      listaQuadrado.add(
        Positioned(
          left: posicao.nrColuna * vlPasso,
          top: posicao.nrLinha * vlPasso,
          width: vlTamanhoCelula,
          height: vlTamanhoCelula,
          child: Container(
            decoration: BoxDecoration(
              color: corPeca,
              borderRadius: BorderRadius.circular(4.0),
              boxShadow: cores.usaNeon
                  ? <BoxShadow>[
                      BoxShadow(
                        color: corPeca.withValues(
                          alpha: 0.4,
                        ),
                        blurRadius: 6.0,
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: vlLargura,
      height: vlAltura,
      child: Stack(
        children: listaQuadrado,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BandejaPecas(
      onSelecionarPeca: (int indice) => onSelecionarPeca(indice),
      onIniciarArraste: onIniciarArraste == null ? null : (int indice, Offset posicaoGlobal) => onIniciarArraste!(indice, posicaoGlobal),
      onAtualizarArraste: onAtualizarArraste == null ? null : (Offset posicaoGlobal) => onAtualizarArraste!(posicaoGlobal),
      onFinalizarArraste: onFinalizarArraste == null ? null : () => onFinalizarArraste!(),
      onCancelarArraste: onCancelarArraste == null ? null : () => onCancelarArraste!(),
      qtPeca: listaPeca.length,
      verificarVazio: (int indice) => _verificarVazio(indice),
      construtorPeca: (BuildContext context, int indice) => _montarDesenhoPeca(context, indice),
      indiceSelecionado: indiceSelecionado,
      indiceArrastando: indiceArrastando,
    );
  }
}
