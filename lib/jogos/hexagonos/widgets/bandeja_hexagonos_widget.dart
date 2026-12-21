import 'package:flutter/material.dart';
import 'package:zona_off/core/componentes/bandeja_pecas.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_regras.dart';
import 'package:zona_off/jogos/hexagonos/widgets/tabuleiro_hexagonos_widget.dart';

class BandejaHexagonosWidget extends StatelessWidget {
  final ValueChanged<int> onSelecionarPeca;
  final void Function(int indice, Offset posicaoGlobal)? onIniciarArraste;
  final ValueChanged<Offset>? onAtualizarArraste;
  final VoidCallback? onFinalizarArraste;
  final VoidCallback? onCancelarArraste;
  final List<PecaHexagono?> listaPeca;
  final int? indiceSelecionado;
  final int? indiceArrastando;

  const BandejaHexagonosWidget({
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
    final PecaHexagono peca = listaPeca[indice]!;
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final double vlRaioHexagono = peca.listaCoordenada.length >= 4 ? 9.5 : 11.5;

    return CustomPaint(
      size: const Size(76.0, 68.0),
      painter: _PintorPecaBandejaHexagono(
        cores: cores,
        peca: peca,
        vlRaioHexagono: vlRaioHexagono,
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

class _PintorPecaBandejaHexagono extends CustomPainter {
  final CoresJogo cores;
  final PecaHexagono peca;
  final double vlRaioHexagono;

  const _PintorPecaBandejaHexagono({
    required this.cores,
    required this.peca,
    required this.vlRaioHexagono,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Color corPeca = cores.buscarCorPecaHexagonos(peca.cdCor);
    final List<PontoHexagono> listaPonto = <PontoHexagono>[];

    double vlMinimoX = double.infinity;
    double vlMaximoX = -double.infinity;
    double vlMinimoY = double.infinity;
    double vlMaximoY = -double.infinity;

    for (final CoordenadaHexagono coordenada in peca.listaCoordenada) {
      final PontoHexagono ponto = HexagonosRegras.calcularPixelPorCoordenada(coordenada, vlRaioHexagono);

      listaPonto.add(ponto);

      if (ponto.vlX < vlMinimoX) {
        vlMinimoX = ponto.vlX;
      }

      if (ponto.vlX > vlMaximoX) {
        vlMaximoX = ponto.vlX;
      }

      if (ponto.vlY < vlMinimoY) {
        vlMinimoY = ponto.vlY;
      }

      if (ponto.vlY > vlMaximoY) {
        vlMaximoY = ponto.vlY;
      }
    }

    final double vlCentroPecaX = (vlMinimoX + vlMaximoX) * 0.5;
    final double vlCentroPecaY = (vlMinimoY + vlMaximoY) * 0.5;
    final double vlDeslocamentoX = (size.width * 0.5) - vlCentroPecaX;
    final double vlDeslocamentoY = (size.height * 0.5) - vlCentroPecaY;
    final double vlRaioDesenho = vlRaioHexagono * 0.9;

    final Paint tintaPeca = Paint()..color = corPeca;

    for (final PontoHexagono ponto in listaPonto) {
      final Offset centro = Offset(ponto.vlX + vlDeslocamentoX, ponto.vlY + vlDeslocamentoY);
      final Path caminho = montarCaminhoHexagono(centro, vlRaioDesenho);

      if (cores.usaNeon) {
        final Paint tintaBrilho = Paint()
          ..color = corPeca.withValues(
            alpha: 0.4,
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

        canvas.drawPath(caminho, tintaBrilho);
      }

      canvas.drawPath(caminho, tintaPeca);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorPecaBandejaHexagono oldDelegate) {
    return oldDelegate.cores != cores || oldDelegate.peca != peca || oldDelegate.vlRaioHexagono != vlRaioHexagono;
  }
}
