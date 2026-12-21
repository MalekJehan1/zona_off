import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaLabirintoVelozWidget extends StatelessWidget {
  const MiniaturaLabirintoVelozWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return SizedBox(
      width: 68.0,
      height: 68.0,
      child: CustomPaint(
        painter: _PintorMiniaturaLabirintoVeloz(
          cores: cores,
        ),
      ),
    );
  }
}

class _PintorMiniaturaLabirintoVeloz extends CustomPainter {
  final CoresJogo cores;

  const _PintorMiniaturaLabirintoVeloz({
    required this.cores,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double vlMargem = 8.0;
    final double vlLado = size.width - (vlMargem * 2.0);
    final double vlCelula = vlLado / 3.0;
    final Offset origem = Offset(vlMargem, vlMargem);
    final Color corParede = cores.usaNeon ? cores.corCiano : cores.corTinta;

    final Paint tintaFundo = Paint()
      ..color = cores.usaNeon
          ? cores.corFundo.withValues(
              alpha: 0.72,
            )
          : cores.corSuperficie.withValues(
              alpha: 0.85,
            );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(origem.dx, origem.dy, vlLado, vlLado),
        const Radius.circular(8.0),
      ),
      tintaFundo,
    );

    final Paint tintaRastro = Paint()
      ..color = (cores.usaNeon ? cores.corCiano : cores.corVioleta).withValues(
        alpha: 0.2,
      )
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final Path caminhoRastro = Path()
      ..moveTo(origem.dx + (vlCelula * 0.5), origem.dy + (vlCelula * 0.5))
      ..lineTo(origem.dx + (vlCelula * 1.5), origem.dy + (vlCelula * 0.5))
      ..lineTo(origem.dx + (vlCelula * 1.5), origem.dy + (vlCelula * 1.5))
      ..lineTo(origem.dx + (vlCelula * 2.5), origem.dy + (vlCelula * 1.5));

    canvas.drawPath(caminhoRastro, tintaRastro);

    final Paint tintaParede = Paint()
      ..color = corParede
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(origem, Offset(origem.dx + vlLado, origem.dy), tintaParede);
    canvas.drawLine(origem, Offset(origem.dx, origem.dy + vlLado), tintaParede);
    canvas.drawLine(Offset(origem.dx, origem.dy + vlLado), Offset(origem.dx + vlLado, origem.dy + vlLado), tintaParede);
    canvas.drawLine(Offset(origem.dx + vlLado, origem.dy), Offset(origem.dx + vlLado, origem.dy + vlLado), tintaParede);
    canvas.drawLine(
      Offset(origem.dx + vlCelula, origem.dy + vlCelula),
      Offset(origem.dx + vlCelula, origem.dy + (vlCelula * 2.0)),
      tintaParede,
    );
    canvas.drawLine(
      Offset(origem.dx + (vlCelula * 2.0), origem.dy),
      Offset(origem.dx + (vlCelula * 2.0), origem.dy + vlCelula),
      tintaParede,
    );
    canvas.drawLine(
      Offset(origem.dx + vlCelula, origem.dy + (vlCelula * 2.0)),
      Offset(origem.dx + (vlCelula * 2.0), origem.dy + (vlCelula * 2.0)),
      tintaParede,
    );

    final Paint tintaJogador = Paint()..color = cores.usaNeon ? cores.corMagenta : cores.corCoral;
    final Paint tintaSaida = Paint()..color = cores.usaNeon ? cores.corLima : cores.corMenta;

    canvas.drawCircle(Offset(origem.dx + (vlCelula * 0.5), origem.dy + (vlCelula * 0.5)), 5.0, tintaJogador);
    canvas.drawCircle(Offset(origem.dx + (vlCelula * 2.5), origem.dy + (vlCelula * 2.5)), 5.0, tintaSaida);
  }

  @override
  bool shouldRepaint(covariant _PintorMiniaturaLabirintoVeloz oldDelegate) {
    return oldDelegate.cores != cores;
  }
}
