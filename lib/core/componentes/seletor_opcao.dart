import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class OpcaoSeletor<T> {
  final T valor;
  final String dsRotulo;

  const OpcaoSeletor({required this.valor, required this.dsRotulo});
}

class SeletorOpcao<T> extends StatelessWidget {
  final ValueChanged<T> onSelecionar;
  final List<OpcaoSeletor<T>> listaOpcao;
  final T valorSelecionado;
  final bool rolavel;

  const SeletorOpcao({super.key, required this.onSelecionar, required this.listaOpcao, required this.valorSelecionado, this.rolavel = true});

  void _selecionarOpcao(T valor) {
    onSelecionar(valor);
  }

  Widget _montarChip(BuildContext context, OpcaoSeletor<T> opcao) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final bool selecionado = opcao.valor == valorSelecionado;

    final Color corFundo = selecionado ? (cores.usaNeon ? Colors.transparent : cores.corTinta) : cores.corSuperficie;
    final Color corTexto = selecionado ? (cores.usaNeon ? cores.corCiano : cores.corTextoSobreDestaque) : cores.corTintaSuave;
    final Color corBorda = selecionado ? (cores.usaNeon ? cores.corCiano : cores.corTinta) : cores.corLinha;

    final List<BoxShadow> listaSombra = cores.usaNeon
        ? (selecionado ? <BoxShadow>[BoxShadow(color: cores.corCiano.withValues(alpha: 0.45), blurRadius: 12.0)] : <BoxShadow>[])
        : <BoxShadow>[BoxShadow(color: selecionado ? cores.corSombraEscura : cores.corLinha, offset: const Offset(0.0, 3.0))];

    return GestureDetector(
      onTap: () => _selecionarOpcao(opcao.valor),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(
          horizontal: 14.0,
          vertical: 8.0,
        ),
        decoration: BoxDecoration(
          color: corFundo,
          borderRadius: BorderRadius.circular(14.0),
          border: cores.usaNeon ? Border.all(color: corBorda, width: selecionado ? 1.5 : 1.0) : null,
          boxShadow: listaSombra,
        ),
        child: Text(
          opcao.dsRotulo,
          style: tema.textTheme.bodySmall?.copyWith(color: corTexto, fontSize: 13.0, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> listaItem = <Widget>[];

    for (int indice = 0; indice < listaOpcao.length; indice++) {
      if (indice > 0) {
        listaItem.add(
          const SizedBox(
            width: 8.0,
          ),
        );
      }

      listaItem.add(_montarChip(context, listaOpcao[indice]));
    }

    if (rolavel) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(
          bottom: 4.0,
        ),
        child: Row(
          children: listaItem,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(
        bottom: 4.0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: listaItem,
      ),
    );
  }
}
