import 'dart:math';

import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaParafusosWidget extends StatelessWidget {
  const MiniaturaParafusosWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return SizedBox(
      width: 68.0,
      height: 68.0,
      child: CustomPaint(
        painter: _PintorMiniaturaParafusos(
          cores: cores,
        ),
      ),
    );
  }
}

class _PintorMiniaturaParafusos extends CustomPainter {
  final CoresJogo cores;

  const _PintorMiniaturaParafusos({
    required this.cores,
  });

  void _desenharPlaca(Canvas canvas, Rect retangulo, Color corPlaca) {
    final RRect arredondado = RRect.fromRectAndRadius(retangulo, const Radius.circular(8.0));

    if (cores.usaNeon) {
      final Paint tintaBrilho = Paint()
        ..color = corPlaca.withValues(
          alpha: 0.32,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

      final Paint tintaFundo = Paint()
        ..color = Color.alphaBlend(
          corPlaca.withValues(
            alpha: 0.28,
          ),
          cores.corSuperficie,
        );

      final Paint tintaBorda = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = corPlaca;

      canvas.drawRRect(arredondado, tintaBrilho);
      canvas.drawRRect(arredondado, tintaFundo);
      canvas.drawRRect(arredondado, tintaBorda);
      return;
    }

    final Paint tintaSombra = Paint()
      ..color = cores.corTinta.withValues(
        alpha: 0.16,
      );

    final Paint tintaCorpo = Paint()..color = corPlaca;
    final RRect sombra = arredondado.shift(const Offset(0.0, 2.5));

    canvas.drawRRect(sombra, tintaSombra);
    canvas.drawRRect(arredondado, tintaCorpo);
  }

  void _desenharParafuso(Canvas canvas, Offset centro, double vlRaio) {
    final Paint tintaCabeca = Paint()..color = cores.usaNeon ? cores.corTextoSobreDestaque : cores.corSuperficie;
    final Paint tintaAro = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = cores.corTintaSuave;

    final Paint tintaFenda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = cores.usaNeon ? cores.corFundo : cores.corTinta;

    canvas.drawCircle(centro, vlRaio, tintaCabeca);
    canvas.drawCircle(centro, vlRaio, tintaAro);
    canvas.drawLine(
      Offset(centro.dx - vlRaio * 0.55, centro.dy + vlRaio * 0.35),
      Offset(centro.dx + vlRaio * 0.55, centro.dy - vlRaio * 0.35),
      tintaFenda,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double vlEscala = size.width / 76.0;

    canvas.save();
    canvas.scale(vlEscala);

    canvas.save();
    canvas.translate(38.0, 38.0);
    canvas.rotate(-pi / 8.0);
    _desenharPlaca(canvas, const Rect.fromLTWH(-27.0, -10.0, 54.0, 20.0), cores.buscarCorPlacaParafuso(1));
    _desenharParafuso(canvas, const Offset(-17.0, 0.0), 5.5);
    _desenharParafuso(canvas, const Offset(17.0, 0.0), 5.5);
    canvas.restore();

    canvas.save();
    canvas.translate(38.0, 38.0);
    canvas.rotate(pi / 6.0);
    _desenharPlaca(canvas, const Rect.fromLTWH(-26.0, -10.0, 52.0, 20.0), cores.buscarCorPlacaParafuso(0));
    _desenharParafuso(canvas, const Offset(-16.0, 0.0), 5.5);
    _desenharParafuso(canvas, const Offset(16.0, 0.0), 5.5);
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PintorMiniaturaParafusos oldDelegate) {
    return oldDelegate.cores != cores;
  }
}
