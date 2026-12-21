import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/persistencia/armazenamento_local.dart';
import 'package:zona_off/core/persistencia/chaves.dart';
import 'package:zona_off/core/persistencia/leitor_json.dart';

class AjustesDados {
  final String dsModoTema;
  final bool vibrar;

  const AjustesDados({required this.dsModoTema, required this.vibrar});

  static const AjustesDados padrao = AjustesDados(dsModoTema: 'sistema', vibrar: true);

  ThemeMode buscarModoTema() {
    switch (dsModoTema) {
      case 'claro':
        return ThemeMode.light;
      case 'escuro':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  AjustesDados copyWith({String? dsModoTema, bool? vibrar}) {
    return AjustesDados(
      dsModoTema: dsModoTema ?? this.dsModoTema,
      vibrar: vibrar ?? this.vibrar,
    );
  }
}

class AjustesRepositorio {
  final ArmazenamentoLocal _armazenamento;

  const AjustesRepositorio(this._armazenamento);

  AjustesDados lerAjustes() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.ajustes);
    final String dsModo = LeitorJson.lerString(mapa, 'ds_modo_tema', dsPadrao: AjustesDados.padrao.dsModoTema);
    final bool vibrar = LeitorJson.lerBool(mapa, 'vibrar', padrao: AjustesDados.padrao.vibrar);

    if (dsModo != 'sistema' && dsModo != 'claro' && dsModo != 'escuro') {
      return AjustesDados(
        dsModoTema: AjustesDados.padrao.dsModoTema,
        vibrar: vibrar,
      );
    }

    return AjustesDados(
      dsModoTema: dsModo,
      vibrar: vibrar,
    );
  }

  Future<void> salvarAjustes(AjustesDados ajustes) async {
    await _armazenamento.salvarJson(Chaves.ajustes, <String, dynamic>{'ds_modo_tema': ajustes.dsModoTema, 'vibrar': ajustes.vibrar});
  }
}

final Provider<AjustesRepositorio> ajustesRepositorioProvider = Provider<AjustesRepositorio>((Ref ref) {
  return AjustesRepositorio(ref.watch(armazenamentoLocalProvider));
});
