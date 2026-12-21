import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class Miniatura2048Widget extends StatelessWidget {
  const Miniatura2048Widget({super.key});

  Widget _montarBloco(BuildContext context, String dsValor, Color corFundo, Color corTexto) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;

    return Container(
      width: 30.0,
      height: 30.0,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cores.usaNeon ? cores.corFundo : corFundo,
        borderRadius: BorderRadius.circular(7.0),
        border: cores.usaNeon ? Border.all(color: corFundo, width: 1.2) : null,
        boxShadow: cores.usaNeon
            ? <BoxShadow>[BoxShadow(color: corFundo.withValues(alpha: 0.4), blurRadius: 6.0)]
            : <BoxShadow>[BoxShadow(color: cores.corTinta.withValues(alpha: 0.14), offset: const Offset(0.0, 2.0))],
      ),
      child: Text(
        dsValor,
        style: tema.textTheme.labelLarge?.copyWith(fontSize: dsValor.length >= 3 ? 10.0 : 12.0, color: cores.usaNeon ? corFundo : corTexto, height: 1.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _montarBloco(context, '2', cores.corSol, cores.corTinta),
            const SizedBox(
              width: 4.0,
            ),
            _montarBloco(context, '4', cores.corCoral, cores.corTextoSobreDestaque),
          ],
        ),
        const SizedBox(
          height: 4.0,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _montarBloco(context, '16', cores.corVioleta, cores.corTextoSobreDestaque),
            const SizedBox(
              width: 4.0,
            ),
            _montarBloco(context, '64', cores.corMenta, cores.corTinta),
          ],
        ),
      ],
    );
  }
}
