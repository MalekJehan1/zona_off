import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class MiniaturaMemoriaWidget extends StatelessWidget {
  const MiniaturaMemoriaWidget({super.key});

  Widget _montarCarta(BuildContext context, {required bool virada, required String dsEmoji}) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;

    return Container(
      width: 30.0,
      height: 40.0,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: virada ? (cores.usaNeon ? cores.corFundo : cores.corTextoSobreDestaque) : cores.corVioleta,
        borderRadius: BorderRadius.circular(7.0),
        border: cores.usaNeon ? Border.all(color: virada ? cores.corCiano : cores.corVioleta, width: 1.2) : null,
        boxShadow: cores.usaNeon
            ? <BoxShadow>[BoxShadow(color: cores.corVioleta.withValues(alpha: 0.55), blurRadius: 8.0)]
            : <BoxShadow>[BoxShadow(color: cores.corTinta.withValues(alpha: 0.16), offset: const Offset(0.0, 3.0))],
      ),
      child: Text(
        virada ? dsEmoji : '?',
        style: tema.textTheme.labelLarge?.copyWith(fontSize: virada ? 17.0 : 16.0, color: cores.corTextoSobreDestaque, height: 1.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _montarCarta(context, virada: true, dsEmoji: '🚀'),
        const SizedBox(
          width: 6.0,
        ),
        _montarCarta(context, virada: false, dsEmoji: ''),
      ],
    );
  }
}
