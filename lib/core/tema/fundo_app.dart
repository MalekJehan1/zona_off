import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class FundoApp extends StatelessWidget {
  final Widget child;

  const FundoApp({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cores.corFundo,
      ),
      child: CustomPaint(
        painter: _FundoPainter(cores: cores),
        child: child,
      ),
    );
  }
}

class _FundoPainter extends CustomPainter {
  final CoresJogo cores;

  const _FundoPainter({required this.cores});

  void _desenharMancha(Canvas canvas, Offset centro, double raio, Color cor) {
    final Paint pincel = Paint()
      ..shader = RadialGradient(colors: <Color>[cor, cor.withValues(alpha: 0.0)]).createShader(
        Rect.fromCircle(
          center: centro,
          radius: raio,
        ),
      );

    canvas.drawCircle(centro, raio, pincel);
  }

  void _desenharGrade(Canvas canvas, Size tamanho) {
    const double passo = 22.0;
    final Paint pincel = Paint()
      ..color = cores.corGrade
      ..strokeWidth = 1.0;

    for (double x = 0.0; x <= tamanho.width; x += passo) {
      canvas.drawLine(Offset(x, 0.0), Offset(x, tamanho.height), pincel);
    }

    for (double y = 0.0; y <= tamanho.height; y += passo) {
      canvas.drawLine(Offset(0.0, y), Offset(tamanho.width, y), pincel);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (cores.usaNeon) {
      _desenharGrade(canvas, size);
      _desenharMancha(canvas, Offset(size.width * 0.82, size.height * 0.02), size.width * 0.65, cores.corManchaUm);
      _desenharMancha(canvas, Offset(size.width * 0.02, size.height * 0.98), size.width * 0.65, cores.corManchaDois);
      return;
    }

    _desenharMancha(canvas, Offset(size.width * 0.15, size.height * 0.08), size.width * 0.55, cores.corManchaUm);
    _desenharMancha(canvas, Offset(size.width * 0.95, size.height * 0.30), size.width * 0.58, cores.corManchaDois);
    _desenharMancha(canvas, Offset(size.width * 0.10, size.height * 0.90), size.width * 0.58, cores.corManchaTres);
  }

  @override
  bool shouldRepaint(covariant _FundoPainter oldDelegate) {
    return oldDelegate.cores != cores;
  }
}
