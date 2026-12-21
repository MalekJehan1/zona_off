import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class PilulaInfo extends StatelessWidget {
  final String dsTexto;
  final IconData? icone;
  final Color? corIcone;

  const PilulaInfo({super.key, required this.dsTexto, this.icone, this.corIcone});

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11.0,
        vertical: 6.0,
      ),
      decoration: BoxDecoration(
        color: cores.corSuperficie,
        borderRadius: BorderRadius.circular(12.0),
        border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
        boxShadow: cores.usaNeon ? null : <BoxShadow>[BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 3.0))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icone != null) ...<Widget>[
            Icon(
              icone,
              size: 14.0,
              color: corIcone ?? cores.corDestaqueTexto,
            ),
            const SizedBox(
              width: 5.0,
            ),
          ],
          Text(
            dsTexto,
            style: tema.textTheme.bodySmall?.copyWith(color: cores.corTinta, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
