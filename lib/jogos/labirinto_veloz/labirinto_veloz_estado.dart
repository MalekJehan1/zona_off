import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_regras.dart';

class LabirintoVelozEstado {
  final int nrNivel;
  final int qtLado;
  final List<int> listaParede;
  final PosicaoLabirinto posicaoAtual;
  final PosicaoLabirinto posicaoSaida;
  final List<int> listaIndiceVisitado;
  final int qtSegundoLimite;
  final int qtSegundoRestante;
  final int qtPasso;
  final bool pausada;
  final bool venceu;
  final bool tempoEsgotado;

  const LabirintoVelozEstado({
    required this.nrNivel,
    required this.qtLado,
    required this.listaParede,
    required this.posicaoAtual,
    required this.posicaoSaida,
    required this.listaIndiceVisitado,
    required this.qtSegundoLimite,
    required this.qtSegundoRestante,
    required this.qtPasso,
    required this.pausada,
    required this.venceu,
    required this.tempoEsgotado,
  });

  LabirintoVelozEstado copyWith({
    int? nrNivel,
    int? qtLado,
    List<int>? listaParede,
    PosicaoLabirinto? posicaoAtual,
    PosicaoLabirinto? posicaoSaida,
    List<int>? listaIndiceVisitado,
    int? qtSegundoLimite,
    int? qtSegundoRestante,
    int? qtPasso,
    bool? pausada,
    bool? venceu,
    bool? tempoEsgotado,
  }) {
    return LabirintoVelozEstado(
      nrNivel: nrNivel ?? this.nrNivel,
      qtLado: qtLado ?? this.qtLado,
      listaParede: listaParede ?? this.listaParede,
      posicaoAtual: posicaoAtual ?? this.posicaoAtual,
      posicaoSaida: posicaoSaida ?? this.posicaoSaida,
      listaIndiceVisitado: listaIndiceVisitado ?? this.listaIndiceVisitado,
      qtSegundoLimite: qtSegundoLimite ?? this.qtSegundoLimite,
      qtSegundoRestante: qtSegundoRestante ?? this.qtSegundoRestante,
      qtPasso: qtPasso ?? this.qtPasso,
      pausada: pausada ?? this.pausada,
      venceu: venceu ?? this.venceu,
      tempoEsgotado: tempoEsgotado ?? this.tempoEsgotado,
    );
  }
}
