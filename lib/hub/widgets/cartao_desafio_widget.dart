import 'package:flutter/material.dart';
import 'package:zona_off/catalogo/jogo_info.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class CartaoDesafioWidget extends StatelessWidget {
  final VoidCallback onJogar;
  final JogoInfo jogo;

  const CartaoDesafioWidget({super.key, required this.onJogar, required this.jogo});

  void _acionarJogar() {
    onJogar();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final String dsNome = cores.usaNeon ? jogo.nmJogo.toUpperCase() : jogo.nmJogo;

    return GestureDetector(
      onTap: () => _acionarJogar(),
      child: Container(
        padding: const EdgeInsets.all(18.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[cores.corHeroInicio, cores.corHeroFim],
          ),
          borderRadius: BorderRadius.circular(26.0),
          border: cores.usaNeon ? Border.all(color: cores.corMagenta, width: cores.vlBordaNeon) : null,
          boxShadow: cores.usaNeon
              ? <BoxShadow>[BoxShadow(color: cores.corMagenta.withValues(alpha: 0.45), blurRadius: 24.0)]
              : <BoxShadow>[
                  BoxShadow(color: cores.corVioletaEscuro, offset: const Offset(0.0, 7.0)),
                  BoxShadow(color: cores.corVioletaEscuro.withValues(alpha: 0.30), offset: const Offset(0.0, 14.0), blurRadius: 24.0),
                ],
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'DESAFIO DO DIA',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: cores.corTextoSobreDestaque.withValues(alpha: 0.85),
                      fontSize: 11.0,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(
                    height: 4.0,
                  ),
                  Text(
                    dsNome,
                    style: tema.textTheme.headlineMedium?.copyWith(color: cores.corTextoSobreDestaque, fontSize: cores.usaNeon ? 20.0 : 22.0),
                  ),
                  const SizedBox(
                    height: 4.0,
                  ),
                  Text(jogo.dsResumo, style: tema.textTheme.bodySmall?.copyWith(color: cores.corTextoSobreDestaque.withValues(alpha: 0.90))),
                  const SizedBox(
                    height: 12.0,
                  ),
                  BotaoJogo(
                    onTap: () => _acionarJogar(),
                    dsRotulo: 'Jogar',
                    estilo: EstiloBotaoJogo.hero,
                    icone: Icons.play_arrow_rounded,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              width: 10.0,
            ),
            Transform.rotate(angle: 0.12, child: jogo.construtorMiniatura(context)),
          ],
        ),
      ),
    );
  }
}
