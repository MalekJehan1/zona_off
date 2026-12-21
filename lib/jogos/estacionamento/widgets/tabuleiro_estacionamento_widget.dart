import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/estacionamento/estacionamento_regras.dart';

class TabuleiroEstacionamentoWidget extends StatefulWidget {
  final void Function(int idVeiculo, int nrNovaPosicao) onMoverVeiculo;
  final List<VeiculoEstacionamento> listaVeiculo;
  final bool saindo;
  final bool resolvido;

  const TabuleiroEstacionamentoWidget({
    super.key,
    required this.onMoverVeiculo,
    required this.listaVeiculo,
    required this.saindo,
    required this.resolvido,
  });

  @override
  State<TabuleiroEstacionamentoWidget> createState() {
    return _TabuleiroEstacionamentoWidgetState();
  }
}

class _TabuleiroEstacionamentoWidgetState extends State<TabuleiroEstacionamentoWidget> {
  static const double _vlRecuoVeiculo = 3.0;
  static const double _vlEspacoCelula = 3.0;
  static const double _vlLarguraSaida = 14.0;

  int? _idArrastando;
  bool _arrasteHorizontal = true;
  int _nrPosicaoBase = 0;
  double _vlDeslocamentoPx = 0.0;
  double _vlDeslocamentoMinimoPx = 0.0;
  double _vlDeslocamentoMaximoPx = 0.0;

  int _buscarIdPorPosicao(Offset posicaoLocal, double vlTamanhoCelula) {
    final int nrColuna = (posicaoLocal.dx / vlTamanhoCelula).floor().clamp(0, EstacionamentoRegras.qtLado - 1);
    final int nrLinha = (posicaoLocal.dy / vlTamanhoCelula).floor().clamp(0, EstacionamentoRegras.qtLado - 1);
    final List<int> listaGrade = EstacionamentoRegras.montarGradeOcupacao(widget.listaVeiculo);

    return listaGrade[nrLinha * EstacionamentoRegras.qtLado + nrColuna];
  }

  void _tratarInicioArraste(DragStartDetails detalhes, double vlTamanhoCelula) {
    if (widget.saindo || widget.resolvido) {
      return;
    }

    final int idVeiculo = _buscarIdPorPosicao(detalhes.localPosition, vlTamanhoCelula);

    if (idVeiculo < 0) {
      return;
    }

    final VeiculoEstacionamento? veiculo = EstacionamentoRegras.buscarVeiculoPorId(widget.listaVeiculo, idVeiculo);

    if (veiculo == null) {
      return;
    }

    final IntervaloMovimentoEstacionamento intervalo = EstacionamentoRegras.calcularIntervaloMovimento(widget.listaVeiculo, idVeiculo);
    final int nrPosicaoBase = veiculo.horizontal ? veiculo.nrColuna : veiculo.nrLinha;

    setState(() {
      _idArrastando = idVeiculo;
      _arrasteHorizontal = veiculo.horizontal;
      _nrPosicaoBase = nrPosicaoBase;
      _vlDeslocamentoPx = 0.0;
      _vlDeslocamentoMinimoPx = (intervalo.nrInicioMinimo - nrPosicaoBase) * vlTamanhoCelula;
      _vlDeslocamentoMaximoPx = (intervalo.nrInicioMaximo - nrPosicaoBase) * vlTamanhoCelula;
    });
  }

  void _tratarAtualizacaoArraste(DragUpdateDetails detalhes) {
    if (_idArrastando == null) {
      return;
    }

    final double vlDelta = _arrasteHorizontal ? detalhes.delta.dx : detalhes.delta.dy;
    final double vlNovoDeslocamento = (_vlDeslocamentoPx + vlDelta).clamp(_vlDeslocamentoMinimoPx, _vlDeslocamentoMaximoPx);

    setState(() {
      _vlDeslocamentoPx = vlNovoDeslocamento;
    });
  }

  void _tratarFimArraste(double vlTamanhoCelula) {
    final int? idVeiculo = _idArrastando;

    if (idVeiculo == null) {
      return;
    }

    final int nrDeltaCelula = (_vlDeslocamentoPx / vlTamanhoCelula).round();
    final int nrNovaPosicao = _nrPosicaoBase + nrDeltaCelula;

    setState(() {
      _idArrastando = null;
      _vlDeslocamentoPx = 0.0;
      _vlDeslocamentoMinimoPx = 0.0;
      _vlDeslocamentoMaximoPx = 0.0;
    });

    if (nrDeltaCelula != 0) {
      widget.onMoverVeiculo(idVeiculo, nrNovaPosicao);
    }
  }

  Widget _montarCarro(BuildContext context, VeiculoEstacionamento veiculo, double vlTamanhoCelula) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Color corBase = cores.buscarCorCarroEstacionamento(veiculo.cdCor);
    final bool principal = veiculo.idVeiculo == EstacionamentoRegras.idVeiculoPrincipal;
    final bool arrastando = _idArrastando == veiculo.idVeiculo;

    final double vlLargura = (veiculo.horizontal ? veiculo.qtTamanho : 1) * vlTamanhoCelula - (_vlRecuoVeiculo * 2.0);
    final double vlAltura = (veiculo.horizontal ? 1 : veiculo.qtTamanho) * vlTamanhoCelula - (_vlRecuoVeiculo * 2.0);

    double vlEsquerda = veiculo.nrColuna * vlTamanhoCelula + _vlRecuoVeiculo;
    double vlTopo = veiculo.nrLinha * vlTamanhoCelula + _vlRecuoVeiculo;

    if (arrastando) {
      if (veiculo.horizontal) {
        vlEsquerda += _vlDeslocamentoPx;
      } else {
        vlTopo += _vlDeslocamentoPx;
      }
    }

    if (principal && (widget.saindo || widget.resolvido)) {
      vlEsquerda += vlTamanhoCelula * 2.4;
    }

    final Duration duracao = arrastando ? Duration.zero : (principal && widget.saindo ? const Duration(milliseconds: 380) : const Duration(milliseconds: 140));
    final Curve curva = principal && widget.saindo ? Curves.easeInCubic : Curves.easeOutCubic;

    return AnimatedPositioned(
      key: ValueKey<int>(veiculo.idVeiculo),
      duration: duracao,
      curve: curva,
      left: vlEsquerda,
      top: vlTopo,
      width: vlLargura,
      height: vlAltura,
      child: CustomPaint(
        painter: _PintorVeiculoEstacionamento(
          cores: cores,
          corBase: corBase,
          horizontal: veiculo.horizontal,
          principal: principal,
          destacado: arrastando,
        ),
      ),
    );
  }

  Widget _montarMarcadorSaida(BuildContext context, double vlTamanhoCelula) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final double vlTopo = EstacionamentoRegras.nrLinhaSaida * vlTamanhoCelula + 4.0;
    final double vlAltura = vlTamanhoCelula - 8.0;

    return Positioned(
      right: -(_vlLarguraSaida - 2.0),
      top: vlTopo,
      width: _vlLarguraSaida,
      height: vlAltura,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cores.corCoral,
          borderRadius: const BorderRadius.horizontal(
            right: Radius.circular(8.0),
          ),
        ),
        child: Icon(
          Icons.arrow_forward_rounded,
          size: 12.0,
          color: cores.corTextoSobreDestaque,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return Padding(
      padding: const EdgeInsets.only(
        right: _vlLarguraSaida,
      ),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double vlTamanhoTotal = constraints.maxWidth;
            final double vlTamanhoCelula = vlTamanhoTotal / EstacionamentoRegras.qtLado;

            return GestureDetector(
              onPanStart: (DragStartDetails detalhes) => _tratarInicioArraste(detalhes, vlTamanhoCelula),
              onPanUpdate: (DragUpdateDetails detalhes) => _tratarAtualizacaoArraste(detalhes),
              onPanEnd: (DragEndDetails detalhes) => _tratarFimArraste(vlTamanhoCelula),
              onPanCancel: () => _tratarFimArraste(vlTamanhoCelula),
              behavior: HitTestBehavior.opaque,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  CustomPaint(
                    size: Size.square(vlTamanhoTotal),
                    painter: _PintorGradeEstacionamento(
                      cores: cores,
                      vlEspacoCelula: _vlEspacoCelula,
                    ),
                  ),
                  _montarMarcadorSaida(context, vlTamanhoCelula),
                  ClipRect(
                    clipper: _RecorteTabuleiroSaida(
                      vlTamanhoTotal: vlTamanhoTotal,
                      vlMargemDireita: _vlLarguraSaida + 4.0,
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        for (final VeiculoEstacionamento veiculo in widget.listaVeiculo) _montarCarro(context, veiculo, vlTamanhoCelula),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RecorteTabuleiroSaida extends CustomClipper<Rect> {
  final double vlTamanhoTotal;
  final double vlMargemDireita;

  const _RecorteTabuleiroSaida({
    required this.vlTamanhoTotal,
    required this.vlMargemDireita,
  });

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0.0, 0.0, vlTamanhoTotal + vlMargemDireita, vlTamanhoTotal);
  }

  @override
  bool shouldReclip(covariant _RecorteTabuleiroSaida oldClipper) {
    return oldClipper.vlTamanhoTotal != vlTamanhoTotal || oldClipper.vlMargemDireita != vlMargemDireita;
  }
}

class _PintorGradeEstacionamento extends CustomPainter {
  final CoresJogo cores;
  final double vlEspacoCelula;

  const _PintorGradeEstacionamento({
    required this.cores,
    required this.vlEspacoCelula,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final int qtLado = EstacionamentoRegras.qtLado;
    final double vlTamanhoCelula = size.width / qtLado;
    final double vlRecuo = vlEspacoCelula * 0.5;
    final double vlRaio = (vlTamanhoCelula * 0.18).clamp(5.0, 10.0);

    final Paint tintaCelula = Paint()..color = cores.buscarCorCelulaVazia();
    final Paint tintaPistaSaida = Paint()..color = cores.corCoral.withValues(alpha: cores.usaNeon ? 0.14 : 0.1);
    final Paint tintaBorda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = cores.corLinha.withValues(alpha: 0.5);

    for (int nrLinha = 0; nrLinha < qtLado; nrLinha++) {
      for (int nrColuna = 0; nrColuna < qtLado; nrColuna++) {
        final Rect retangulo = Rect.fromLTWH(
          nrColuna * vlTamanhoCelula + vlRecuo,
          nrLinha * vlTamanhoCelula + vlRecuo,
          vlTamanhoCelula - vlEspacoCelula,
          vlTamanhoCelula - vlEspacoCelula,
        );

        final RRect arredondado = RRect.fromRectAndRadius(retangulo, Radius.circular(vlRaio));
        final bool pistaSaida = nrLinha == EstacionamentoRegras.nrLinhaSaida;

        canvas.drawRRect(arredondado, pistaSaida ? tintaPistaSaida : tintaCelula);

        if (cores.usaNeon) {
          canvas.drawRRect(arredondado, tintaBorda);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PintorGradeEstacionamento oldDelegate) {
    return oldDelegate.cores != cores || oldDelegate.vlEspacoCelula != vlEspacoCelula;
  }
}

class _PintorVeiculoEstacionamento extends CustomPainter {
  final CoresJogo cores;
  final Color corBase;
  final bool horizontal;
  final bool principal;
  final bool destacado;

  const _PintorVeiculoEstacionamento({
    required this.cores,
    required this.corBase,
    required this.horizontal,
    required this.principal,
    required this.destacado,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double vlRaio = 11.0;
    final double vlDegrau = cores.usaNeon ? 0.0 : 4.0;
    final Rect corpo = Rect.fromLTWH(0.0, 0.0, size.width, size.height - vlDegrau);
    final RRect corpoArredondado = RRect.fromRectAndRadius(corpo, Radius.circular(vlRaio));

    if (!cores.usaNeon) {
      final Rect baseSombra = Rect.fromLTWH(0.0, vlDegrau, size.width, size.height - vlDegrau);
      final RRect baseArredondada = RRect.fromRectAndRadius(baseSombra, Radius.circular(vlRaio));
      final Paint tintaBase = Paint()..color = cores.corTinta.withValues(alpha: destacado ? 0.28 : 0.2);

      canvas.drawRRect(baseArredondada, tintaBase);
    }

    if (cores.usaNeon && (destacado || principal)) {
      final Paint tintaBrilho = Paint()
        ..color = corBase.withValues(alpha: destacado ? 0.42 : 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

      canvas.drawRRect(corpoArredondado, tintaBrilho);
    }

    final Paint tintaCorpo = Paint()..color = corBase;

    canvas.drawRRect(corpoArredondado, tintaCorpo);

    if (cores.usaNeon || destacado) {
      final Paint tintaBorda = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = destacado ? 2.4 : 1.5
        ..color = destacado ? cores.corTextoSobreDestaque : cores.corTextoSobreDestaque.withValues(alpha: 0.45);

      canvas.drawRRect(corpoArredondado, tintaBorda);
    }

    final Paint tintaVidro = Paint()..color = cores.corTextoSobreDestaque.withValues(alpha: cores.usaNeon ? 0.26 : 0.34);

    if (horizontal) {
      final Rect vidroFrente = Rect.fromLTWH(corpo.width * 0.64, corpo.height * 0.16, corpo.width * 0.16, corpo.height * 0.68);
      final Rect vidroTras = Rect.fromLTWH(corpo.width * 0.18, corpo.height * 0.2, corpo.width * 0.12, corpo.height * 0.6);

      canvas.drawRRect(RRect.fromRectAndRadius(vidroFrente, const Radius.circular(4.0)), tintaVidro);
      canvas.drawRRect(RRect.fromRectAndRadius(vidroTras, const Radius.circular(3.0)), tintaVidro);
    } else {
      final Rect vidroFrente = Rect.fromLTWH(corpo.width * 0.16, corpo.height * 0.18, corpo.width * 0.68, corpo.height * 0.14);
      final Rect vidroTras = Rect.fromLTWH(corpo.width * 0.2, corpo.height * 0.72, corpo.width * 0.6, corpo.height * 0.1);

      canvas.drawRRect(RRect.fromRectAndRadius(vidroFrente, const Radius.circular(4.0)), tintaVidro);
      canvas.drawRRect(RRect.fromRectAndRadius(vidroTras, const Radius.circular(3.0)), tintaVidro);
    }

    if (principal) {
      final double vlCentroX = corpo.width * 0.48;
      final double vlCentroY = corpo.height * 0.5;
      final Path seta = Path()
        ..moveTo(vlCentroX - 6.0, vlCentroY - 6.0)
        ..lineTo(vlCentroX + 5.0, vlCentroY)
        ..lineTo(vlCentroX - 6.0, vlCentroY + 6.0);

      final Paint tintaSeta = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = cores.corTextoSobreDestaque;

      canvas.drawPath(seta, tintaSeta);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorVeiculoEstacionamento oldDelegate) {
    return oldDelegate.cores != cores ||
        oldDelegate.corBase != corBase ||
        oldDelegate.horizontal != horizontal ||
        oldDelegate.principal != principal ||
        oldDelegate.destacado != destacado;
  }
}
