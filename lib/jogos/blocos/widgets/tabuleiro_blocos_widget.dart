import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/blocos/blocos_regras.dart';

class TabuleiroBlocosWidget extends StatefulWidget {
  final ValueChanged<PosicaoBloco> onEncaixar;
  final List<int> listaCelula;
  final PecaBloco? pecaSelecionada;

  const TabuleiroBlocosWidget({super.key, required this.onEncaixar, required this.listaCelula, required this.pecaSelecionada});

  @override
  State<TabuleiroBlocosWidget> createState() => _TabuleiroBlocosWidgetState();
}

class _TabuleiroBlocosWidgetState extends State<TabuleiroBlocosWidget> {
  static const double _vlEspaco = 4.0;

  PosicaoBloco? _origemPrevia;

  @override
  void didUpdateWidget(covariant TabuleiroBlocosWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.pecaSelecionada != widget.pecaSelecionada) {
      _origemPrevia = null;
    }
  }

  PosicaoBloco _calcularPosicao(Offset posicaoLocal, double vlTamanhoTotal) {
    final double vlTamanhoCelula = vlTamanhoTotal / BlocosRegras.qtLado;
    final int nrColuna = (posicaoLocal.dx / vlTamanhoCelula).floor().clamp(0, BlocosRegras.qtLado - 1);
    final int nrLinha = (posicaoLocal.dy / vlTamanhoCelula).floor().clamp(0, BlocosRegras.qtLado - 1);

    return PosicaoBloco(nrLinha: nrLinha, nrColuna: nrColuna);
  }

  void _atualizarPrevia(Offset posicaoLocal, double vlTamanhoTotal) {
    if (widget.pecaSelecionada == null) {
      return;
    }

    final PosicaoBloco posicao = _calcularPosicao(posicaoLocal, vlTamanhoTotal);

    if (_origemPrevia?.nrLinha == posicao.nrLinha && _origemPrevia?.nrColuna == posicao.nrColuna) {
      return;
    }

    setState(() {
      _origemPrevia = posicao;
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

  void _tratarToque(TapUpDetails detalhes, double vlTamanhoTotal) {
    final PosicaoBloco posicao = _calcularPosicao(detalhes.localPosition, vlTamanhoTotal);

    _limparPrevia();
    widget.onEncaixar(posicao);
  }

  void _tratarInicioArraste(DragStartDetails detalhes, double vlTamanhoTotal) {
    _atualizarPrevia(detalhes.localPosition, vlTamanhoTotal);
  }

  void _tratarArraste(DragUpdateDetails detalhes, double vlTamanhoTotal) {
    _atualizarPrevia(detalhes.localPosition, vlTamanhoTotal);
  }

  void _tratarFimArraste(DragEndDetails detalhes) {
    final PosicaoBloco? origem = _origemPrevia;

    _limparPrevia();

    if (origem != null) {
      widget.onEncaixar(origem);
    }
  }

  void _tratarCancelamentoArraste() {
    _limparPrevia();
  }

  Widget _montarCelula(BuildContext context, int cdCor, bool emPrevia) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final bool preenchida = cdCor >= 0;
    final PecaBloco? pecaSelecionada = widget.pecaSelecionada;
    final Color corFundo = preenchida
        ? cores.buscarCorPecaBlocos(cdCor)
        : (emPrevia && pecaSelecionada != null ? cores.buscarCorPecaBlocos(pecaSelecionada.cdCor).withValues(alpha: 0.42) : cores.buscarCorCelulaVazia());

    final Border? borda = emPrevia && pecaSelecionada != null
        ? Border.all(color: cores.buscarCorPecaBlocos(pecaSelecionada.cdCor), width: 1.5)
        : (cores.usaNeon && !preenchida ? Border.all(color: cores.corLinha.withValues(alpha: 0.55), width: 0.8) : null);

    final List<BoxShadow>? listaSombra = preenchida
        ? (cores.usaNeon
              ? <BoxShadow>[BoxShadow(color: corFundo.withValues(alpha: 0.32), blurRadius: 6.0)]
              : <BoxShadow>[BoxShadow(color: cores.corTinta.withValues(alpha: 0.16), offset: const Offset(0.0, 2.0))])
        : null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      decoration: BoxDecoration(color: corFundo, borderRadius: BorderRadius.circular(6.0), border: borda, boxShadow: listaSombra),
    );
  }

  Widget _montarGrade(BuildContext context, double vlTamanhoTotal) {
    final PecaBloco? peca = widget.pecaSelecionada;
    final PosicaoBloco? origem = _origemPrevia;
    final PosicaoBloco? origemAjustada = (peca != null && origem != null)
        ? BlocosRegras.buscarMelhorOrigemEncaixe(widget.listaCelula, peca, origem.nrLinha, origem.nrColuna)
        : null;

    final Set<int> listaIndicePrevia = (peca != null && origemAjustada != null)
        ? BlocosRegras.calcularIndicesPrevia(widget.listaCelula, peca, origemAjustada.nrLinha, origemAjustada.nrColuna)
        : <int>{};

    return GestureDetector(
      onTapUp: (TapUpDetails detalhes) => _tratarToque(detalhes, vlTamanhoTotal),
      onPanStart: (DragStartDetails detalhes) => _tratarInicioArraste(detalhes, vlTamanhoTotal),
      onPanUpdate: (DragUpdateDetails detalhes) => _tratarArraste(detalhes, vlTamanhoTotal),
      onPanEnd: (DragEndDetails detalhes) => _tratarFimArraste(detalhes),
      onPanCancel: () => _tratarCancelamentoArraste(),
      behavior: HitTestBehavior.opaque,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: BlocosRegras.qtTotalCelula,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: BlocosRegras.qtLado,
          mainAxisSpacing: _vlEspaco,
          crossAxisSpacing: _vlEspaco,
        ),
        itemBuilder: (BuildContext context, int indice) {
          final int cdCor = widget.listaCelula[indice];
          final bool emPrevia = listaIndicePrevia.contains(indice);

          return _montarCelula(context, cdCor, emPrevia);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return _montarGrade(context, constraints.maxWidth);
        },
      ),
    );
  }
}
