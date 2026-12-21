import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class CabecalhoJogo extends StatelessWidget {
  final VoidCallback onVoltar;
  final String dsTitulo;
  final Widget? acaoDireita;

  const CabecalhoJogo({super.key, required this.onVoltar, required this.dsTitulo, this.acaoDireita});

  void _acionarVoltar() {
    onVoltar();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final String dsTextoTitulo = cores.usaNeon ? dsTitulo.toUpperCase() : dsTitulo;

    return Padding(
      padding: const EdgeInsets.only(
        top: 8.0,
        bottom: 14.0,
      ),
      child: Row(
        children: <Widget>[
          GestureDetector(
            onTap: () => _acionarVoltar(),
            child: Container(
              width: 40.0,
              height: 40.0,
              decoration: BoxDecoration(
                color: cores.corSuperficie,
                borderRadius: BorderRadius.circular(14.0),
                border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
                boxShadow: cores.usaNeon ? null : <BoxShadow>[BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 4.0))],
              ),
              child: Icon(
                Icons.chevron_left_rounded,
                size: 26.0,
                color: cores.corTinta,
              ),
            ),
          ),
          const SizedBox(
            width: 12.0,
          ),
          Expanded(
            child: Text(
              dsTextoTitulo,
              style: tema.textTheme.titleLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (acaoDireita != null) ...<Widget>[
            const SizedBox(
              width: 8.0,
            ),
            acaoDireita!,
          ],
        ],
      ),
    );
  }
}
