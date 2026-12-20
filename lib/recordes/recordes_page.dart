import 'package:flutter/material.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class RecordesPage extends StatelessWidget {
  const RecordesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final String dsTitulo = cores.usaNeon ? 'Recordes'.toUpperCase() : 'Recordes';

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18.0, 12.0, 18.0, 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(dsTitulo, style: tema.textTheme.headlineMedium),
            const SizedBox(height: 4.0),
            Text('Tudo salvo no seu aparelho', style: tema.textTheme.bodySmall),
            const SizedBox(height: 20.0),
            CartaoTabuleiro(
              padding: const EdgeInsets.all(20.0),
              child: Center(
                child: Text(
                  'Seus recordes aparecerão aqui na Fase 2',
                  style: tema.textTheme.bodyMedium?.copyWith(color: cores.corTintaSuave),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
