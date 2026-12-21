import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/persistencia/ajustes_repositorio.dart';

class AjustesEstado {
  final String dsModoTema;
  final bool vibrar;
  final bool som;

  const AjustesEstado({
    required this.dsModoTema,
    required this.vibrar,
    required this.som,
  });

  factory AjustesEstado.deDados(AjustesDados dados) {
    return AjustesEstado(
      dsModoTema: dados.dsModoTema,
      vibrar: dados.vibrar,
      som: dados.som,
    );
  }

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

  AjustesDados transformarEmDados() {
    return AjustesDados(
      dsModoTema: dsModoTema,
      vibrar: vibrar,
      som: som,
    );
  }

  AjustesEstado copyWith({
    String? dsModoTema,
    bool? vibrar,
    bool? som,
  }) {
    return AjustesEstado(
      dsModoTema: dsModoTema ?? this.dsModoTema,
      vibrar: vibrar ?? this.vibrar,
      som: som ?? this.som,
    );
  }
}

class AjustesNotifier extends Notifier<AjustesEstado> {
  Future<void> alterarModoTema(String dsModoTema) async {
    if (dsModoTema == state.dsModoTema) {
      return;
    }

    final AjustesEstado novoEstado = state.copyWith(dsModoTema: dsModoTema);
    state = novoEstado;

    await ref.read(ajustesRepositorioProvider).salvarAjustes(novoEstado.transformarEmDados());
  }

  Future<void> alternarVibracao() async {
    final AjustesEstado novoEstado = state.copyWith(vibrar: !state.vibrar);
    state = novoEstado;

    await ref.read(ajustesRepositorioProvider).salvarAjustes(novoEstado.transformarEmDados());
  }

  Future<void> alternarSom() async {
    final AjustesEstado novoEstado = state.copyWith(
      som: !state.som,
    );

    state = novoEstado;

    await ref.read(ajustesRepositorioProvider).salvarAjustes(novoEstado.transformarEmDados());
  }

  @override
  AjustesEstado build() {
    final AjustesRepositorio repositorio = ref.read(ajustesRepositorioProvider);

    return AjustesEstado.deDados(repositorio.lerAjustes());
  }
}

final NotifierProvider<AjustesNotifier, AjustesEstado> ajustesProvider = NotifierProvider<AjustesNotifier, AjustesEstado>(AjustesNotifier.new);
