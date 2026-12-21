import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/cobrinha/cobrinha_regras.dart';

class ControleDirecionalWidget extends StatelessWidget {
  final ValueChanged<DirecaoCobrinha> onMudarDirecao;

  const ControleDirecionalWidget({super.key, required this.onMudarDirecao});

  void _acionarDirecao(DirecaoCobrinha direcao) {
    onMudarDirecao(direcao);
  }

  Widget _montarBotao(BuildContext context, DirecaoCobrinha direcao, IconData icone) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return GestureDetector(
      onTap: () => _acionarDirecao(direcao),
      child: Container(
        width: 58.0,
        height: 48.0,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cores.corSuperficie,
          borderRadius: BorderRadius.circular(14.0),
          border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.2) : null,
          boxShadow: cores.usaNeon
              ? <BoxShadow>[BoxShadow(color: cores.corCiano.withValues(alpha: 0.16), blurRadius: 8.0)]
              : <BoxShadow>[BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 4.0))],
        ),
        child: Icon(
          icone,
          size: 28.0,
          color: cores.corDestaqueTexto,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _montarBotao(context, DirecaoCobrinha.cima, Icons.keyboard_arrow_up_rounded),
        const SizedBox(
          height: 8.0,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _montarBotao(context, DirecaoCobrinha.esquerda, Icons.keyboard_arrow_left_rounded),
            const SizedBox(
              width: 8.0,
            ),
            _montarBotao(context, DirecaoCobrinha.baixo, Icons.keyboard_arrow_down_rounded),
            const SizedBox(
              width: 8.0,
            ),
            _montarBotao(context, DirecaoCobrinha.direita, Icons.keyboard_arrow_right_rounded),
          ],
        ),
      ],
    );
  }
}
