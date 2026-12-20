import 'package:zona_off/core/persistencia/recorde_repositorio.dart';

class DeslizaNumerosEstado {
  final int qtLado;
  final List<int> listaPeca;
  final int qtMovimento;
  final int qtSegundo;
  final bool iniciado;
  final bool resolvido;
  final bool novoRecorde;
  final RecordeDesliza? recordeAtual;

  const DeslizaNumerosEstado({
    required this.qtLado,
    required this.listaPeca,
    required this.qtMovimento,
    required this.qtSegundo,
    required this.iniciado,
    required this.resolvido,
    required this.novoRecorde,
    required this.recordeAtual,
  });

  DeslizaNumerosEstado copyWith({
    int? qtLado,
    List<int>? listaPeca,
    int? qtMovimento,
    int? qtSegundo,
    bool? iniciado,
    bool? resolvido,
    bool? novoRecorde,
    RecordeDesliza? recordeAtual,
  }) {
    return DeslizaNumerosEstado(
      qtLado: qtLado ?? this.qtLado,
      listaPeca: listaPeca ?? this.listaPeca,
      qtMovimento: qtMovimento ?? this.qtMovimento,
      qtSegundo: qtSegundo ?? this.qtSegundo,
      iniciado: iniciado ?? this.iniciado,
      resolvido: resolvido ?? this.resolvido,
      novoRecorde: novoRecorde ?? this.novoRecorde,
      recordeAtual: recordeAtual ?? this.recordeAtual,
    );
  }
}
