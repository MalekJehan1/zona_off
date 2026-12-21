import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/blocos/blocos_regras.dart';

class TabuleiroBlocosWidget extends StatefulWidget {
  final ValueChanged<PosicaoBloco> onEncaixar;
  final List<int> listaCelula;
  final Set<int> listaIndiceLimpando;
  final bool animandoSaida;
  final PecaBloco? pecaSelecionada;
  final PecaBloco? pecaPreviaExterna;
  final PosicaoBloco? origemPreviaExterna;

  const TabuleiroBlocosWidget({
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

  Widget _montarCelula(BuildContext context, int cdCor, PecaBloco? pecaPrevia, bool emPrevia, bool emPreviaLimpeza, bool emLimpeza) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final bool preenchida = cdCor >= 0;
    final Color corBase = preenchida ? cores.buscarCorPecaBlocos(cdCor) : cores.buscarCorCelulaVazia();
    final Color? corPecaPrevia = pecaPrevia == null ? null : cores.buscarCorPecaBlocos(pecaPrevia.cdCor);

    Color corFundo = corBase;

    if (emLimpeza && preenchida) {
      corFundo = Color.lerp(corBase, cores.corTextoSobreDestaque, 0.35) ?? corBase;
    } else if (emPreviaLimpeza && preenchida) {
      corFundo = Color.lerp(corBase, cores.corTextoSobreDestaque, 0.32) ?? corBase;
    } else if (emPreviaLimpeza && emPrevia && corPecaPrevia != null) {
      corFundo = corPecaPrevia.withValues(alpha: 0.78);
    } else if (emPrevia && corPecaPrevia != null) {
      corFundo = corPecaPrevia.withValues(alpha: 0.45);
    }

    Border? borda;

    if (emLimpeza || emPreviaLimpeza) {
      borda = Border.all(color: cores.usaNeon ? cores.corLima : cores.corTextoSobreDestaque, width: 2.0);
    } else if (emPrevia && corPecaPrevia != null) {
      borda = Border.all(color: corPecaPrevia, width: 1.5);
    } else if (cores.usaNeon && !preenchida) {
      borda = Border.all(color: cores.corLinha.withValues(alpha: 0.55), width: 0.8);
    }

    List<BoxShadow>? listaSombra;

    if (emLimpeza && preenchida) {
      listaSombra = <BoxShadow>[BoxShadow(color: corBase.withValues(alpha: 0.65), blurRadius: 10.0)];
    } else if (emPreviaLimpeza) {
      final Color corBrilho = (preenchida ? corBase : (corPecaPrevia ?? corBase)).withValues(alpha: 0.55);

      listaSombra = <BoxShadow>[BoxShadow(color: corBrilho, blurRadius: 9.0)];
    } else if (preenchida) {
      listaSombra = cores.usaNeon
          ? <BoxShadow>[BoxShadow(color: corFundo.withValues(alpha: 0.32), blurRadius: 6.0)]
          : <BoxShadow>[BoxShadow(color: cores.corTinta.withValues(alpha: 0.16), offset: const Offset(0.0, 2.0))];
    }

    final Widget celula = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      decoration: BoxDecoration(color: corFundo, borderRadius: BorderRadius.circular(6.0), border: borda, boxShadow: listaSombra),
    );

    if (!emLimpeza) {
      return celula;
    }

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            color: cores.buscarCorCelulaVazia(),
            borderRadius: BorderRadius.circular(6.0),
            border: cores.usaNeon ? Border.all(color: cores.corLinha.withValues(alpha: 0.55), width: 0.8) : null,
          ),
        ),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeIn,
          opacity: widget.animandoSaida ? 0.0 : 1.0,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 220),
            curve: widget.animandoSaida ? Curves.easeInBack : Curves.easeOutBack,
            scale: widget.animandoSaida ? 0.25 : 1.04,
            child: celula,
          ),
        ),
      ],
    );
  }

  Widget _montarGrade(BuildContext context, double vlTamanhoTotal) {
    final bool usandoExterna = widget.pecaPreviaExterna != null;
    final PecaBloco? peca = usandoExterna ? widget.pecaPreviaExterna : widget.pecaSelecionada;
    final PosicaoBloco? origemAjustada = usandoExterna
        ? widget.origemPreviaExterna
        : ((peca != null && _origemPrevia != null)
              ? BlocosRegras.buscarMelhorOrigemEncaixe(widget.listaCelula, peca, _origemPrevia!.nrLinha, _origemPrevia!.nrColuna)
              : null);

    final Set<int> listaIndicePrevia = (peca != null && origemAjustada != null)
        ? BlocosRegras.calcularIndicesPrevia(widget.listaCelula, peca, origemAjustada.nrLinha, origemAjustada.nrColuna)
        : const <int>{};

    final Set<int> listaIndicePreviaLimpeza = (peca != null && origemAjustada != null)
        ? BlocosRegras.calcularIndicesLimpezaPrevia(widget.listaCelula, peca, origemAjustada.nrLinha, origemAjustada.nrColuna)
        : const <int>{};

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
          final bool emPreviaLimpeza = listaIndicePreviaLimpeza.contains(indice);
          final bool emLimpeza = widget.listaIndiceLimpando.contains(indice);

          return _montarCelula(context, cdCor, peca, emPrevia, emPreviaLimpeza, emLimpeza);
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
