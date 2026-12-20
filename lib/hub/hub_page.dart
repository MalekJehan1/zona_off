import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/componentes/cartao_tabuleiro.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class HubPage extends ConsumerWidget {
  const HubPage({super.key});

  void _testarBotao(WidgetRef ref) {
    ref.read(vibracaoProvider).vibrarLeve();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final String dsTitulo = cores.usaNeon ? 'Zona Off'.toUpperCase() : 'Zona Off';

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18.0, 12.0, 18.0, 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(dsTitulo, style: tema.textTheme.headlineMedium)),
                const PilulaInfo(dsTexto: 'Offline', icone: Icons.airplanemode_active_rounded),
              ],
            ),
            const SizedBox(height: 6.0),
            Text('Fundação pronta — jogos entram na Fase 2', style: tema.textTheme.bodySmall),
            const SizedBox(height: 20.0),
            CartaoTabuleiro(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(cores.usaNeon ? 'ESTILO NEON ATIVO' : 'Estilo Brinquedo ativo', style: tema.textTheme.titleMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 14.0),
                  BotaoJogo(onTap: () => _testarBotao(ref), dsRotulo: 'Testar toque', icone: Icons.play_arrow_rounded, expandido: true),
                  const SizedBox(height: 10.0),
                  BotaoJogo(onTap: () => _testarBotao(ref), dsRotulo: 'Secundário', estilo: EstiloBotaoJogo.secundario, expandido: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
