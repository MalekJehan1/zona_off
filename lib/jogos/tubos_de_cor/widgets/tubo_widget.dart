import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/tubos_de_cor/tubos_de_cor_regras.dart';

class TuboWidget extends StatelessWidget {
  final VoidCallback onTocar;
  final List<int> listaSegmento;
  final bool selecionado;
  final double vlLargura;
  final double vlAltura;

  const TuboWidget({super.key, required this.onTocar, required this.listaSegmento, required this.selecionado, required this.vlLargura, required this.vlAltura});

  void _acionarToque() {
    onTocar();
  }

  List<BoxShadow> _montarSombras(CoresJogo cores) {
    if (cores.usaNeon) {
      final Color corBrilho = selecionado ? cores.corLima : cores.corCiano;
      final double vlRaio = selecionado ? 16.0 : 10.0;
      final double vlOpacidade = selecionado ? 0.5 : 0.22;

      return <BoxShadow>[
        BoxShadow(
          color: corBrilho.withValues(alpha: vlOpacidade),
          blurRadius: vlRaio,
        ),
      ];
    }

    return <BoxShadow>[BoxShadow(color: selecionado ? cores.corSolEscuro : cores.corLinha, offset: const Offset(0.0, 5.0))];
  }

  Widget _montarSegmento(BuildContext context, int cdCor, bool primeiroBase, double vlAlturaSegmento, double vlRaioBase) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Color corLiquido = cores.buscarCorLiquidoTubos(cdCor);
    final BorderRadius raio = primeiroBase
        ? BorderRadius.vertical(top: const Radius.circular(4.0), bottom: Radius.circular(vlRaioBase))
        : BorderRadius.circular(4.0);

    return Container(
      height: vlAlturaSegmento,
      margin: const EdgeInsets.only(
        top: 2.0,
      ),
      decoration: BoxDecoration(
        color: corLiquido,
        borderRadius: raio,
        boxShadow: cores.usaNeon ? <BoxShadow>[BoxShadow(color: corLiquido.withValues(alpha: 0.45), blurRadius: 8.0)] : null,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 5.0,
          decoration: BoxDecoration(
            color: cores.corTextoSobreDestaque.withValues(alpha: 0.28),
            borderRadius: primeiroBase
                ? BorderRadius.only(topLeft: const Radius.circular(4.0), bottomLeft: Radius.circular(vlRaioBase))
                : BorderRadius.circular(4.0),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Color corBorda = cores.usaNeon
        ? (selecionado ? cores.corLima : cores.corCiano.withValues(alpha: 0.65))
        : (selecionado ? cores.corSol : cores.corLinha);

    final Color corFundo = cores.usaNeon ? cores.corSuperficie.withValues(alpha: 0.35) : cores.corSuperficie.withValues(alpha: 0.92);
    final double vlLarguraBorda = selecionado ? 3.0 : 2.5;
    final double vlRaioTubo = vlLargura * 0.5;
    final double vlRecuo = 4.0;
    final double vlAlturaInterna = vlAltura - (vlRecuo * 2.0) - (vlLarguraBorda * 2.0) - 10.0;
    final double vlAlturaSegmento = ((vlAlturaInterna - (2.0 * TubosDeCorRegras.qtCapacidade)) / TubosDeCorRegras.qtCapacidade).clamp(16.0, 42.0);
    final double vlRaioBase = (vlRaioTubo - vlRecuo - 2.0).clamp(8.0, 20.0);
    final List<Widget> listaCamada = <Widget>[];

    for (int indice = listaSegmento.length - 1; indice >= 0; indice--) {
      final bool primeiroBase = indice == 0;

      listaCamada.add(_montarSegmento(context, listaSegmento[indice], primeiroBase, vlAlturaSegmento, vlRaioBase));
    }

    return GestureDetector(
      onTap: () => _acionarToque(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        width: vlLargura,
        height: vlAltura,
        transform: Matrix4.translationValues(0.0, selecionado ? -14.0 : 0.0, 0.0),
        padding: EdgeInsets.all(vlRecuo),
        decoration: BoxDecoration(
          color: corFundo,
          borderRadius: BorderRadius.vertical(top: const Radius.circular(6.0), bottom: Radius.circular(vlRaioTubo)),
          border: Border.all(
            color: corBorda,
            width: vlLarguraBorda,
          ),
          boxShadow: _montarSombras(cores),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: listaCamada,
        ),
      ),
    );
  }
}
