import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/ajustes/ajustes_notifier.dart';

class Vibracao {
  final bool Function() _verificarAtivo;

  const Vibracao(this._verificarAtivo);

  void vibrarLeve() {
    if (!_verificarAtivo()) {
      return;
    }

    HapticFeedback.selectionClick();
  }

  void vibrarSucesso() {
    if (!_verificarAtivo()) {
      return;
    }

    HapticFeedback.mediumImpact();
  }
}

final Provider<Vibracao> vibracaoProvider = Provider<Vibracao>((Ref ref) {
  bool verificarAtivo() {
    return ref.read(ajustesProvider).vibrar;
  }

  return Vibracao(verificarAtivo);
});
