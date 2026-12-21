import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaQuebraTijolosWidget extends StatelessWidget {
  const MiniaturaQuebraTijolosWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return SizedBox(
      width: 78.0,
      height: 64.0,
      child: CustomPaint(painter: _PintorMiniaturaQuebraTijolos(cores: cores)),
    );
  }
}

class _PintorMiniaturaQuebraTijolos extends CustomPainter {
  final CoresJogo cores;

  const _PintorMiniaturaQuebraTijolos({required this.cores});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint tintaTijolo = Paint();

    for (int nrLinha = 0; nrLinha < 2; nrLinha++) {
      for (int nrColuna = 0; nrColuna < 3; nrColuna++) {
        final double vlX = 4.0 + nrColuna * 24.0;
        final double vlY = 6.0 + nrLinha * 14.0;
        final Rect retangulo = Rect.fromLTWH(vlX, vlY, 21.0, 10.0);

        tintaTijolo.color = cores.buscarCorTijolo(nrLinha * 2 + nrColuna);
        canvas.drawRRect(RRect.fromRectAndRadius(retangulo, const Radius.circular(3.0)), tintaTijolo);
      }
    }

    final Paint tintaBola = Paint()..color = cores.usaNeon ? cores.corLima : cores.corTextoSobreDestaque;
    final Paint tintaRaquete = Paint()..color = cores.usaNeon ? cores.corCiano : cores.corVioleta;

    canvas.drawCircle(const Offset(45.0, 42.0), 5.0, tintaBola);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20.0, 52.0, 38.0, 8.0), const Radius.circular(4.0)), tintaRaquete);
  }

  @override
  bool shouldRepaint(covariant _PintorMiniaturaQuebraTijolos oldDelegate) {
    return oldDelegate.cores != cores;
  }
}
