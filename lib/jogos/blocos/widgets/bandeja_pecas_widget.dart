import 'package:flutter/material.dart';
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

  void _selecionar(int indice) {
    onSelecionarPeca(indice);
  }

  void _iniciarArraste(int indice, DragStartDetails detalhes) {
    onIniciarArraste?.call(indice, detalhes.globalPosition);
  }

  void _atualizarArraste(DragUpdateDetails detalhes) {
    onAtualizarArraste?.call(detalhes.globalPosition);
  }

  void _finalizarArraste() {
    onFinalizarArraste?.call();
  }

  void _cancelarArraste() {
    onCancelarArraste?.call();
  }

  Widget _montarDesenhoPeca(BuildContext context, PecaBloco peca) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Color corPeca = cores.buscarCorPecaBlocos(peca.cdCor);
    final double vlTamanhoCelula = (peca.qtLargura >= 4 || peca.qtAltura >= 4) ? 13.0 : 16.0;
    final double vlEspaco = 2.0;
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
              boxShadow: cores.usaNeon ? <BoxShadow>[BoxShadow(color: corPeca.withValues(alpha: 0.4), blurRadius: 6.0)] : null,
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

  Widget _montarEspaco(BuildContext context, int indice) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final PecaBloco? peca = listaPeca[indice];
    final bool selecionada = peca != null && indiceSelecionado == indice;
    final bool arrastando = peca != null && indiceArrastando == indice;
    final Color corBorda = selecionada ? (cores.usaNeon ? cores.corLima : cores.corVioleta) : cores.corLinha;
    final Color corFundo = selecionada ? (cores.usaNeon ? cores.corSuperficieSecundaria : cores.corNavAtivoFundo) : cores.corSuperficie;
    final List<BoxShadow> listaSombra = cores.usaNeon
        ? (selecionada ? <BoxShadow>[BoxShadow(color: cores.corLima.withValues(alpha: 0.35), blurRadius: 14.0)] : <BoxShadow>[])
        : <BoxShadow>[BoxShadow(color: selecionada ? cores.corVioletaEscuro.withValues(alpha: 0.35) : cores.corLinha, offset: const Offset(0.0, 4.0))];

    return Expanded(
      child: GestureDetector(
        onTap: peca == null ? null : () => _selecionar(indice),
        onPanStart: peca == null ? null : (DragStartDetails detalhes) => _iniciarArraste(indice, detalhes),
        onPanUpdate: peca == null ? null : (DragUpdateDetails detalhes) => _atualizarArraste(detalhes),
        onPanEnd: peca == null ? null : (DragEndDetails detalhes) => _finalizarArraste(),
        onPanCancel: peca == null ? null : () => _cancelarArraste(),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          height: 86.0,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: peca == null ? cores.corSuperficieSecundaria.withValues(alpha: 0.45) : corFundo,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: peca == null ? cores.corLinha.withValues(alpha: 0.5) : corBorda, width: selecionada ? 2.5 : 1.2),
            boxShadow: peca == null ? null : listaSombra,
          ),
          child: peca == null ? const SizedBox.shrink() : Opacity(opacity: arrastando ? 0.25 : 1.0, child: _montarDesenhoPeca(context, peca)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> listaEspaco = <Widget>[];

    for (int indice = 0; indice < listaPeca.length; indice++) {
      if (indice > 0) {
        listaEspaco.add(
          const SizedBox(
            width: 10.0,
          ),
        );
      }

      listaEspaco.add(_montarEspaco(context, indice));
    }

    return Row(
      children: listaEspaco,
    );
  }
}
