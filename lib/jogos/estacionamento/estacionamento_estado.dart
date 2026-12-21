import 'package:zona_off/jogos/estacionamento/estacionamento_regras.dart';

class EstacionamentoEstado {
  final int nrNivel;
  final List<VeiculoEstacionamento> listaVeiculo;
  final List<VeiculoEstacionamento> listaVeiculoInicial;
  final List<List<VeiculoEstacionamento>> listaHistorico;
  final int qtMovimento;
  final int qtMeta;
  final bool resolvido;
  final bool saindo;

  const EstacionamentoEstado({
    required this.nrNivel,
    required this.listaVeiculo,
    required this.listaVeiculoInicial,
    required this.listaHistorico,
    required this.qtMovimento,
    required this.qtMeta,
    required this.resolvido,
    required this.saindo,
  });

  EstacionamentoEstado copyWith({
    int? nrNivel,
    List<VeiculoEstacionamento>? listaVeiculo,
    List<VeiculoEstacionamento>? listaVeiculoInicial,
    List<List<VeiculoEstacionamento>>? listaHistorico,
    int? qtMovimento,
    int? qtMeta,
    bool? resolvido,
    bool? saindo,
  }) {
    return EstacionamentoEstado(
      nrNivel: nrNivel ?? this.nrNivel,
      listaVeiculo: listaVeiculo ?? this.listaVeiculo,
      listaVeiculoInicial: listaVeiculoInicial ?? this.listaVeiculoInicial,
      listaHistorico: listaHistorico ?? this.listaHistorico,
      qtMovimento: qtMovimento ?? this.qtMovimento,
      qtMeta: qtMeta ?? this.qtMeta,
      resolvido: resolvido ?? this.resolvido,
      saindo: saindo ?? this.saindo,
    );
  }
}
