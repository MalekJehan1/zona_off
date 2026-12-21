import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaVelhaWidget extends StatelessWidget {
  const MiniaturaVelhaWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    const List<String> listaValor = <String>['✕', '○', '', '', '✕', '○', '', '', '✕'];

    return SizedBox(
      width: 66.0,
      height: 66.0,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: listaValor.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 3.0,
          crossAxisSpacing: 3.0,
        ),
        itemBuilder: (BuildContext context, int indice) {
          final String dsValor = listaValor[indice];
          final Color corSimbolo = dsValor == '✕' ? cores.corCoral : cores.corCeu;

          return Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cores.usaNeon ? cores.corFundo : cores.corTextoSobreDestaque,
              borderRadius: BorderRadius.circular(5.0),
              border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
            ),
            child: Text(dsValor, style: tema.textTheme.labelLarge?.copyWith(fontSize: 13.0, color: corSimbolo, height: 1.0)),
          );
        },
      ),
    );
  }
}
