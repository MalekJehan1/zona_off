import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class TabuleiroLigaCoresWidget extends StatelessWidget {
  final ValueChanged<int> onIniciarDesenho;
  final ValueChanged<int> onMoverDesenho;
  final VoidCallback onFinalizarDesenho;
  final int qtLado;
  final Map<int, int> mapaPonta;
  final Map<int, List<int>> mapaCaminho;
  final int? cdCorDesenhando;

  const TabuleiroLigaCoresWidget({
    super.key,
    required this.onIniciarDesenho,
    required this.onMoverDesenho,
    required this.onFinalizarDesenho,
    required this.qtLado,
    required this.mapaPonta,
    required this.mapaCaminho,
    required this.cdCorDesenhando,
  });

  int _calcularIndice(Offset posicaoLocal, double vlTamanhoTotal) {
    final double vlTamanhoCelula = vlTamanhoTotal / qtLado;
    final int nrColuna = (posicaoLocal.dx / vlTamanhoCelula).floor().clamp(0, qtLado - 1);
    final int nrLinha = (posicaoLocal.dy / vlTamanhoCelula).floor().clamp(0, qtLado - 1);

    return nrLinha * qtLado + nrColuna;
  }

  void _tratarInicio(DragDownDetails detalhes, double vlTamanhoTotal) {
    onIniciarDesenho(_calcularIndice(detalhes.localPosition, vlTamanhoTotal));
  }

  void _tratarMovimento(DragUpdateDetails detalhes, double vlTamanhoTotal) {
    onMoverDesenho(_calcularIndice(detalhes.localPosition, vlTamanhoTotal));
  }

  void _tratarFim() {
    onFinalizarDesenho();
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return AspectRatio(
      aspectRatio: 1.0,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double vlTamanhoTotal = constraints.maxWidth;

          return GestureDetector(
            onPanDown: (DragDownDetails detalhes) => _tratarInicio(detalhes, vlTamanhoTotal),
            onPanUpdate: (DragUpdateDetails detalhes) => _tratarMovimento(detalhes, vlTamanhoTotal),
            onPanEnd: (DragEndDetails detalhes) => _tratarFim(),
            onPanCancel: () => _tratarFim(),
            behavior: HitTestBehavior.opaque,
            child: CustomPaint(
              size: Size.square(vlTamanhoTotal),
              painter: _PintorTabuleiroLigaCores(
                cores: cores,
                qtLado: qtLado,
                mapaPonta: mapaPonta,
                mapaCaminho: mapaCaminho,
                cdCorDesenhando: cdCorDesenhando,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PintorTabuleiroLigaCores extends CustomPainter {
  static const double _vlEspaco = 4.0;

  final CoresJogo cores;
  final int qtLado;
  final Map<int, int> mapaPonta;
  final Map<int, List<int>> mapaCaminho;
  final int? cdCorDesenhando;

  const _PintorTabuleiroLigaCores({
    required this.cores,
    required this.qtLado,
    required this.mapaPonta,
    required this.mapaCaminho,
    required this.cdCorDesenhando,
  });

  Offset _calcularCentro(int indiceCelula, double vlTamanhoCelula) {
    final int nrLinha = indiceCelula ~/ qtLado;
    final int nrColuna = indiceCelula % qtLado;

    return Offset(nrColuna * vlTamanhoCelula + vlTamanhoCelula * 0.5, nrLinha * vlTamanhoCelula + vlTamanhoCelula * 0.5);
  }

  Map<int, int> _mapearDonos() {
    final Map<int, int> mapaDono = <int, int>{};

    for (final MapEntry<int, List<int>> entrada in mapaCaminho.entries) {
      for (final int indiceCelula in entrada.value) {
        mapaDono[indiceCelula] = entrada.key;
      }
    }

    return mapaDono;
  }

  void _desenharCelulas(Canvas canvas, double vlTamanhoCelula, Map<int, int> mapaDono) {
    final double vlRecuo = _vlEspaco * 0.5;
    final double vlRaio = (vlTamanhoCelula * 0.2).clamp(6.0, 12.0);
    final Paint tintaFundo = Paint();
    final Paint tintaBorda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = cores.corLinha.withValues(alpha: 0.55);

    for (int nrLinha = 0; nrLinha < qtLado; nrLinha++) {
      for (int nrColuna = 0; nrColuna < qtLado; nrColuna++) {
        final int indiceCelula = nrLinha * qtLado + nrColuna;
        final int? cdCor = mapaDono[indiceCelula];
        final Rect retangulo = Rect.fromLTWH(
          nrColuna * vlTamanhoCelula + vlRecuo,
          nrLinha * vlTamanhoCelula + vlRecuo,
          vlTamanhoCelula - _vlEspaco,
          vlTamanhoCelula - _vlEspaco,
        );

        final RRect retanguloArredondado = RRect.fromRectAndRadius(retangulo, Radius.circular(vlRaio));

        if (cdCor != null) {
          final Color cor = cores.buscarCorLigaCores(cdCor);

          tintaFundo.color = cor.withValues(alpha: cores.usaNeon ? 0.16 : 0.22);
        } else {
          tintaFundo.color = cores.buscarCorCelulaVazia();
        }

        canvas.drawRRect(retanguloArredondado, tintaFundo);

        if (cores.usaNeon && cdCor == null) {
          canvas.drawRRect(retanguloArredondado, tintaBorda);
        }
      }
    }
  }

  void _desenharCaminhos(Canvas canvas, double vlTamanhoCelula) {
    final double vlEspessura = (vlTamanhoCelula * 0.34).clamp(10.0, 24.0);
    final Paint tintaBrilho = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = vlEspessura * 1.45;

    final Paint tintaLinha = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = vlEspessura;

    for (final MapEntry<int, List<int>> entrada in mapaCaminho.entries) {
      final List<int> listaCelula = entrada.value;

      if (listaCelula.length < 2) {
        continue;
      }

      final Color cor = cores.buscarCorLigaCores(entrada.key);
      final Path traco = Path();
      final Offset centroInicial = _calcularCentro(listaCelula.first, vlTamanhoCelula);

      traco.moveTo(centroInicial.dx, centroInicial.dy);

      for (int indice = 1; indice < listaCelula.length; indice++) {
        final Offset centro = _calcularCentro(listaCelula[indice], vlTamanhoCelula);

        traco.lineTo(centro.dx, centro.dy);
      }

      if (cores.usaNeon) {
        tintaBrilho.color = cor.withValues(alpha: 0.26);
        canvas.drawPath(traco, tintaBrilho);
      }

      tintaLinha.color = cor;
      canvas.drawPath(traco, tintaLinha);
    }
  }

  void _desenharPontas(Canvas canvas, double vlTamanhoCelula) {
    final double vlRaio = (vlTamanhoCelula * 0.3).clamp(10.0, 22.0);
    final Paint tintaHalo = Paint();
    final Paint tintaPonta = Paint();
    final Paint tintaBrilhoInterno = Paint()..color = cores.corTextoSobreDestaque.withValues(alpha: 0.36);

    for (final MapEntry<int, int> entrada in mapaPonta.entries) {
      final int cdCor = entrada.value;
      final Color cor = cores.buscarCorLigaCores(cdCor);
      final Offset centro = _calcularCentro(entrada.key, vlTamanhoCelula);
      final bool ativa = cdCorDesenhando == cdCor;

      if (cores.usaNeon || ativa) {
        tintaHalo.color = cor.withValues(alpha: ativa ? 0.36 : 0.24);
        canvas.drawCircle(centro, vlRaio * (ativa ? 1.38 : 1.24), tintaHalo);
      } else {
        tintaHalo.color = cores.corTinta.withValues(alpha: 0.16);
        canvas.drawCircle(centro.translate(0.0, 2.5), vlRaio, tintaHalo);
      }

      tintaPonta.color = cor;
      canvas.drawCircle(centro, vlRaio, tintaPonta);
      canvas.drawCircle(centro.translate(-vlRaio * 0.28, -vlRaio * 0.28), vlRaio * 0.24, tintaBrilhoInterno);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double vlTamanhoCelula = size.width / qtLado;
    final Map<int, int> mapaDono = _mapearDonos();

    _desenharCelulas(canvas, vlTamanhoCelula, mapaDono);
    _desenharCaminhos(canvas, vlTamanhoCelula);
    _desenharPontas(canvas, vlTamanhoCelula);
  }

  @override
  bool shouldRepaint(covariant _PintorTabuleiroLigaCores oldDelegate) {
    return oldDelegate.mapaCaminho != mapaCaminho ||
        oldDelegate.mapaPonta != mapaPonta ||
        oldDelegate.qtLado != qtLado ||
        oldDelegate.cdCorDesenhando != cdCorDesenhando ||
        oldDelegate.cores != cores;
  }
}
