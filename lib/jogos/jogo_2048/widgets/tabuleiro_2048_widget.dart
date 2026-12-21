import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/jogo_2048/jogo_2048_regras.dart';

class Tabuleiro2048Widget extends StatefulWidget {
  final ValueChanged<Direcao2048> onDeslizar;
  final List<int> listaPeca;

  const Tabuleiro2048Widget({super.key, required this.onDeslizar, required this.listaPeca});

  @override
  State<Tabuleiro2048Widget> createState() => _Tabuleiro2048WidgetState();
}

class _Tabuleiro2048WidgetState extends State<Tabuleiro2048Widget> {
  final FocusNode _focoTeclado = FocusNode();
  Offset _pontoInicioArraste = Offset.zero;

  @override
  void dispose() {
    _focoTeclado.dispose();
    super.dispose();
  }

  void _tratarInicioArraste(DragStartDetails detalhes) {
    _pontoInicioArraste = detalhes.localPosition;
  }

  void _tratarAtualizacaoArraste(DragUpdateDetails detalhes) {
    final Offset delta = detalhes.localPosition - _pontoInicioArraste;

    if (delta.dx.abs() < 28.0 && delta.dy.abs() < 28.0) {
      return;
    }

    _pontoInicioArraste = detalhes.localPosition;

    if (delta.dx.abs() > delta.dy.abs()) {
      widget.onDeslizar(delta.dx > 0.0 ? Direcao2048.direita : Direcao2048.esquerda);
      return;
    }

    widget.onDeslizar(delta.dy > 0.0 ? Direcao2048.baixo : Direcao2048.cima);
  }

  void _tratarFimArraste(DragEndDetails detalhes) {
    final Offset velocidade = detalhes.velocity.pixelsPerSecond;

    if (velocidade.dx.abs() < 40.0 && velocidade.dy.abs() < 40.0) {
      return;
    }

    if (velocidade.dx.abs() > velocidade.dy.abs()) {
      widget.onDeslizar(velocidade.dx > 0.0 ? Direcao2048.direita : Direcao2048.esquerda);
      return;
    }

    widget.onDeslizar(velocidade.dy > 0.0 ? Direcao2048.baixo : Direcao2048.cima);
  }

  void _tratarTecla(KeyEvent evento) {
    if (evento is! KeyDownEvent) {
      return;
    }

    final LogicalKeyboardKey tecla = evento.logicalKey;

    if (tecla == LogicalKeyboardKey.arrowLeft) {
      widget.onDeslizar(Direcao2048.esquerda);
      return;
    }

    if (tecla == LogicalKeyboardKey.arrowRight) {
      widget.onDeslizar(Direcao2048.direita);
      return;
    }

    if (tecla == LogicalKeyboardKey.arrowUp) {
      widget.onDeslizar(Direcao2048.cima);
      return;
    }

    if (tecla == LogicalKeyboardKey.arrowDown) {
      widget.onDeslizar(Direcao2048.baixo);
    }
  }

  Widget _montarCelula(BuildContext context, int vlPeca) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;

    if (vlPeca == 0) {
      return Container(
        decoration: BoxDecoration(
          color: cores.buscarCorCelulaVazia(),
          borderRadius: BorderRadius.circular(12.0),
          border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
        ),
      );
    }

    final Color corPeca = cores.buscarCorPeca2048(vlPeca);
    final Color corTexto = cores.buscarCorTextoPeca2048(vlPeca);
    final double vlFonte = vlPeca >= 1024 ? 19.0 : (vlPeca >= 128 ? 22.0 : 26.0);

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cores.usaNeon ? cores.corFundo : corPeca,
        borderRadius: BorderRadius.circular(12.0),
        border: cores.usaNeon ? Border.all(color: corPeca, width: 1.5) : null,
        boxShadow: cores.usaNeon
            ? <BoxShadow>[BoxShadow(color: corPeca.withValues(alpha: 0.40), blurRadius: 10.0)]
            : <BoxShadow>[BoxShadow(color: cores.corTinta.withValues(alpha: 0.12), offset: const Offset(0.0, 3.0))],
      ),
      child: Text(
        '$vlPeca',
        style: tema.textTheme.titleLarge?.copyWith(color: corTexto, fontSize: vlFonte, height: 1.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      onKeyEvent: (KeyEvent evento) => _tratarTecla(evento),
      focusNode: _focoTeclado,
      autofocus: true,
      child: GestureDetector(
        onPanStart: (DragStartDetails detalhes) => _tratarInicioArraste(detalhes),
        onPanUpdate: (DragUpdateDetails detalhes) => _tratarAtualizacaoArraste(detalhes),
        onPanEnd: (DragEndDetails detalhes) => _tratarFimArraste(detalhes),
        child: CartaoTabuleiro(
          child: AspectRatio(
            aspectRatio: 1.0,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.listaPeca.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Jogo2048Regras.qtLado,
                mainAxisSpacing: 8.0,
                crossAxisSpacing: 8.0,
              ),
              itemBuilder: (BuildContext context, int indice) => _montarCelula(context, widget.listaPeca[indice]),
            ),
          ),
        ),
      ),
    );
  }
}
