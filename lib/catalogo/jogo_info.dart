import 'package:flutter/material.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

enum CategoriaJogo { todos, logica, numeros, classicos, acao }

extension CategoriaJogoRotulo on CategoriaJogo {
  String get dsRotulo {
    switch (this) {
      case CategoriaJogo.todos:
        return 'Todos';
      case CategoriaJogo.logica:
        return 'Lógica';
      case CategoriaJogo.numeros:
        return 'Números';
      case CategoriaJogo.classicos:
        return 'Clássicos';
      case CategoriaJogo.acao:
        return 'Ação';
    }
  }
}

class JogoInfo {
  final String idJogo;
  final String nmJogo;
  final String dsResumo;
  final String dsEmoji;
  final CategoriaJogo categoria;
  final bool disponivel;
  final WidgetBuilder? construtorPagina;
  final WidgetBuilder construtorMiniatura;
  final List<Color> Function(CoresJogo cores) buscarCoresCartao;
  final String Function(RecordeRepositorio repositorio) formatarRecorde;
  final String? dsChavePartida;

  const JogoInfo({
    required this.idJogo,
    required this.nmJogo,
    required this.dsResumo,
    required this.dsEmoji,
    required this.categoria,
    required this.disponivel,
    required this.construtorMiniatura,
    required this.buscarCoresCartao,
    required this.formatarRecorde,
    this.construtorPagina,
    this.dsChavePartida,
  });
}
