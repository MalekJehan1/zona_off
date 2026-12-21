import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaPulaDegrausWidget extends StatelessWidget {
  const MiniaturaPulaDegrausWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return SizedBox(
      width: 68.0,
      height: 68.0,
      child: CustomPaint(
        painter: _PintorMiniaturaPulaDegraus(
          cores: cores,
        ),
      ),
    );
  }
}

class _PintorMiniaturaPulaDegraus extends CustomPainter {
  final CoresJogo cores;

  const _PintorMiniaturaPulaDegraus({
    required this.cores,
  });

  void _desenharDegrau(Canvas canvas, Rect retangulo, Color cor) {
    final Paint tinta = Paint()..color = cor;

    canvas.drawRRect(
      RRect.fromRectAndRadius(retangulo, const Radius.circular(4.0)),
      tinta,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Color corDegrauFixo = cores.usaNeon ? cores.corLima : cores.corMenta;
    final Color corMovel = cores.usaNeon ? cores.corCiano : cores.corCeu;
    final Color corRaposa = cores.usaNeon ? cores.corMagenta : cores.corCoral;

    _desenharDegrau(canvas, const Rect.fromLTWH(8.0, 52.0, 26.0, 7.0), corDegrauFixo);
    _desenharDegrau(canvas, const Rect.fromLTWH(34.0, 36.0, 26.0, 7.0), corMovel);
    _desenharDegrau(canvas, const Rect.fromLTWH(10.0, 18.0, 24.0, 7.0), corDegrauFixo);

    final Paint tintaMola = Paint()..color = corRaposa;

    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(17.0, 13.0, 10.0, 5.0), const Radius.circular(2.5)),
      tintaMola,
    );

    const Offset centro = Offset(46.0, 25.0);
    const double vlRaio = 9.0;
    final Paint tintaRaposa = Paint()..color = corRaposa;

    final Path orelhaEsquerda = Path()
      ..moveTo(centro.dx - 6.0, centro.dy - 2.0)
      ..lineTo(centro.dx - 4.0, centro.dy - 11.0)
      ..lineTo(centro.dx - 1.0, centro.dy - 5.0)
      ..close();

    final Path orelhaDireita = Path()
      ..moveTo(centro.dx + 6.0, centro.dy - 2.0)
      ..lineTo(centro.dx + 4.0, centro.dy - 11.0)
      ..lineTo(centro.dx + 1.0, centro.dy - 5.0)
      ..close();

    canvas.drawPath(orelhaEsquerda, tintaRaposa);
    canvas.drawPath(orelhaDireita, tintaRaposa);
    canvas.drawCircle(centro, vlRaio, tintaRaposa);

    final Paint tintaOlho = Paint()..color = cores.usaNeon ? cores.corFundo : cores.corTinta;

    canvas.drawCircle(const Offset(43.0, 24.0), 1.6, tintaOlho);
    canvas.drawCircle(const Offset(49.0, 24.0), 1.6, tintaOlho);
  }

  @override
  bool shouldRepaint(covariant _PintorMiniaturaPulaDegraus oldDelegate) {
    return oldDelegate.cores != cores;
  }
}
