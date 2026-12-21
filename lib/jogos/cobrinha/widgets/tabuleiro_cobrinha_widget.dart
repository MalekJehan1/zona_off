import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/cobrinha/cobrinha_regras.dart';

class TabuleiroCobrinhaWidget extends StatefulWidget {
  final ValueChanged<DirecaoCobrinha> onMudarDirecao;
  final List<PosicaoCobrinha> listaCorpo;
  final DirecaoCobrinha direcaoAtual;
  final PosicaoCobrinha? posicaoComida;

  const TabuleiroCobrinhaWidget({super.key, required this.onMudarDirecao, required this.listaCorpo, required this.direcaoAtual, required this.posicaoComida});

  @override
  State<TabuleiroCobrinhaWidget> createState() => _TabuleiroCobrinhaWidgetState();
}

class _TabuleiroCobrinhaWidgetState extends State<TabuleiroCobrinhaWidget> {
  static const double _vlDistanciaMinima = 18.0;

  Offset? _origemArraste;

  void _tratarInicioArraste(DragStartDetails detalhes) {
    _origemArraste = detalhes.localPosition;
  }

  void _tratarArraste(DragUpdateDetails detalhes) {
    final Offset? origem = _origemArraste;

    if (origem == null) {
      return;
    }

    final Offset deslocamento = detalhes.localPosition - origem;

    if (deslocamento.distance < _vlDistanciaMinima) {
      return;
    }

    if (deslocamento.dx.abs() >= deslocamento.dy.abs()) {
      widget.onMudarDirecao(deslocamento.dx > 0.0 ? DirecaoCobrinha.direita : DirecaoCobrinha.esquerda);
    } else {
      widget.onMudarDirecao(deslocamento.dy > 0.0 ? DirecaoCobrinha.baixo : DirecaoCobrinha.cima);
    }

    _origemArraste = detalhes.localPosition;
  }

  void _tratarFimArraste() {
    _origemArraste = null;
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return AspectRatio(
      aspectRatio: 1.0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.0),
        child: GestureDetector(
          onPanStart: (DragStartDetails detalhes) => _tratarInicioArraste(detalhes),
          onPanUpdate: (DragUpdateDetails detalhes) => _tratarArraste(detalhes),
          onPanEnd: (DragEndDetails detalhes) => _tratarFimArraste(),
          onPanCancel: () => _tratarFimArraste(),
          behavior: HitTestBehavior.opaque,
          child: CustomPaint(
            painter: _PintorTabuleiroCobrinha(
              cores: cores,
              listaCorpo: widget.listaCorpo,
              direcaoAtual: widget.direcaoAtual,
              posicaoComida: widget.posicaoComida,
            ),
          ),
        ),
      ),
    );
  }
}

class _PintorTabuleiroCobrinha extends CustomPainter {
  final CoresJogo cores;
  final List<PosicaoCobrinha> listaCorpo;
  final DirecaoCobrinha direcaoAtual;
  final PosicaoCobrinha? posicaoComida;

  const _PintorTabuleiroCobrinha({required this.cores, required this.listaCorpo, required this.direcaoAtual, required this.posicaoComida});

  void _desenharGrade(Canvas canvas, Size size, double vlTamanhoCelula) {
    final Paint tintaFundo = Paint()..color = cores.corFundoCobrinha;
    final Paint tintaXadrez = Paint()..color = cores.corGradeCobrinha;

    canvas.drawRect(Offset.zero & size, tintaFundo);

    for (int nrLinha = 0; nrLinha < CobrinhaRegras.qtLado; nrLinha++) {
      for (int nrColuna = 0; nrColuna < CobrinhaRegras.qtLado; nrColuna++) {
        if ((nrLinha + nrColuna).isOdd) {
          final Rect retangulo = Rect.fromLTWH(nrColuna * vlTamanhoCelula, nrLinha * vlTamanhoCelula, vlTamanhoCelula, vlTamanhoCelula);

          canvas.drawRect(retangulo, tintaXadrez);
        }
      }
    }
  }

  void _desenharComida(Canvas canvas, double vlTamanhoCelula) {
    final PosicaoCobrinha? comida = posicaoComida;

    if (comida == null) {
      return;
    }

    final Offset centro = Offset(comida.nrColuna * vlTamanhoCelula + vlTamanhoCelula * 0.5, comida.nrLinha * vlTamanhoCelula + vlTamanhoCelula * 0.54);
    final double vlRaio = vlTamanhoCelula * 0.34;
    final Paint tintaComida = Paint()..color = cores.corCoral;
    final Paint tintaBrilho = Paint()..color = cores.corTextoSobreDestaque.withValues(alpha: 0.42);
    final Paint tintaFolha = Paint()..color = cores.corMenta;

    if (cores.usaNeon) {
      final Paint tintaHalo = Paint()..color = cores.corCoral.withValues(alpha: 0.32);

      canvas.drawCircle(centro, vlRaio * 1.45, tintaHalo);
    }

    canvas.drawCircle(centro, vlRaio, tintaComida);
    canvas.drawCircle(centro.translate(-vlRaio * 0.3, -vlRaio * 0.25), vlRaio * 0.25, tintaBrilho);
    canvas.drawOval(Rect.fromCenter(center: centro.translate(vlRaio * 0.2, -vlRaio * 1.05), width: vlRaio * 0.9, height: vlRaio * 0.48), tintaFolha);
  }

  Color _calcularCorSegmento(int indice) {
    if (indice == 0) {
      return cores.corCabecaCobrinha;
    }

    final HSLColor corBase = HSLColor.fromColor(cores.corCabecaCobrinha);
    final double vlDeslocamento = (indice * 1.5).clamp(0.0, 22.0);
    final double vlMatiz = (corBase.hue - vlDeslocamento) % 360.0;
    final double vlLuminosidade = (corBase.lightness + (indice * 0.008)).clamp(0.0, 0.72);

    return corBase.withHue(vlMatiz < 0.0 ? vlMatiz + 360.0 : vlMatiz).withLightness(vlLuminosidade).toColor();
  }

  void _desenharOlhos(Canvas canvas, Rect retanguloCabeca, double vlTamanhoCelula) {
    final Offset deslocamentoDirecao;

    switch (direcaoAtual) {
      case DirecaoCobrinha.cima:
        deslocamentoDirecao = Offset(0.0, -vlTamanhoCelula * 0.14);
      case DirecaoCobrinha.baixo:
        deslocamentoDirecao = Offset(0.0, vlTamanhoCelula * 0.14);
      case DirecaoCobrinha.esquerda:
        deslocamentoDirecao = Offset(-vlTamanhoCelula * 0.14, 0.0);
      case DirecaoCobrinha.direita:
        deslocamentoDirecao = Offset(vlTamanhoCelula * 0.14, 0.0);
    }

    final bool horizontal = direcaoAtual == DirecaoCobrinha.esquerda || direcaoAtual == DirecaoCobrinha.direita;
    final double vlSeparacao = vlTamanhoCelula * 0.16;
    final Offset centroBase = retanguloCabeca.center + deslocamentoDirecao;
    final Offset olhoUm = horizontal ? centroBase.translate(0.0, -vlSeparacao) : centroBase.translate(-vlSeparacao, 0.0);
    final Offset olhoDois = horizontal ? centroBase.translate(0.0, vlSeparacao) : centroBase.translate(vlSeparacao, 0.0);
    final Offset ajustePupila = deslocamentoDirecao * 0.25;
    final Paint tintaBranco = Paint()..color = cores.corTextoSobreDestaque;
    final Paint tintaPupila = Paint()..color = cores.corOlhoCobrinha;
    final double vlRaioOlho = vlTamanhoCelula * 0.14;
    final double vlRaioPupila = vlTamanhoCelula * 0.07;

    canvas.drawCircle(olhoUm, vlRaioOlho, tintaBranco);
    canvas.drawCircle(olhoDois, vlRaioOlho, tintaBranco);
    canvas.drawCircle(olhoUm + ajustePupila, vlRaioPupila, tintaPupila);
    canvas.drawCircle(olhoDois + ajustePupila, vlRaioPupila, tintaPupila);
  }

  void _desenharCobra(Canvas canvas, double vlTamanhoCelula) {
    final double vlRaio = (vlTamanhoCelula * 0.34).clamp(4.0, 10.0);
    final Paint tintaSombra = Paint()..color = cores.corSombraCobrinha;
    final Paint tintaSegmento = Paint();

    for (int indice = listaCorpo.length - 1; indice >= 0; indice--) {
      final PosicaoCobrinha segmento = listaCorpo[indice];
      final Rect retangulo = Rect.fromLTWH(
        segmento.nrColuna * vlTamanhoCelula + 1.0,
        segmento.nrLinha * vlTamanhoCelula + 1.0,
        vlTamanhoCelula - 2.0,
        vlTamanhoCelula - 2.0,
      );

      if (!cores.usaNeon) {
        final RRect sombra = RRect.fromRectAndRadius(retangulo.translate(0.0, 2.0), Radius.circular(vlRaio));

        canvas.drawRRect(sombra, tintaSombra);
      }

      tintaSegmento.color = _calcularCorSegmento(indice);
      canvas.drawRRect(RRect.fromRectAndRadius(retangulo, Radius.circular(vlRaio)), tintaSegmento);

      if (indice == 0) {
        _desenharOlhos(canvas, retangulo, vlTamanhoCelula);
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double vlTamanhoCelula = size.width / CobrinhaRegras.qtLado;

    _desenharGrade(canvas, size, vlTamanhoCelula);
    _desenharComida(canvas, vlTamanhoCelula);
    _desenharCobra(canvas, vlTamanhoCelula);
  }

  @override
  bool shouldRepaint(covariant _PintorTabuleiroCobrinha oldDelegate) {
    return oldDelegate.listaCorpo != listaCorpo ||
        oldDelegate.direcaoAtual != direcaoAtual ||
        oldDelegate.posicaoComida != posicaoComida ||
        oldDelegate.cores != cores;
  }
}
