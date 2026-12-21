import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/parafusos/parafusos_regras.dart';

class TabuleiroParafusosWidget extends StatelessWidget {
  static const double _vlRecuoPlaca = 6.0;
  static const double _vlEspacoCelula = 4.0;

  final void Function(int indiceFuro) onTocarFuro;
  final int qtLinha;
  final int qtColuna;
  final List<PlacaParafuso> listaPlaca;
  final Set<int> conjuntoPlacaAtiva;
  final Set<int> conjuntoPlacaCaindo;
  final Set<int> conjuntoParafuso;
  final int? indiceSelecionado;
  final bool resolvido;

  const TabuleiroParafusosWidget({
    super.key,
    required this.onTocarFuro,
    required this.qtLinha,
    required this.qtColuna,
    required this.listaPlaca,
    required this.conjuntoPlacaAtiva,
    required this.conjuntoPlacaCaindo,
    required this.conjuntoParafuso,
    required this.indiceSelecionado,
    required this.resolvido,
  });

  void _tratarToque(TapUpDetails detalhes, double vlTamanhoCelula) {
    final int nrColuna = (detalhes.localPosition.dx / vlTamanhoCelula).floor().clamp(0, qtColuna - 1);
    final int nrLinha = (detalhes.localPosition.dy / vlTamanhoCelula).floor().clamp(0, qtLinha - 1);
    final int indiceFuro = nrLinha * qtColuna + nrColuna;

    onTocarFuro(indiceFuro);
  }

  Rect _calcularRetanguloPlaca(PlacaParafuso placa, double vlTamanhoCelula) {
    int nrLinhaMin = qtLinha;
    int nrLinhaMax = 0;
    int nrColunaMin = qtColuna;
    int nrColunaMax = 0;

    final List<int> listaCelula = <int>[...placa.listaFuro, ...placa.listaFuroBloqueado];

    for (final int indiceFuro in listaCelula) {
      final int nrLinha = indiceFuro ~/ qtColuna;
      final int nrColuna = indiceFuro % qtColuna;

      if (nrLinha < nrLinhaMin) {
        nrLinhaMin = nrLinha;
      }

      if (nrLinha > nrLinhaMax) {
        nrLinhaMax = nrLinha;
      }

      if (nrColuna < nrColunaMin) {
        nrColunaMin = nrColuna;
      }

      if (nrColuna > nrColunaMax) {
        nrColunaMax = nrColuna;
      }
    }

    final double vlEsquerda = nrColunaMin * vlTamanhoCelula + _vlRecuoPlaca;
    final double vlTopo = nrLinhaMin * vlTamanhoCelula + _vlRecuoPlaca;
    final double vlLargura = (nrColunaMax - nrColunaMin + 1) * vlTamanhoCelula - (_vlRecuoPlaca * 2.0);
    final double vlAltura = (nrLinhaMax - nrLinhaMin + 1) * vlTamanhoCelula - (_vlRecuoPlaca * 2.0);

    return Rect.fromLTWH(vlEsquerda, vlTopo, vlLargura, vlAltura);
  }

  List<PlacaParafuso> _ordenarPlacasPorCamada() {
    final List<PlacaParafuso> listaVisivel = <PlacaParafuso>[];

    for (final PlacaParafuso placa in listaPlaca) {
      if (conjuntoPlacaAtiva.contains(placa.idPlaca) || conjuntoPlacaCaindo.contains(placa.idPlaca)) {
        listaVisivel.add(placa);
      }
    }

    listaVisivel.sort((PlacaParafuso a, PlacaParafuso b) {
      final int nrComparacaoCamada = a.nrCamada.compareTo(b.nrCamada);

      if (nrComparacaoCamada != 0) {
        return nrComparacaoCamada;
      }

      return a.idPlaca.compareTo(b.idPlaca);
    });

    return listaVisivel;
  }

  Widget _montarPlaca(
    CoresJogo cores,
    PlacaParafuso placa,
    double vlTamanhoCelula,
    double vlAlturaTabuleiro,
    Set<int> conjuntoParafusoBloqueado,
  ) {
    final Rect retangulo = _calcularRetanguloPlaca(placa, vlTamanhoCelula);
    final bool caindo = conjuntoPlacaCaindo.contains(placa.idPlaca);
    final Color corPlaca = cores.buscarCorPlacaParafuso(placa.cdCor);

    final List<Offset> listaCentroFuro = <Offset>[];
    final List<Offset> listaCentroParafusoOculto = <Offset>[];

    for (final int indiceFuro in placa.listaFuro) {
      final int nrLinha = indiceFuro ~/ qtColuna;
      final int nrColuna = indiceFuro % qtColuna;

      listaCentroFuro.add(
        Offset(
          (nrColuna + 0.5) * vlTamanhoCelula - retangulo.left,
          (nrLinha + 0.5) * vlTamanhoCelula - retangulo.top,
        ),
      );
    }

    for (final int indiceFuro in placa.listaFuroBloqueado) {
      if (conjuntoParafusoBloqueado.contains(indiceFuro)) {
        final int nrLinha = indiceFuro ~/ qtColuna;
        final int nrColuna = indiceFuro % qtColuna;

        listaCentroParafusoOculto.add(
          Offset(
            (nrColuna + 0.5) * vlTamanhoCelula - retangulo.left,
            (nrLinha + 0.5) * vlTamanhoCelula - retangulo.top,
          ),
        );
      }
    }

    return AnimatedPositioned(
      key: ValueKey<int>(placa.idPlaca),
      duration: const Duration(
        milliseconds: 340,
      ),
      curve: Curves.easeInCubic,
      left: retangulo.left,
      top: caindo ? retangulo.top + vlAlturaTabuleiro * 0.55 : retangulo.top,
      width: retangulo.width,
      height: retangulo.height,
      child: AnimatedOpacity(
        duration: const Duration(
          milliseconds: 300,
        ),
        opacity: caindo ? 0.0 : 1.0,
        child: AnimatedRotation(
          duration: const Duration(
            milliseconds: 340,
          ),
          curve: Curves.easeInCubic,
          turns: caindo ? 0.04 : 0.0,
          child: CustomPaint(
            painter: _PintorPlacaParafuso(
              cores: cores,
              corPlaca: corPlaca,
              nrCamada: placa.nrCamada,
              vlTamanhoCelula: vlTamanhoCelula,
              listaCentroFuro: listaCentroFuro,
              listaCentroParafusoOculto: listaCentroParafusoOculto,
            ),
          ),
        ),
      ),
    );
  }

  Widget _montarParafuso(
    CoresJogo cores,
    int indiceFuro,
    double vlTamanhoCelula,
    bool selecionado,
    bool bloqueado,
  ) {
    final int nrLinha = indiceFuro ~/ qtColuna;
    final int nrColuna = indiceFuro % qtColuna;
    final double vlDiametro = (vlTamanhoCelula * 0.44).clamp(24.0, 38.0);
    final double vlEsquerda = (nrColuna + 0.5) * vlTamanhoCelula - vlDiametro * 0.5;
    final double vlTopo = (nrLinha + 0.5) * vlTamanhoCelula - vlDiametro * 0.5;

    return Positioned(
      key: ValueKey<String>('parafuso_$indiceFuro'),
      left: vlEsquerda,
      top: vlTopo,
      width: vlDiametro,
      height: vlDiametro,
      child: AnimatedScale(
        duration: const Duration(
          milliseconds: 120,
        ),
        curve: Curves.easeOutCubic,
        scale: selecionado ? 1.16 : 1.0,
        child: CustomPaint(
          painter: _PintorParafuso(
            cores: cores,
            selecionado: selecionado,
            bloqueado: bloqueado,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Set<int> conjuntoBloqueado = ParafusosRegras.montarConjuntoFuroBloqueado(listaPlaca, conjuntoPlacaAtiva);
    final List<PlacaParafuso> listaPlacaOrdenada = _ordenarPlacasPorCamada();
    final List<int> listaParafusoLivre = <int>[];
    final List<int> listaParafusoBloqueado = <int>[];

    for (final int indiceFuro in conjuntoParafuso) {
      if (conjuntoBloqueado.contains(indiceFuro)) {
        listaParafusoBloqueado.add(indiceFuro);
      } else {
        listaParafusoLivre.add(indiceFuro);
      }
    }

    final Set<int> conjuntoParafusoBloqueado = Set<int>.from(listaParafusoBloqueado);

    return AspectRatio(
      aspectRatio: qtColuna / qtLinha,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double vlLarguraTotal = constraints.maxWidth;
          final double vlAlturaTotal = constraints.maxHeight;
          final double vlTamanhoCelula = vlLarguraTotal / qtColuna;

          return GestureDetector(
            onTapUp: (TapUpDetails detalhes) => _tratarToque(detalhes, vlTamanhoCelula),
            behavior: HitTestBehavior.opaque,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14.0),
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  CustomPaint(
                    size: Size(vlLarguraTotal, vlAlturaTotal),
                    painter: _PintorPainelParafusos(
                      cores: cores,
                      qtLinha: qtLinha,
                      qtColuna: qtColuna,
                      vlEspacoCelula: _vlEspacoCelula,
                      conjuntoParafuso: conjuntoParafuso,
                      conjuntoBloqueado: conjuntoBloqueado,
                      temSelecao: indiceSelecionado != null && !resolvido,
                    ),
                  ),
                  for (final int indiceFuro in listaParafusoBloqueado)
                    _montarParafuso(
                      cores,
                      indiceFuro,
                      vlTamanhoCelula,
                      false,
                      true,
                    ),
                  for (final PlacaParafuso placa in listaPlacaOrdenada)
                    _montarPlaca(
                      cores,
                      placa,
                      vlTamanhoCelula,
                      vlAlturaTotal,
                      conjuntoParafusoBloqueado,
                    ),
                  for (final int indiceFuro in listaParafusoLivre)
                    _montarParafuso(
                      cores,
                      indiceFuro,
                      vlTamanhoCelula,
                      indiceSelecionado == indiceFuro,
                      false,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PintorPainelParafusos extends CustomPainter {
  final CoresJogo cores;
  final int qtLinha;
  final int qtColuna;
  final double vlEspacoCelula;
  final Set<int> conjuntoParafuso;
  final Set<int> conjuntoBloqueado;
  final bool temSelecao;

  const _PintorPainelParafusos({
    required this.cores,
    required this.qtLinha,
    required this.qtColuna,
    required this.vlEspacoCelula,
    required this.conjuntoParafuso,
    required this.conjuntoBloqueado,
    required this.temSelecao,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double vlTamanhoCelula = size.width / qtColuna;
    final double vlRecuo = vlEspacoCelula * 0.5;
    final double vlRaioCelula = (vlTamanhoCelula * 0.16).clamp(6.0, 11.0);
    final double vlRaioFuro = (vlTamanhoCelula * 0.2).clamp(11.0, 17.0);

    final Paint tintaCelula = Paint()..color = cores.buscarCorCelulaVazia();
    final Paint tintaFuro = Paint()..color = cores.usaNeon ? cores.corSuperficieSecundaria : cores.corLinha;
    final Paint tintaBordaFuro = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = cores.corTintaSuave.withValues(
        alpha: cores.usaNeon ? 0.55 : 0.4,
      );

    final Paint tintaDestino = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = cores.usaNeon ? cores.corCiano : cores.corMentaEscuro;

    final Paint tintaDestinoFundo = Paint()
      ..color = (cores.usaNeon ? cores.corCiano : cores.corMenta).withValues(
        alpha: cores.usaNeon ? 0.18 : 0.22,
      );

    for (int nrLinha = 0; nrLinha < qtLinha; nrLinha++) {
      for (int nrColuna = 0; nrColuna < qtColuna; nrColuna++) {
        final int indiceFuro = nrLinha * qtColuna + nrColuna;
        final Rect retangulo = Rect.fromLTWH(
          nrColuna * vlTamanhoCelula + vlRecuo,
          nrLinha * vlTamanhoCelula + vlRecuo,
          vlTamanhoCelula - vlEspacoCelula,
          vlTamanhoCelula - vlEspacoCelula,
        );

        final RRect arredondado = RRect.fromRectAndRadius(retangulo, Radius.circular(vlRaioCelula));
        final Offset centro = retangulo.center;
        final bool destinoValido = temSelecao && !conjuntoParafuso.contains(indiceFuro) && !conjuntoBloqueado.contains(indiceFuro);

        canvas.drawRRect(arredondado, tintaCelula);
        canvas.drawCircle(centro, vlRaioFuro, destinoValido ? tintaDestinoFundo : tintaFuro);
        canvas.drawCircle(centro, vlRaioFuro, destinoValido ? tintaDestino : tintaBordaFuro);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PintorPainelParafusos oldDelegate) {
    return oldDelegate.cores != cores ||
        oldDelegate.qtLinha != qtLinha ||
        oldDelegate.qtColuna != qtColuna ||
        oldDelegate.conjuntoParafuso != conjuntoParafuso ||
        oldDelegate.conjuntoBloqueado != conjuntoBloqueado ||
        oldDelegate.temSelecao != temSelecao;
  }
}

class _PintorPlacaParafuso extends CustomPainter {
  final CoresJogo cores;
  final Color corPlaca;
  final int nrCamada;
  final double vlTamanhoCelula;
  final List<Offset> listaCentroFuro;
  final List<Offset> listaCentroParafusoOculto;

  const _PintorPlacaParafuso({
    required this.cores,
    required this.corPlaca,
    required this.nrCamada,
    required this.vlTamanhoCelula,
    required this.listaCentroFuro,
    required this.listaCentroParafusoOculto,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double vlDegrau = cores.usaNeon ? 0.0 : 4.0;
    final double vlRaioPlaca = (vlTamanhoCelula * 0.26).clamp(12.0, 20.0);
    final double vlRaioFuro = (vlTamanhoCelula * 0.21).clamp(11.0, 17.0);
    final Rect corpo = Rect.fromLTWH(0.0, 0.0, size.width, size.height - vlDegrau);
    final RRect arredondado = RRect.fromRectAndRadius(corpo, Radius.circular(vlRaioPlaca));

    if (cores.usaNeon) {
      final Paint tintaBrilho = Paint()
        ..color = corPlaca.withValues(
          alpha: 0.22 + (nrCamada * 0.06),
        )
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5.0 + nrCamada * 2.0);

      final Paint tintaCorpo = Paint()
        ..color = Color.alphaBlend(
          corPlaca.withValues(
            alpha: 0.34,
          ),
          cores.corSuperficie,
        );

      final Paint tintaBorda = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = corPlaca;

      canvas.drawRRect(arredondado, tintaBrilho);
      canvas.drawRRect(arredondado, tintaCorpo);
      canvas.drawRRect(arredondado, tintaBorda);
    } else {
      final double vlDeslocamentoSombra = 2.0 + nrCamada * 1.5;
      final RRect baseSombra = RRect.fromRectAndRadius(
        Rect.fromLTWH(0.0, vlDegrau, size.width, size.height - vlDegrau),
        Radius.circular(vlRaioPlaca),
      );

      final Paint tintaSombra = Paint()
        ..color = cores.corTinta.withValues(
          alpha: 0.16 + nrCamada * 0.05,
        );

      final Paint tintaCorpo = Paint()..color = corPlaca;
      final Paint tintaBorda = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = cores.corTextoSobreDestaque.withValues(
          alpha: 0.48,
        );

      canvas.drawRRect(baseSombra.shift(Offset(0.0, vlDeslocamentoSombra * 0.4)), tintaSombra);
      canvas.drawRRect(arredondado, tintaCorpo);
      canvas.drawRRect(arredondado, tintaBorda);
    }

    final Paint tintaFuro = Paint()..color = cores.usaNeon ? cores.corFundo : cores.corLinha;
    final Paint tintaAroFuro = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = cores.usaNeon
          ? corPlaca.withValues(
              alpha: 0.85,
            )
          : cores.corTinta.withValues(
              alpha: 0.25,
            );

    for (final Offset centro in listaCentroFuro) {
      final Offset centroAjustado = Offset(centro.dx, (centro.dy - vlDegrau * 0.5).clamp(vlRaioFuro, corpo.height - vlRaioFuro));

      canvas.drawCircle(centroAjustado, vlRaioFuro, tintaFuro);
      canvas.drawCircle(centroAjustado, vlRaioFuro, tintaAroFuro);
    }

    final Paint tintaOcultoFundo = Paint()
      ..color = cores.corTinta.withValues(
        alpha: cores.usaNeon ? 0.35 : 0.22,
      );

    final Paint tintaOcultoBorda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = cores.corTextoSobreDestaque.withValues(
        alpha: 0.65,
      );

    for (final Offset centro in listaCentroParafusoOculto) {
      final Offset centroAjustado = Offset(centro.dx, (centro.dy - vlDegrau * 0.5).clamp(10.0, corpo.height - 10.0));

      canvas.drawCircle(centroAjustado, vlRaioFuro * 0.58, tintaOcultoFundo);
      canvas.drawCircle(centroAjustado, vlRaioFuro * 0.58, tintaOcultoBorda);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorPlacaParafuso oldDelegate) {
    return oldDelegate.cores != cores ||
        oldDelegate.corPlaca != corPlaca ||
        oldDelegate.nrCamada != nrCamada ||
        oldDelegate.vlTamanhoCelula != vlTamanhoCelula ||
        oldDelegate.listaCentroFuro != listaCentroFuro ||
        oldDelegate.listaCentroParafusoOculto != listaCentroParafusoOculto;
  }
}

class _PintorParafuso extends CustomPainter {
  final CoresJogo cores;
  final bool selecionado;
  final bool bloqueado;

  const _PintorParafuso({
    required this.cores,
    required this.selecionado,
    required this.bloqueado,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset centro = Offset(size.width * 0.5, size.height * 0.5);
    final double vlRaio = size.width * 0.5;

    if (selecionado) {
      final Paint tintaDestaque = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..color = cores.usaNeon ? cores.corCiano : cores.corSol;

      canvas.drawCircle(centro, vlRaio + 2.0, tintaDestaque);
    }

    if (!cores.usaNeon && !bloqueado) {
      final Paint tintaSombra = Paint()
        ..color = cores.corTinta.withValues(
          alpha: 0.28,
        );

      canvas.drawCircle(centro.translate(0.0, 2.2), vlRaio, tintaSombra);
    }

    if (cores.usaNeon && selecionado) {
      final Paint tintaBrilho = Paint()
        ..color = cores.corCiano.withValues(
          alpha: 0.48,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);

      canvas.drawCircle(centro, vlRaio, tintaBrilho);
    }

    final Paint tintaCabeca = Paint()
      ..color = bloqueado
          ? cores.corTintaSuave.withValues(
              alpha: 0.55,
            )
          : (cores.usaNeon ? cores.corTextoSobreDestaque : cores.corSuperficie);

    final Paint tintaBorda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = selecionado ? 2.6 : 2.0
      ..color = selecionado ? (cores.usaNeon ? cores.corCiano : cores.corSolEscuro) : cores.corTintaSuave;

    final Paint tintaFenda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = cores.usaNeon ? cores.corFundo : cores.corTinta;

    canvas.drawCircle(centro, vlRaio - 1.0, tintaCabeca);
    canvas.drawCircle(centro, vlRaio - 1.0, tintaBorda);
    canvas.drawLine(
      Offset(centro.dx - vlRaio * 0.48, centro.dy + vlRaio * 0.3),
      Offset(centro.dx + vlRaio * 0.48, centro.dy - vlRaio * 0.3),
      tintaFenda,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorParafuso oldDelegate) {
    return oldDelegate.cores != cores || oldDelegate.selecionado != selecionado || oldDelegate.bloqueado != bloqueado;
  }
}
