import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class BandejaPecas extends StatelessWidget {
  final ValueChanged<int> onSelecionarPeca;
  final void Function(int indice, Offset posicaoGlobal)? onIniciarArraste;
  final ValueChanged<Offset>? onAtualizarArraste;
  final VoidCallback? onFinalizarArraste;
  final VoidCallback? onCancelarArraste;
  final int qtPeca;
  final bool Function(int indice) verificarVazio;
  final Widget Function(BuildContext context, int indice) construtorPeca;
  final int? indiceSelecionado;
  final int? indiceArrastando;

  const BandejaPecas({
    super.key,
    required this.onSelecionarPeca,
    required this.qtPeca,
    required this.verificarVazio,
    required this.construtorPeca,
    required this.indiceSelecionado,
    this.onIniciarArraste,
    this.onAtualizarArraste,
    this.onFinalizarArraste,
    this.onCancelarArraste,
    this.indiceArrastando,
  });

  void _selecionar(int indice) {
    onSelecionarPeca(indice);
  }

  void _iniciarArraste(int indice, DragStartDetails detalhes) {
    onIniciarArraste?.call(indice, detalhes.globalPosition);
  }

  void _atualizarArraste(DragUpdateDetails detalhes) {
    onAtualizarArraste?.call(detalhes.globalPosition);
  }

  void _finalizarArraste() {
    onFinalizarArraste?.call();
  }

  void _cancelarArraste() {
    onCancelarArraste?.call();
  }

  Widget _montarEspaco(BuildContext context, int indice) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final bool vazio = verificarVazio(indice);
    final bool selecionada = !vazio && indiceSelecionado == indice;
    final bool arrastando = !vazio && indiceArrastando == indice;
    final Color corBorda = selecionada ? (cores.usaNeon ? cores.corLima : cores.corVioleta) : cores.corLinha;
    final Color corFundo = selecionada ? (cores.usaNeon ? cores.corSuperficieSecundaria : cores.corNavAtivoFundo) : cores.corSuperficie;
    final List<BoxShadow> listaSombra = cores.usaNeon
        ? (selecionada
              ? <BoxShadow>[
                  BoxShadow(
                    color: cores.corLima.withValues(
                      alpha: 0.35,
                    ),
                    blurRadius: 14.0,
                  ),
                ]
              : <BoxShadow>[])
        : <BoxShadow>[
            BoxShadow(
              color: selecionada
                  ? cores.corVioletaEscuro.withValues(
                      alpha: 0.35,
                    )
                  : cores.corLinha,
              offset: const Offset(0.0, 4.0),
            ),
          ];

    return Expanded(
      child: GestureDetector(
        onTap: vazio ? null : () => _selecionar(indice),
        onPanStart: vazio ? null : (DragStartDetails detalhes) => _iniciarArraste(indice, detalhes),
        onPanUpdate: vazio ? null : (DragUpdateDetails detalhes) => _atualizarArraste(detalhes),
        onPanEnd: vazio ? null : (DragEndDetails detalhes) => _finalizarArraste(),
        onPanCancel: vazio ? null : () => _cancelarArraste(),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 120,
          ),
          curve: Curves.easeOutCubic,
          height: 86.0,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: vazio
                ? cores.corSuperficieSecundaria.withValues(
                    alpha: 0.45,
                  )
                : corFundo,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: vazio
                  ? cores.corLinha.withValues(
                      alpha: 0.5,
                    )
                  : corBorda,
              width: selecionada ? 2.5 : 1.2,
            ),
            boxShadow: vazio ? null : listaSombra,
          ),
          child: vazio
              ? const SizedBox.shrink()
              : Opacity(
                  opacity: arrastando ? 0.25 : 1.0,
                  child: construtorPeca(context, indice),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> listaEspaco = <Widget>[];

    for (int indice = 0; indice < qtPeca; indice++) {
      if (indice > 0) {
        listaEspaco.add(
          const SizedBox(
            width: 10.0,
          ),
        );
      }

      listaEspaco.add(_montarEspaco(context, indice));
    }

    return Row(
      children: listaEspaco,
    );
  }
}
