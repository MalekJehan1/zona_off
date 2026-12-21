import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaEstacionamentoWidget extends StatelessWidget {
  const MiniaturaEstacionamentoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return SizedBox(
      width: 68.0,
      height: 68.0,
      child: CustomPaint(
        painter: _PintorMiniaturaEstacionamento(
          cores: cores,
        ),
      ),
    );
  }
}

class _PintorMiniaturaEstacionamento extends CustomPainter {
  final CoresJogo cores;

  const _PintorMiniaturaEstacionamento({
    required this.cores,
  });

  void _desenharCarro(Canvas canvas, Rect retangulo, Color cor) {
    final RRect arredondado = RRect.fromRectAndRadius(retangulo, const Radius.circular(6.0));
    final Paint tinta = Paint()..color = cor;
    final Paint tintaVidro = Paint()..color = cores.corTextoSobreDestaque.withValues(alpha: cores.usaNeon ? 0.28 : 0.42);

    canvas.drawRRect(arredondado, tinta);

    if (retangulo.width > retangulo.height) {
      final Rect vidro = Rect.fromLTWH(retangulo.left + retangulo.width * 0.62, retangulo.top + 4.0, retangulo.width * 0.18, retangulo.height - 8.0);

      canvas.drawRRect(RRect.fromRectAndRadius(vidro, const Radius.circular(2.0)), tintaVidro);
    } else {
      final Rect vidro = Rect.fromLTWH(retangulo.left + 4.0, retangulo.top + retangulo.height * 0.18, retangulo.width - 8.0, retangulo.height * 0.16);

      canvas.drawRRect(RRect.fromRectAndRadius(vidro, const Radius.circular(2.0)), tintaVidro);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double vlEscala = size.width / 76.0;

    canvas.save();
    canvas.scale(vlEscala);

    _desenharCarro(canvas, const Rect.fromLTWH(8.0, 29.0, 34.0, 17.0), cores.buscarCorCarroEstacionamento(0));
    _desenharCarro(canvas, const Rect.fromLTWH(46.0, 10.0, 17.0, 44.0), cores.buscarCorCarroEstacionamento(1));
    _desenharCarro(canvas, const Rect.fromLTWH(10.0, 10.0, 30.0, 15.0), cores.buscarCorCarroEstacionamento(2));
    _desenharCarro(canvas, const Rect.fromLTWH(14.0, 51.0, 30.0, 15.0), cores.buscarCorCarroEstacionamento(3));

    final Path setaSaida = Path()
      ..moveTo(66.0, 32.0)
      ..lineTo(72.0, 37.5)
      ..lineTo(66.0, 43.0);

    final Paint tintaSeta = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = cores.corCoral;

    canvas.drawPath(setaSaida, tintaSeta);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PintorMiniaturaEstacionamento oldDelegate) {
    return oldDelegate.cores != cores;
  }
}
