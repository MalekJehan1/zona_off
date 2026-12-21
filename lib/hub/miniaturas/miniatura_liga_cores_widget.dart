import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaLigaCoresWidget extends StatelessWidget {
  const MiniaturaLigaCoresWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return SizedBox(
      width: 68.0,
      height: 68.0,
      child: CustomPaint(painter: _PintorMiniaturaLigaCores(cores: cores)),
    );
  }
}

class _PintorMiniaturaLigaCores extends CustomPainter {
  final CoresJogo cores;

  const _PintorMiniaturaLigaCores({required this.cores});

  void _desenharTrajeto(Canvas canvas, Path traco, Offset pontaInicio, Offset pontaFim, Color cor) {
    final Paint tintaLinha = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = cor;

    final Paint tintaBorda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = cores.usaNeon ? cores.corArteFundoEscuro : cores.corTextoSobreDestaque;

    final Paint tintaPonta = Paint()..color = cor;

    canvas.drawPath(traco, tintaLinha);
    canvas.drawCircle(pontaInicio, 8.0, tintaPonta);
    canvas.drawCircle(pontaInicio, 8.0, tintaBorda);
    canvas.drawCircle(pontaFim, 8.0, tintaPonta);
    canvas.drawCircle(pontaFim, 8.0, tintaBorda);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double vlEscala = size.width / 76.0;

    canvas.save();
    canvas.scale(vlEscala);

    final Path tracoCoral = Path()
      ..moveTo(14.0, 14.0)
      ..lineTo(62.0, 14.0);

    final Path tracoAmarelo = Path()
      ..moveTo(14.0, 38.0)
      ..lineTo(14.0, 62.0)
      ..lineTo(38.0, 62.0);

    final Path tracoCiano = Path()
      ..moveTo(38.0, 38.0)
      ..lineTo(62.0, 38.0)
      ..lineTo(62.0, 62.0);

    _desenharTrajeto(canvas, tracoCoral, const Offset(14.0, 14.0), const Offset(62.0, 14.0), cores.buscarCorLigaCores(0));
    _desenharTrajeto(canvas, tracoAmarelo, const Offset(14.0, 38.0), const Offset(38.0, 62.0), cores.buscarCorLigaCores(2));
    _desenharTrajeto(canvas, tracoCiano, const Offset(38.0, 38.0), const Offset(62.0, 62.0), cores.buscarCorLigaCores(1));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PintorMiniaturaLigaCores oldDelegate) {
    return oldDelegate.cores != cores;
  }
}
