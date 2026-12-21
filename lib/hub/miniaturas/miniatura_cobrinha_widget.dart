import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaCobrinhaWidget extends StatelessWidget {
  const MiniaturaCobrinhaWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return SizedBox(
      width: 82.0,
      height: 64.0,
      child: CustomPaint(painter: _PintorMiniaturaCobrinha(cores: cores)),
    );
  }
}

class _PintorMiniaturaCobrinha extends CustomPainter {
  final CoresJogo cores;

  const _PintorMiniaturaCobrinha({required this.cores});

  @override
  void paint(Canvas canvas, Size size) {
    final double vlEscala = size.width / 90.0;

    canvas.save();
    canvas.scale(vlEscala);

    final Color corCobra = cores.usaNeon ? cores.corCabecaCobrinha : cores.corTextoSobreDestaque;

    final Path tracoCorpo = Path()
      ..moveTo(10.0, 50.0)
      ..quadraticBezierTo(25.0, 50.0, 30.0, 36.0)
      ..quadraticBezierTo(36.0, 22.0, 52.0, 22.0)
      ..quadraticBezierTo(66.0, 22.0, 74.0, 18.0);

    final Paint tintaCorpo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12.0
      ..strokeCap = StrokeCap.round
      ..color = corCobra;

    final Paint tintaCabeca = Paint()..color = corCobra;
    final Paint tintaOlho = Paint()..color = cores.corOlhoCobrinha;
    final Paint tintaFruta = Paint()..color = cores.corCoral;

    canvas.drawPath(tracoCorpo, tintaCorpo);
    canvas.drawCircle(const Offset(75.0, 18.0), 9.5, tintaCabeca);
    canvas.drawCircle(const Offset(78.5, 15.0), 2.3, tintaOlho);
    canvas.drawCircle(const Offset(18.0, 20.0), 6.0, tintaFruta);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PintorMiniaturaCobrinha oldDelegate) {
    return oldDelegate.cores != cores;
  }
}
