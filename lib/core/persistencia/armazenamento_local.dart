import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zona_off/core/persistencia/chaves.dart';
import 'package:zona_off/core/persistencia/leitor_json.dart';

class ArmazenamentoLocal {
  final SharedPreferencesWithCache? _preferencias;
  final Map<String, String>? _emMemoria;

  const ArmazenamentoLocal._(SharedPreferencesWithCache preferencias) : _preferencias = preferencias, _emMemoria = null;

  const ArmazenamentoLocal._emMemoria(Map<String, String> emMemoria) : _preferencias = null, _emMemoria = emMemoria;

  static Future<ArmazenamentoLocal> criar() async {
    final SharedPreferencesWithCache preferencias = await SharedPreferencesWithCache.create(
      cacheOptions: SharedPreferencesWithCacheOptions(allowList: Chaves.listarTodasPermitidas()),
    );

    final ArmazenamentoLocal armazenamento = ArmazenamentoLocal._(preferencias);

    await armazenamento._inicializarVersaoDados();
    return armazenamento;
  }

  static Future<ArmazenamentoLocal> criarEmMemoria([Map<String, String>? iniciais]) async {
    final Map<String, String> copia = Map<String, String>.from(iniciais ?? const <String, String>{});
    final ArmazenamentoLocal armazenamento = ArmazenamentoLocal._emMemoria(copia);

    await armazenamento._inicializarVersaoDados();
    return armazenamento;
  }

  Future<void> _inicializarVersaoDados() async {
    final String? dsAtual = lerTexto(Chaves.versaoDados);

    if (dsAtual != null) {
      return;
    }

    await salvarTexto(Chaves.versaoDados, jsonEncode(Chaves.versaoAtual));
  }

  Map<String, dynamic> lerJson(String dsChave) {
    final String? dsBruto = lerTexto(dsChave);

    return LeitorJson.lerMapa(dsBruto);
  }

  Future<void> salvarJson(String dsChave, Map<String, dynamic> mapa) async {
    await salvarTexto(dsChave, jsonEncode(mapa));
  }

  String? lerTexto(String dsChave) {
    final Map<String, String>? emMemoria = _emMemoria;

    if (emMemoria != null) {
      return emMemoria[dsChave];
    }

    return _preferencias?.getString(dsChave);
  }

  Future<void> salvarTexto(String dsChave, String dsValor) async {
    final Map<String, String>? emMemoria = _emMemoria;

    if (emMemoria != null) {
      emMemoria[dsChave] = dsValor;
      return;
    }

    await _preferencias?.setString(dsChave, dsValor);
  }

  Future<void> apagar(String dsChave) async {
    final Map<String, String>? emMemoria = _emMemoria;

    if (emMemoria != null) {
      emMemoria.remove(dsChave);
      return;
    }

    await _preferencias?.remove(dsChave);
  }
}

final Provider<ArmazenamentoLocal> armazenamentoLocalProvider = Provider<ArmazenamentoLocal>((Ref ref) {
  throw UnimplementedError('armazenamentoLocalProvider precisa ser inicializado no main.dart');
});
