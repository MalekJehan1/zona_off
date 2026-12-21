import 'package:flutter/material.dart';
import 'package:zona_off/core/componentes/controle_direcional.dart';
import 'package:zona_off/jogos/cobrinha/cobrinha_regras.dart';

class ControleDirecionalWidget extends StatelessWidget {
  final ValueChanged<DirecaoCobrinha> onMudarDirecao;

  const ControleDirecionalWidget({
    super.key,
    required this.onMudarDirecao,
  });

  void _acionarDirecao(DirecaoControle direcao) {
    switch (direcao) {
      case DirecaoControle.cima:
        onMudarDirecao(DirecaoCobrinha.cima);
      case DirecaoControle.baixo:
        onMudarDirecao(DirecaoCobrinha.baixo);
      case DirecaoControle.esquerda:
        onMudarDirecao(DirecaoCobrinha.esquerda);
      case DirecaoControle.direita:
        onMudarDirecao(DirecaoCobrinha.direita);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ControleDirecional(
      onMudarDirecao: (DirecaoControle direcao) => _acionarDirecao(direcao),
    );
  }
}
