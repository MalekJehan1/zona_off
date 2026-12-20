import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class CartaoTabuleiro extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const CartaoTabuleiro({super.key, required this.child, this.padding = const EdgeInsets.all(10.0)});

  List<BoxShadow> _montarSombras(CoresJogo cores) {
    if (cores.usaNeon) {
      return <BoxShadow>[BoxShadow(color: cores.corVioleta.withValues(alpha: 0.25), blurRadius: 24.0)];
    }

    return <BoxShadow>[
      BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 6.0)),
      BoxShadow(color: cores.corTinta.withValues(alpha: 0.08), offset: const Offset(0.0, 12.0), blurRadius: 24.0),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: cores.corSuperficieSecundaria,
        borderRadius: BorderRadius.circular(cores.vlRaioCartao),
        border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
        boxShadow: _montarSombras(cores),
      ),
      child: child,
    );
  }
}
