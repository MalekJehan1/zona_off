import 'package:flutter/material.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_regras.dart';
import 'package:zona_off/jogos/hexagonos/widgets/bandeja_hexagonos_widget.dart';
import 'package:zona_off/jogos/hexagonos/widgets/tabuleiro_hexagonos_widget.dart';

class AreaJogoHexagonosWidget extends StatefulWidget {
  final ValueChanged<int> onSelecionarPeca;
  final ValueChanged<CoordenadaHexagono> onEncaixarPeca;
  final void Function(int indicePeca, CoordenadaHexagono origem) onEncaixarPecaPorIndice;
  final List<int> listaCelula;
  final List<PecaHexagono?> listaPeca;
  final Set<int> listaIndiceLimpando;
  final int? indiceSelecionado;
  final bool animandoSaida;
  final bool fimDeJogo;

  const AreaJogoHexagonosWidget({
    super.key,
    required this.onSelecionarPeca,
    required this.onEncaixarPeca,
    required this.onEncaixarPecaPorIndice,
    required this.listaCelula,
    required this.listaPeca,
    required this.listaIndiceLimpando,
    required this.indiceSelecionado,
    required this.animandoSaida,
    required this.fimDeJogo,
  });

  @override
  State<AreaJogoHexagonosWidget> createState() {
    return _AreaJogoHexagonosWidgetState();
  }
}

class _AreaJogoHexagonosWidgetState extends State<AreaJogoHexagonosWidget> {
  static const double _vlDeslocamentoVertical = 96.0;
  static const double _vlSensibilidadeX = 1.4;
  static const double _vlSensibilidadeY = 1.58;

  final GlobalKey _chaveArea = GlobalKey();
  final GlobalKey _chaveTabuleiro = GlobalKey();

  int? _indiceArrastando;
  Offset? _posicaoInicialPonteiro;
  Offset? _posicaoGlobalPonteiro;
  CoordenadaHexagono? _origemAlvo;
  double _vlRaioHexagonoTabuleiro = 20.0;

  Offset _calcularCentroGlobalPeca(Offset posicaoGlobal) {
    final Offset inicio = _posicaoInicialPonteiro ?? posicaoGlobal;
    final Offset deslocamento = posicaoGlobal - inicio;

    return Offset(
      inicio.dx + (deslocamento.dx * _vlSensibilidadeX),
      inicio.dy - _vlDeslocamentoVertical + (deslocamento.dy * _vlSensibilidadeY),
    );
  }

  PontoHexagono _calcularCentroRelativoPeca(PecaHexagono peca, double vlRaioHexagono) {
    double vlMinimoX = double.infinity;
    double vlMaximoX = -double.infinity;
    double vlMinimoY = double.infinity;
    double vlMaximoY = -double.infinity;

    for (final CoordenadaHexagono coordenada in peca.listaCoordenada) {
      final PontoHexagono ponto = HexagonosRegras.calcularPixelPorCoordenada(coordenada, vlRaioHexagono);

      if (ponto.vlX < vlMinimoX) {
        vlMinimoX = ponto.vlX;
      }

      if (ponto.vlX > vlMaximoX) {
        vlMaximoX = ponto.vlX;
      }

      if (ponto.vlY < vlMinimoY) {
        vlMinimoY = ponto.vlY;
      }

      if (ponto.vlY > vlMaximoY) {
        vlMaximoY = ponto.vlY;
      }
    }

    return PontoHexagono(
      vlX: (vlMinimoX + vlMaximoX) * 0.5,
      vlY: (vlMinimoY + vlMaximoY) * 0.5,
    );
  }

  void _atualizarAlvo(Offset posicaoGlobal, int indicePeca, {bool iniciando = false}) {
    final RenderBox? caixaTabuleiro = _chaveTabuleiro.currentContext?.findRenderObject() as RenderBox?;

    if (caixaTabuleiro == null || !caixaTabuleiro.hasSize) {
      return;
    }

    final PecaHexagono? peca = widget.listaPeca[indicePeca];

    if (peca == null) {
      return;
    }

    if (iniciando || _posicaoInicialPonteiro == null) {
      _posicaoInicialPonteiro = posicaoGlobal;
    }

    final double vlLarguraTotal = caixaTabuleiro.size.width;
    final double vlAlturaTotal = caixaTabuleiro.size.height;
    final double vlRaioHexagono = HexagonosRegras.calcularRaioHexagonoParaLargura(vlLarguraTotal);
    final Offset centroGlobal = _calcularCentroGlobalPeca(posicaoGlobal);
    final Offset posicaoLocal = caixaTabuleiro.globalToLocal(centroGlobal);
    final PontoHexagono centroRelativo = _calcularCentroRelativoPeca(peca, vlRaioHexagono);
    final double vlOrigemX = posicaoLocal.dx - (vlLarguraTotal * 0.5) - centroRelativo.vlX;
    final double vlOrigemY = posicaoLocal.dy - (vlAlturaTotal * 0.5) - centroRelativo.vlY;
    final CoordenadaHexagono origemCandidata = HexagonosRegras.calcularCoordenadaPorPixel(vlOrigemX, vlOrigemY, vlRaioHexagono);
    final CoordenadaHexagono? origemAlvo = HexagonosRegras.verificarPecaCabe(widget.listaCelula, peca, origemCandidata) ? origemCandidata : null;

    setState(() {
      _indiceArrastando = indicePeca;
      _posicaoGlobalPonteiro = posicaoGlobal;
      _origemAlvo = origemAlvo;
      _vlRaioHexagonoTabuleiro = vlRaioHexagono;
    });
  }

  void _limparArraste() {
    if (_indiceArrastando == null && _posicaoGlobalPonteiro == null && _origemAlvo == null) {
      return;
    }

    setState(() {
      _indiceArrastando = null;
      _posicaoInicialPonteiro = null;
      _posicaoGlobalPonteiro = null;
      _origemAlvo = null;
    });
  }

  void _tratarInicioArraste(int indice, Offset posicaoGlobal) {
    if (widget.fimDeJogo || widget.listaIndiceLimpando.isNotEmpty) {
      return;
    }

    _atualizarAlvo(
      posicaoGlobal,
      indice,
      iniciando: true,
    );
  }

  void _tratarAtualizarArraste(Offset posicaoGlobal) {
    final int? indice = _indiceArrastando;

    if (indice == null) {
      return;
    }

    _atualizarAlvo(posicaoGlobal, indice);
  }

  void _tratarFinalizarArraste() {
    final int? indice = _indiceArrastando;
    final CoordenadaHexagono? origem = _origemAlvo;

    _limparArraste();

    if (indice != null && origem != null) {
      widget.onEncaixarPecaPorIndice(indice, origem);
    }
  }

  void _tratarCancelarArraste() {
    _limparArraste();
  }

  void _selecionarPeca(int indice) {
    widget.onSelecionarPeca(indice);
  }

  void _encaixarPeca(CoordenadaHexagono origem) {
    widget.onEncaixarPeca(origem);
  }

  Widget _montarPecaFlutuante(BuildContext context, PecaHexagono peca, Offset posicaoGlobal) {
    final RenderBox? caixaArea = _chaveArea.currentContext?.findRenderObject() as RenderBox?;

    if (caixaArea == null || !caixaArea.hasSize) {
      return const SizedBox.shrink();
    }

    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Offset centroGlobal = _calcularCentroGlobalPeca(posicaoGlobal);
    final Offset centroLocal = caixaArea.globalToLocal(centroGlobal);
    final double vlTamanhoCaixa = _vlRaioHexagonoTabuleiro * 10.0;

    return Positioned(
      left: centroLocal.dx - (vlTamanhoCaixa * 0.5),
      top: centroLocal.dy - (vlTamanhoCaixa * 0.5),
      width: vlTamanhoCaixa,
      height: vlTamanhoCaixa,
      child: IgnorePointer(
        child: CustomPaint(
          painter: _PintorPecaFlutuanteHexagono(
            cores: cores,
            peca: peca,
            vlRaioHexagono: _vlRaioHexagonoTabuleiro,
            encaixeValido: _origemAlvo != null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int? indiceSelecionado = widget.indiceSelecionado;
    final PecaHexagono? pecaSelecionada = indiceSelecionado == null ? null : widget.listaPeca[indiceSelecionado];
    final int? indiceArrastando = _indiceArrastando;
    final PecaHexagono? pecaArrastando = indiceArrastando == null ? null : widget.listaPeca[indiceArrastando];
    final Offset? posicaoPonteiro = _posicaoGlobalPonteiro;

    return Stack(
      key: _chaveArea,
      clipBehavior: Clip.none,
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            CartaoTabuleiro(
              child: Container(
                key: _chaveTabuleiro,
                child: TabuleiroHexagonosWidget(
                  onEncaixar: (CoordenadaHexagono origem) => _encaixarPeca(origem),
                  listaCelula: widget.listaCelula,
                  listaIndiceLimpando: widget.listaIndiceLimpando,
                  animandoSaida: widget.animandoSaida,
                  pecaSelecionada: pecaSelecionada,
                  pecaPreviaExterna: pecaArrastando,
                  origemPreviaExterna: _origemAlvo,
                ),
              ),
            ),
            const SizedBox(
              height: 16.0,
            ),
            BandejaHexagonosWidget(
              onSelecionarPeca: (int indice) => _selecionarPeca(indice),
              onIniciarArraste: (int indice, Offset posicaoGlobal) => _tratarInicioArraste(indice, posicaoGlobal),
              onAtualizarArraste: (Offset posicaoGlobal) => _tratarAtualizarArraste(posicaoGlobal),
              onFinalizarArraste: () => _tratarFinalizarArraste(),
              onCancelarArraste: () => _tratarCancelarArraste(),
              listaPeca: widget.listaPeca,
              indiceSelecionado: widget.indiceSelecionado,
              indiceArrastando: indiceArrastando,
            ),
          ],
        ),
        if (pecaArrastando != null && posicaoPonteiro != null) _montarPecaFlutuante(context, pecaArrastando, posicaoPonteiro),
      ],
    );
  }
}

class _PintorPecaFlutuanteHexagono extends CustomPainter {
  final CoresJogo cores;
  final PecaHexagono peca;
  final double vlRaioHexagono;
  final bool encaixeValido;

  const _PintorPecaFlutuanteHexagono({
    required this.cores,
    required this.peca,
    required this.vlRaioHexagono,
    required this.encaixeValido,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Color corPeca = cores.buscarCorPecaHexagonos(peca.cdCor);
    final List<PontoHexagono> listaPonto = <PontoHexagono>[];

    double vlMinimoX = double.infinity;
    double vlMaximoX = -double.infinity;
    double vlMinimoY = double.infinity;
    double vlMaximoY = -double.infinity;

    for (final CoordenadaHexagono coordenada in peca.listaCoordenada) {
      final PontoHexagono ponto = HexagonosRegras.calcularPixelPorCoordenada(coordenada, vlRaioHexagono);

      listaPonto.add(ponto);

      if (ponto.vlX < vlMinimoX) {
        vlMinimoX = ponto.vlX;
      }

      if (ponto.vlX > vlMaximoX) {
        vlMaximoX = ponto.vlX;
      }

      if (ponto.vlY < vlMinimoY) {
        vlMinimoY = ponto.vlY;
      }

      if (ponto.vlY > vlMaximoY) {
        vlMaximoY = ponto.vlY;
      }
    }

    final double vlCentroPecaX = (vlMinimoX + vlMaximoX) * 0.5;
    final double vlCentroPecaY = (vlMinimoY + vlMaximoY) * 0.5;
    final double vlDeslocamentoX = (size.width * 0.5) - vlCentroPecaX;
    final double vlDeslocamentoY = (size.height * 0.5) - vlCentroPecaY;
    final double vlRaioDesenho = vlRaioHexagono * 0.9;

    final Paint tintaSombra = Paint()
      ..color = cores.usaNeon
          ? corPeca.withValues(
              alpha: 0.45,
            )
          : cores.corTinta.withValues(
              alpha: 0.25,
            )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);

    final Paint tintaPeca = Paint()
      ..color = corPeca.withValues(
        alpha: encaixeValido ? 0.72 : 0.92,
      );

    for (final PontoHexagono ponto in listaPonto) {
      final Offset centro = Offset(ponto.vlX + vlDeslocamentoX, ponto.vlY + vlDeslocamentoY);
      final Path caminho = montarCaminhoHexagono(centro, vlRaioDesenho);

      canvas.drawPath(caminho, tintaSombra);
      canvas.drawPath(caminho, tintaPeca);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorPecaFlutuanteHexagono oldDelegate) {
    return oldDelegate.cores != cores || oldDelegate.peca != peca || oldDelegate.vlRaioHexagono != vlRaioHexagono || oldDelegate.encaixeValido != encaixeValido;
  }
}
