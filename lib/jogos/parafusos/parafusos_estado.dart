import 'package:zona_off/jogos/parafusos/parafusos_regras.dart';

class RegistroHistoricoParafuso {
  final Set<int> conjuntoParafuso;
  final Set<int> conjuntoPlacaAtiva;

  const RegistroHistoricoParafuso({
    required this.conjuntoParafuso,
    required this.conjuntoPlacaAtiva,
  });
}

class ParafusosEstado {
  final int nrNivel;
  final int qtLinha;
  final int qtColuna;
  final List<PlacaParafuso> listaPlaca;
  final Set<int> conjuntoPlacaAtiva;
  final Set<int> conjuntoPlacaCaindo;
  final Set<int> conjuntoParafuso;
  final Set<int> conjuntoParafusoInicial;
  final int? indiceSelecionado;
  final List<RegistroHistoricoParafuso> listaHistorico;
  final int qtMovimento;
  final int qtPlacaTotal;
  final String dsMensagem;
  final bool resolvido;

  const ParafusosEstado({
    required this.nrNivel,
    required this.qtLinha,
    required this.qtColuna,
    required this.listaPlaca,
    required this.conjuntoPlacaAtiva,
    required this.conjuntoPlacaCaindo,
    required this.conjuntoParafuso,
    required this.conjuntoParafusoInicial,
    required this.indiceSelecionado,
    required this.listaHistorico,
    required this.qtMovimento,
    required this.qtPlacaTotal,
    required this.dsMensagem,
    required this.resolvido,
  });

  ParafusosEstado copyWith({
    int? nrNivel,
    int? qtLinha,
    int? qtColuna,
    List<PlacaParafuso>? listaPlaca,
    Set<int>? conjuntoPlacaAtiva,
    Set<int>? conjuntoPlacaCaindo,
    Set<int>? conjuntoParafuso,
    Set<int>? conjuntoParafusoInicial,
    int? indiceSelecionado,
    bool limparSelecao = false,
    List<RegistroHistoricoParafuso>? listaHistorico,
    int? qtMovimento,
    int? qtPlacaTotal,
    String? dsMensagem,
    bool? resolvido,
  }) {
    return ParafusosEstado(
      nrNivel: nrNivel ?? this.nrNivel,
      qtLinha: qtLinha ?? this.qtLinha,
      qtColuna: qtColuna ?? this.qtColuna,
      listaPlaca: listaPlaca ?? this.listaPlaca,
      conjuntoPlacaAtiva: conjuntoPlacaAtiva ?? this.conjuntoPlacaAtiva,
      conjuntoPlacaCaindo: conjuntoPlacaCaindo ?? this.conjuntoPlacaCaindo,
      conjuntoParafuso: conjuntoParafuso ?? this.conjuntoParafuso,
      conjuntoParafusoInicial: conjuntoParafusoInicial ?? this.conjuntoParafusoInicial,
      indiceSelecionado: limparSelecao ? null : (indiceSelecionado ?? this.indiceSelecionado),
      listaHistorico: listaHistorico ?? this.listaHistorico,
      qtMovimento: qtMovimento ?? this.qtMovimento,
      qtPlacaTotal: qtPlacaTotal ?? this.qtPlacaTotal,
      dsMensagem: dsMensagem ?? this.dsMensagem,
      resolvido: resolvido ?? this.resolvido,
    );
  }
}
