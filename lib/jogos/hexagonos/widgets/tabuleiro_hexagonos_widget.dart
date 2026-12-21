import 'dart:math';

import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_regras.dart';

Path montarCaminhoHexagono(Offset centro, double vlRaio) {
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

class TabuleiroHexagonosWidget extends StatefulWidget {
  final ValueChanged<CoordenadaHexagono> onEncaixar;
  final List<int> listaCelula;
  final Set<int> listaIndiceLimpando;
  final bool animandoSaida;
  final PecaHexagono? pecaSelecionada;
  final PecaHexagono? pecaPreviaExterna;
  final CoordenadaHexagono? origemPreviaExterna;

  const TabuleiroHexagonosWidget({
    super.key,
    required this.onEncaixar,
    required this.listaCelula,
    required this.listaIndiceLimpando,
    required this.animandoSaida,
    required this.pecaSelecionada,
    this.pecaPreviaExterna,
    this.origemPreviaExterna,
  });

  @override
  State<TabuleiroHexagonosWidget> createState() {
    return _TabuleiroHexagonosWidgetState();
  }
}

class _TabuleiroHexagonosWidgetState extends State<TabuleiroHexagonosWidget> {
  CoordenadaHexagono? _origemPrevia;

  @override
  void didUpdateWidget(covariant TabuleiroHexagonosWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.pecaSelecionada != widget.pecaSelecionada) {
      _origemPrevia = null;
    }
  }

  CoordenadaHexagono _calcularCoordenada(Offset posicaoLocal, double vlLarguraTotal, double vlAlturaTotal) {
    final double vlRaioHexagono = HexagonosRegras.calcularRaioHexagonoParaLargura(vlLarguraTotal);
    final double vlRelativoX = posicaoLocal.dx - (vlLarguraTotal * 0.5);
    final double vlRelativoY = posicaoLocal.dy - (vlAlturaTotal * 0.5);

    return HexagonosRegras.calcularCoordenadaPorPixel(vlRelativoX, vlRelativoY, vlRaioHexagono);
  }

  void _atualizarPrevia(Offset posicaoLocal, double vlLarguraTotal, double vlAlturaTotal) {
    if (widget.pecaSelecionada == null) {
      return;
    }

    final CoordenadaHexagono coordenada = _calcularCoordenada(posicaoLocal, vlLarguraTotal, vlAlturaTotal);

    if (!HexagonosRegras.verificarDentroTabuleiro(coordenada.nrQ, coordenada.nrR)) {
      _limparPrevia();
      return;
    }

    if (_origemPrevia == coordenada) {
      return;
    }

    setState(() {
      _origemPrevia = coordenada;
    });
  }

  void _limparPrevia() {
    if (_origemPrevia == null) {
      return;
    }

    setState(() {
      _origemPrevia = null;
    });
  }

  void _tratarToque(TapUpDetails detalhes, double vlLarguraTotal, double vlAlturaTotal) {
    final CoordenadaHexagono coordenada = _calcularCoordenada(detalhes.localPosition, vlLarguraTotal, vlAlturaTotal);

    _limparPrevia();

    if (!HexagonosRegras.verificarDentroTabuleiro(coordenada.nrQ, coordenada.nrR)) {
      return;
    }

    widget.onEncaixar(coordenada);
  }

  void _tratarInicioArraste(DragStartDetails detalhes, double vlLarguraTotal, double vlAlturaTotal) {
    _atualizarPrevia(detalhes.localPosition, vlLarguraTotal, vlAlturaTotal);
  }

  void _tratarArraste(DragUpdateDetails detalhes, double vlLarguraTotal, double vlAlturaTotal) {
    _atualizarPrevia(detalhes.localPosition, vlLarguraTotal, vlAlturaTotal);
  }

  void _tratarFimArraste() {
    final CoordenadaHexagono? origem = _origemPrevia;

    _limparPrevia();

    if (origem != null) {
      widget.onEncaixar(origem);
    }
  }

  Widget _montarGrade(BuildContext context, double vlLarguraTotal) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final double vlRaioHexagono = HexagonosRegras.calcularRaioHexagonoParaLargura(vlLarguraTotal);
    final double vlAlturaTotal = HexagonosRegras.calcularAlturaTabuleiro(vlRaioHexagono);
    final bool usandoExterna = widget.pecaPreviaExterna != null;
    final PecaHexagono? peca = usandoExterna ? widget.pecaPreviaExterna : widget.pecaSelecionada;
    final CoordenadaHexagono? origemAjustada = usandoExterna
        ? widget.origemPreviaExterna
        : ((peca != null && _origemPrevia != null) ? HexagonosRegras.buscarMelhorOrigemEncaixe(widget.listaCelula, peca, _origemPrevia!) : null);

    final Set<int> listaIndicePrevia = (peca != null && origemAjustada != null)
        ? HexagonosRegras.calcularIndicesPrevia(widget.listaCelula, peca, origemAjustada)
        : const <int>{};

    final Set<int> listaIndicePreviaLimpeza = (peca != null && origemAjustada != null)
        ? HexagonosRegras.calcularIndicesLimpezaPrevia(widget.listaCelula, peca, origemAjustada)
        : const <int>{};

    return SizedBox(
      width: vlLarguraTotal,
      height: vlAlturaTotal,
      child: GestureDetector(
        onTapUp: (TapUpDetails detalhes) => _tratarToque(detalhes, vlLarguraTotal, vlAlturaTotal),
        onPanStart: (DragStartDetails detalhes) => _tratarInicioArraste(detalhes, vlLarguraTotal, vlAlturaTotal),
        onPanUpdate: (DragUpdateDetails detalhes) => _tratarArraste(detalhes, vlLarguraTotal, vlAlturaTotal),
        onPanEnd: (DragEndDetails detalhes) => _tratarFimArraste(),
        onPanCancel: () => _limparPrevia(),
        behavior: HitTestBehavior.opaque,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: 0.0,
            end: widget.animandoSaida ? 1.0 : 0.0,
          ),
          duration: const Duration(
            milliseconds: 220,
          ),
          curve: Curves.easeInCubic,
          builder: (BuildContext context, double vlProgressoSaida, Widget? child) {
            return CustomPaint(
              size: Size(vlLarguraTotal, vlAlturaTotal),
              painter: _PintorTabuleiroHexagonos(
                cores: cores,
                vlRaioHexagono: vlRaioHexagono,
                listaCelula: widget.listaCelula,
                listaIndiceLimpando: widget.listaIndiceLimpando,
                listaIndicePrevia: listaIndicePrevia,
                listaIndicePreviaLimpeza: listaIndicePreviaLimpeza,
                cdCorPrevia: peca?.cdCor,
                vlProgressoSaida: widget.listaIndiceLimpando.isEmpty ? 0.0 : vlProgressoSaida,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return _montarGrade(context, constraints.maxWidth);
      },
    );
  }
}

class _PintorTabuleiroHexagonos extends CustomPainter {
  final CoresJogo cores;
  final double vlRaioHexagono;
  final List<int> listaCelula;
  final Set<int> listaIndiceLimpando;
  final Set<int> listaIndicePrevia;
  final Set<int> listaIndicePreviaLimpeza;
  final int? cdCorPrevia;
  final double vlProgressoSaida;

  const _PintorTabuleiroHexagonos({
    required this.cores,
    required this.vlRaioHexagono,
    required this.listaCelula,
    required this.listaIndiceLimpando,
    required this.listaIndicePrevia,
    required this.listaIndicePreviaLimpeza,
    required this.cdCorPrevia,
    required this.vlProgressoSaida,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset centroTabuleiro = Offset(size.width * 0.5, size.height * 0.5);
    final double vlRaioDesenho = vlRaioHexagono * 0.92;
    final Color corVazia = cores.buscarCorCelulaVazia();
    final Color? corPecaPrevia = cdCorPrevia == null ? null : cores.buscarCorPecaHexagonos(cdCorPrevia!);

    for (int indice = 0; indice < HexagonosRegras.listaCoordenadaTabuleiro.length; indice++) {
      final CoordenadaHexagono coordenada = HexagonosRegras.listaCoordenadaTabuleiro[indice];
      final PontoHexagono ponto = HexagonosRegras.calcularPixelPorCoordenada(coordenada, vlRaioHexagono);
      final Offset centro = Offset(centroTabuleiro.dx + ponto.vlX, centroTabuleiro.dy + ponto.vlY);
      final Path caminhoBase = montarCaminhoHexagono(centro, vlRaioDesenho);
      final int cdCor = listaCelula[indice];
      final bool preenchida = cdCor >= 0;
      final bool emLimpeza = listaIndiceLimpando.contains(indice);
      final bool emPrevia = listaIndicePrevia.contains(indice);
      final bool emPreviaLimpeza = listaIndicePreviaLimpeza.contains(indice);

      if (emLimpeza && preenchida) {
        final Paint tintaBase = Paint()..color = corVazia;

        canvas.drawPath(caminhoBase, tintaBase);

        final Color corBase = cores.buscarCorPecaHexagonos(cdCor);
        final Color corLimpeza = Color.lerp(corBase, cores.corTextoSobreDestaque, 0.35) ?? corBase;
        final double vlEscala = 1.05 - (vlProgressoSaida * 0.78);
        final double vlOpacidade = (1.0 - vlProgressoSaida).clamp(0.0, 1.0);
        final Path caminhoAnimado = montarCaminhoHexagono(centro, vlRaioDesenho * vlEscala);

        final Paint tintaBrilho = Paint()
          ..color = corBase.withValues(
            alpha: 0.55 * vlOpacidade,
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);

        final Paint tintaLimpeza = Paint()
          ..color = corLimpeza.withValues(
            alpha: vlOpacidade,
          );

        final Paint tintaBorda = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = (cores.usaNeon ? cores.corLima : cores.corTextoSobreDestaque).withValues(
            alpha: vlOpacidade,
          );

        canvas.drawPath(caminhoAnimado, tintaBrilho);
        canvas.drawPath(caminhoAnimado, tintaLimpeza);
        canvas.drawPath(caminhoAnimado, tintaBorda);
        continue;
      }

      final Color corBase = preenchida ? cores.buscarCorPecaHexagonos(cdCor) : corVazia;
      Color corFundo = corBase;

      if (emPreviaLimpeza && preenchida) {
        corFundo = Color.lerp(corBase, cores.corTextoSobreDestaque, 0.32) ?? corBase;
      } else if (emPreviaLimpeza && emPrevia && corPecaPrevia != null) {
        corFundo = corPecaPrevia.withValues(
          alpha: 0.8,
        );
      } else if (emPrevia && corPecaPrevia != null) {
        corFundo = corPecaPrevia.withValues(
          alpha: 0.45,
        );
      }

      if (!cores.usaNeon && preenchida && !emPreviaLimpeza) {
        final Paint tintaSombra = Paint()
          ..color = cores.corTinta.withValues(
            alpha: 0.16,
          );

        canvas.drawPath(montarCaminhoHexagono(centro.translate(0.0, 2.0), vlRaioDesenho), tintaSombra);
      }

      if (emPreviaLimpeza || (cores.usaNeon && preenchida)) {
        final Color corBrilho = emPreviaLimpeza ? (preenchida ? corBase : (corPecaPrevia ?? corBase)) : corFundo;
        final Paint tintaBrilho = Paint()
          ..color = corBrilho.withValues(
            alpha: emPreviaLimpeza ? 0.5 : 0.3,
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

        canvas.drawPath(caminhoBase, tintaBrilho);
      }

      final Paint tintaPreenchimento = Paint()..color = corFundo;

      canvas.drawPath(caminhoBase, tintaPreenchimento);

      if (emPreviaLimpeza) {
        final Paint tintaBorda = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = cores.usaNeon ? cores.corLima : cores.corTextoSobreDestaque;

        canvas.drawPath(caminhoBase, tintaBorda);
      } else if (emPrevia && corPecaPrevia != null) {
        final Paint tintaBorda = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = corPecaPrevia;

        canvas.drawPath(caminhoBase, tintaBorda);
      } else if (cores.usaNeon && !preenchida) {
        final Paint tintaBorda = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = cores.corLinha.withValues(
            alpha: 0.55,
          );

        canvas.drawPath(caminhoBase, tintaBorda);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PintorTabuleiroHexagonos oldDelegate) {
    return oldDelegate.cores != cores ||
        oldDelegate.vlRaioHexagono != vlRaioHexagono ||
        oldDelegate.listaCelula != listaCelula ||
        oldDelegate.listaIndiceLimpando != listaIndiceLimpando ||
        oldDelegate.listaIndicePrevia != listaIndicePrevia ||
        oldDelegate.listaIndicePreviaLimpeza != listaIndicePreviaLimpeza ||
        oldDelegate.cdCorPrevia != cdCorPrevia ||
        oldDelegate.vlProgressoSaida != vlProgressoSaida;
  }
}
