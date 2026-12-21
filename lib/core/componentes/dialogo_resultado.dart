import 'package:flutter/material.dart';
import 'package:zona_off/core/componentes/botao_jogo.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class EstatisticaResultado {
  final String dsRotulo;
  final String dsValor;

  const EstatisticaResultado({required this.dsRotulo, required this.dsValor});
}

class DialogoResultado extends StatelessWidget {
  final VoidCallback onJogarNovamente;
  final VoidCallback onVoltar;
  final String dsTitulo;
  final String? dsSubtitulo;
  final List<EstatisticaResultado> listaEstatistica;
  final String dsBotaoPrincipal;

  const DialogoResultado({
    super.key,
    required this.onJogarNovamente,
    required this.onVoltar,
    required this.dsTitulo,
    required this.listaEstatistica,
    this.dsSubtitulo,
    this.dsBotaoPrincipal = 'Jogar de novo',
  });

  void _acionarJogarNovamente() {
    onJogarNovamente();
  }

  void _acionarVoltar() {
    onVoltar();
  }

  Widget _montarEstatistica(BuildContext context, EstatisticaResultado item) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4.0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(item.dsRotulo, style: tema.textTheme.bodyMedium?.copyWith(color: cores.corTintaSuave)),
          Text(item.dsValor, style: tema.textTheme.titleMedium?.copyWith(color: cores.corDestaqueTexto)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final String dsTextoTitulo = cores.usaNeon ? dsTitulo.toUpperCase() : dsTitulo;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 24.0,
      ),
      child: Container(
        padding: const EdgeInsets.all(22.0),
        decoration: BoxDecoration(
          color: cores.corSuperficie,
          borderRadius: BorderRadius.circular(cores.vlRaioCartao),
          border: cores.usaNeon ? Border.all(color: cores.corCiano, width: cores.vlBordaNeon) : null,
          boxShadow: cores.usaNeon
              ? <BoxShadow>[BoxShadow(color: cores.corCiano.withValues(alpha: 0.35), blurRadius: 24.0)]
              : <BoxShadow>[BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 6.0))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              dsTextoTitulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.headlineMedium,
            ),
            if (dsSubtitulo != null) ...<Widget>[
              const SizedBox(
                height: 6.0,
              ),
              Text(
                dsSubtitulo!,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall,
              ),
            ],
            if (listaEstatistica.isNotEmpty) ...<Widget>[
              const SizedBox(
                height: 16.0,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 10.0,
                ),
                decoration: BoxDecoration(
                  color: cores.corSuperficieSecundaria,
                  borderRadius: BorderRadius.circular(14.0),
                  border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
                ),
                child: Column(children: listaEstatistica.map((item) => _montarEstatistica(context, item)).toList()),
              ),
            ],
            const SizedBox(
              height: 18.0,
            ),
            BotaoJogo(onTap: () => _acionarJogarNovamente(), dsRotulo: dsBotaoPrincipal, expandido: true),
            const SizedBox(
              height: 8.0,
            ),
            BotaoJogo(onTap: () => _acionarVoltar(), dsRotulo: 'Voltar', estilo: EstiloBotaoJogo.secundario, expandido: true),
          ],
        ),
      ),
    );
  }
}
