import 'package:zona_off/jogos/jogo_da_velha/jogo_da_velha_regras.dart';

class JogoDaVelhaEstado {
  final ModoJogoDaVelha modo;
  final List<String> listaCasa;
  final String dsTurnoAtual;
  final String? dsResultado;
  final int qtVitoria;
  final int qtDerrota;
  final int qtEmpate;

  const JogoDaVelhaEstado({
    required this.modo,
    required this.listaCasa,
    required this.dsTurnoAtual,
    required this.dsResultado,
    required this.qtVitoria,
    required this.qtDerrota,
    required this.qtEmpate,
  });

  JogoDaVelhaEstado copyWith({
    ModoJogoDaVelha? modo,
    List<String>? listaCasa,
    String? dsTurnoAtual,
    String? dsResultado,
    int? qtVitoria,
    int? qtDerrota,
    int? qtEmpate,
    bool limparResultado = false,
  }) {
    return JogoDaVelhaEstado(
      modo: modo ?? this.modo,
      listaCasa: listaCasa ?? this.listaCasa,
      dsTurnoAtual: dsTurnoAtual ?? this.dsTurnoAtual,
      dsResultado: limparResultado ? null : (dsResultado ?? this.dsResultado),
      qtVitoria: qtVitoria ?? this.qtVitoria,
      qtDerrota: qtDerrota ?? this.qtDerrota,
      qtEmpate: qtEmpate ?? this.qtEmpate,
    );
  }
}
