import 'dart:math';

import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaHexagonosWidget extends StatelessWidget {
  const MiniaturaHexagonosWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return SizedBox(
      width: 68.0,
      height: 68.0,
      child: CustomPaint(
        painter: _PintorMiniaturaHexagonos(
          cores: cores,
        ),
      ),
    );
  }
}

class _PintorMiniaturaHexagonos extends CustomPainter {
  static const double _vlRaizTres = 1.7320508075688772;
  static const int _qtCor = 6;

  final CoresJogo cores;

  const _PintorMiniaturaHexagonos({
    required this.cores,
  });

  Path _montarCaminhoHexagono(Offset centro, double vlRaio) {
    final Path caminho = Path();

    for (int nrVertice = 0; nrVertice < 6; nrVertice++) {
      final double vlAngulo = ((60.0 * nrVertice) - 30.0) * (pi / 180.0);
      final double vlX = centro.dx + (vlRaio * cos(vlAngulo));
      final double vlY = centro.dy + (vlRaio * sin(vlAngulo));

      if (nrVertice == 0) {
        caminho.moveTo(vlX, vlY);
      } else {
        caminho.lineTo(vlX, vlY);
      }
    }

    caminho.close();
    return caminho;
  }

  void _desenharCelula(Canvas canvas, Offset centro, double vlRaio, Color cor) {
    final Path caminho = _montarCaminhoHexagono(centro, vlRaio * 0.9);

    if (cores.usaNeon) {
      final Paint tintaBrilho = Paint()
        ..color = cor.withValues(
          alpha: 0.35,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

      final Paint tintaFundo = Paint()
        ..color = Color.alphaBlend(
          cor.withValues(
            alpha: 0.32,
          ),
          cores.corSuperficie,
        );

      final Paint tintaBorda = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = cor;

      canvas.drawPath(caminho, tintaBrilho);
      canvas.drawPath(caminho, tintaFundo);
      canvas.drawPath(caminho, tintaBorda);
      return;
    }

    final Paint tintaSombra = Paint()
      ..color = cores.corTinta.withValues(
        alpha: 0.16,
      );

    final Paint tintaCorpo = Paint()..color = cor;

    canvas.drawPath(_montarCaminhoHexagono(centro.translate(0.0, 2.0), vlRaio * 0.9), tintaSombra);
    canvas.drawPath(caminho, tintaCorpo);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset centroTabuleiro = Offset(size.width * 0.5, size.height * 0.5);
    const double vlRaio = 11.5;
    const List<(int, int)> listaAxial = <(int, int)>[
      (0, 0),
      (1, 0),
      (-1, 0),
      (0, -1),
      (1, -1),
      (0, 1),
      (-1, 1),
    ];

    for (int indice = 0; indice < listaAxial.length; indice++) {
      final (int nrQ, int nrR) = listaAxial[indice];
      final double vlX = vlRaio * _vlRaizTres * (nrQ + (nrR * 0.5));
      final double vlY = vlRaio * 1.5 * nrR;
      final Offset centro = Offset(centroTabuleiro.dx + vlX, centroTabuleiro.dy + vlY);
      final Color cor = cores.buscarCorPecaHexagonos(indice % _qtCor);

      _desenharCelula(canvas, centro, vlRaio, cor);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorMiniaturaHexagonos oldDelegate) {
    return oldDelegate.cores != cores;
  }
}
