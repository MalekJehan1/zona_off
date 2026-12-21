import 'package:flutter/material.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/blocos/blocos_regras.dart';
import 'package:zona_off/jogos/blocos/widgets/bandeja_pecas_widget.dart';
import 'package:zona_off/jogos/blocos/widgets/tabuleiro_blocos_widget.dart';

class AreaJogoBlocosWidget extends StatefulWidget {
  final ValueChanged<int> onSelecionarPeca;
  final ValueChanged<PosicaoBloco> onEncaixarPeca;
  final void Function(int indicePeca, PosicaoBloco origem) onEncaixarPecaPorIndice;
  final List<int> listaCelula;
  final List<PecaBloco?> listaPeca;
  final Set<int> listaIndiceLimpando;
  final int? indiceSelecionado;
  final bool animandoSaida;
  final bool fimDeJogo;

  const AreaJogoBlocosWidget({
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
  State<AreaJogoBlocosWidget> createState() => _AreaJogoBlocosWidgetState();
}

class _AreaJogoBlocosWidgetState extends State<AreaJogoBlocosWidget> {
  static const double _vlDeslocamentoVertical = 96.0;
  static const double _vlSensibilidadeX = 1.4;
  static const double _vlSensibilidadeY = 1.58;
  static const double _vlEspacoCelula = 4.0;

  final GlobalKey _chaveArea = GlobalKey();
  final GlobalKey _chaveTabuleiro = GlobalKey();

  int? _indiceArrastando;
  Offset? _posicaoInicialPonteiro;
  Offset? _posicaoGlobalPonteiro;
  PosicaoBloco? _origemAlvo;
  double _vlTamanhoCelulaTabuleiro = 34.0;

  Offset _calcularCentroGlobalPeca(Offset posicaoGlobal) {
    final Offset inicio = _posicaoInicialPonteiro ?? posicaoGlobal;
    final Offset deslocamento = posicaoGlobal - inicio;

    return Offset(inicio.dx + (deslocamento.dx * _vlSensibilidadeX), inicio.dy - _vlDeslocamentoVertical + (deslocamento.dy * _vlSensibilidadeY));
  }

  void _atualizarAlvo(Offset posicaoGlobal, int indicePeca, {bool iniciando = false}) {
    final RenderBox? caixaTabuleiro = _chaveTabuleiro.currentContext?.findRenderObject() as RenderBox?;

    if (caixaTabuleiro == null || !caixaTabuleiro.hasSize) {
      return;
    }

    final PecaBloco? peca = widget.listaPeca[indicePeca];

    if (peca == null) {
      return;
    }

    if (iniciando || _posicaoInicialPonteiro == null) {
      _posicaoInicialPonteiro = posicaoGlobal;
    }

    final double vlTamanhoTotal = caixaTabuleiro.size.width;
    final double vlTamanhoCelula = vlTamanhoTotal / BlocosRegras.qtLado;
    final Offset centroGlobal = _calcularCentroGlobalPeca(posicaoGlobal);
    final Offset posicaoLocal = caixaTabuleiro.globalToLocal(centroGlobal);
    final PosicaoBloco? origemAlvo = BlocosRegras.calcularOrigemPorCentro(widget.listaCelula, peca, posicaoLocal.dx, posicaoLocal.dy, vlTamanhoCelula);

    setState(() {
      _indiceArrastando = indicePeca;
      _posicaoGlobalPonteiro = posicaoGlobal;
      _origemAlvo = origemAlvo;
      _vlTamanhoCelulaTabuleiro = (vlTamanhoTotal - (_vlEspacoCelula * (BlocosRegras.qtLado - 1))) / BlocosRegras.qtLado;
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

    _atualizarAlvo(posicaoGlobal, indice, iniciando: true);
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
    final PosicaoBloco? origem = _origemAlvo;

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

  void _encaixarPeca(PosicaoBloco origem) {
    widget.onEncaixarPeca(origem);
  }

  Widget _montarPecaFlutuante(BuildContext context, PecaBloco peca, Offset posicaoGlobal) {
    final RenderBox? caixaArea = _chaveArea.currentContext?.findRenderObject() as RenderBox?;

    if (caixaArea == null || !caixaArea.hasSize) {
      return const SizedBox.shrink();
    }

    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Color corPeca = cores.buscarCorPecaBlocos(peca.cdCor);
    final double vlTamanhoCelula = _vlTamanhoCelulaTabuleiro;
    final double vlPasso = vlTamanhoCelula + _vlEspacoCelula;
    final double vlLargura = peca.qtLargura * vlTamanhoCelula + (peca.qtLargura - 1) * _vlEspacoCelula;
    final double vlAltura = peca.qtAltura * vlTamanhoCelula + (peca.qtAltura - 1) * _vlEspacoCelula;
    final Offset centroGlobal = _calcularCentroGlobalPeca(posicaoGlobal);
    final Offset centroLocal = caixaArea.globalToLocal(centroGlobal);
    final List<Widget> listaQuadrado = <Widget>[];

    for (final PosicaoBloco posicao in peca.listaPosicao) {
      listaQuadrado.add(
        Positioned(
          left: posicao.nrColuna * vlPasso,
          top: posicao.nrLinha * vlPasso,
          width: vlTamanhoCelula,
          height: vlTamanhoCelula,
          child: Container(
            decoration: BoxDecoration(
              color: corPeca.withValues(alpha: _origemAlvo == null ? 0.92 : 0.72),
              borderRadius: BorderRadius.circular(6.0),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: cores.usaNeon ? corPeca.withValues(alpha: 0.45) : cores.corTinta.withValues(alpha: 0.25),
                  blurRadius: 10.0,
                  offset: const Offset(0.0, 4.0),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Positioned(
      left: centroLocal.dx - vlLargura * 0.5,
      top: centroLocal.dy - vlAltura * 0.5,
      width: vlLargura,
      height: vlAltura,
      child: IgnorePointer(
        child: Stack(
          children: listaQuadrado,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int? indiceSelecionado = widget.indiceSelecionado;
    final PecaBloco? pecaSelecionada = indiceSelecionado == null ? null : widget.listaPeca[indiceSelecionado];
    final int? indiceArrastando = _indiceArrastando;
    final PecaBloco? pecaArrastando = indiceArrastando == null ? null : widget.listaPeca[indiceArrastando];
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
                child: TabuleiroBlocosWidget(
                  onEncaixar: (PosicaoBloco origem) => _encaixarPeca(origem),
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
            BandejaPecasWidget(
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
