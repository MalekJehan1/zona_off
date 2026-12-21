import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaSudokuWidget extends StatelessWidget {
  const MiniaturaSudokuWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    const List<String> listaValor = <String>['5', '', '3', '', '7', '', '9', '1', ''];

    return Container(
      width: 64.0,
      height: 64.0,
      padding: const EdgeInsets.all(3.0),
      decoration: BoxDecoration(
        color: cores.usaNeon ? cores.corFundo : cores.corTextoSobreDestaque,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: cores.usaNeon ? cores.corCiano : cores.corTinta,
          width: 1.5,
        ),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: listaValor.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
        ),
        itemBuilder: (BuildContext context, int indice) {
          final String dsValor = listaValor[indice];
          final bool destaque = indice == 4;

          return Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: destaque ? (cores.usaNeon ? cores.corCiano.withValues(alpha: 0.25) : cores.corNavAtivoFundo) : null,
              border: Border.all(
                color: cores.corLinha,
                width: 0.6,
              ),
            ),
            child: Text(
              dsValor,
              style: tema.textTheme.labelLarge?.copyWith(fontSize: 11.0, color: destaque ? cores.corDestaqueTexto : cores.corTinta, height: 1.0),
            ),
          );
        },
      ),
    );
  }
}
