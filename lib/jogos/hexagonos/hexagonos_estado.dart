import 'package:zona_off/jogos/hexagonos/hexagonos_regras.dart';

class HexagonosEstado {
  final List<int> listaCelula;
  final List<PecaHexagono?> listaPeca;
  final Set<int> listaIndiceLimpando;
  final int? indiceSelecionado;
  final int vlPontuacao;
  final int vlRecorde;
  final String dsMensagem;
  final bool animandoSaida;
  final bool fimDeJogo;
  final bool novoRecorde;

  const HexagonosEstado({
    required this.listaCelula,
    required this.listaPeca,
    required this.listaIndiceLimpando,
    required this.indiceSelecionado,
    required this.vlPontuacao,
    required this.vlRecorde,
    required this.dsMensagem,
    required this.animandoSaida,
    required this.fimDeJogo,
    required this.novoRecorde,
  });

  HexagonosEstado copyWith({
    List<int>? listaCelula,
    List<PecaHexagono?>? listaPeca,
    Set<int>? listaIndiceLimpando,
    int? indiceSelecionado,
    bool limparSelecao = false,
    int? vlPontuacao,
    int? vlRecorde,
    String? dsMensagem,
    bool? animandoSaida,
    bool? fimDeJogo,
    bool? novoRecorde,
  }) {
    return HexagonosEstado(
      listaCelula: listaCelula ?? this.listaCelula,
      listaPeca: listaPeca ?? this.listaPeca,
      listaIndiceLimpando: listaIndiceLimpando ?? this.listaIndiceLimpando,
      indiceSelecionado: limparSelecao ? null : (indiceSelecionado ?? this.indiceSelecionado),
      vlPontuacao: vlPontuacao ?? this.vlPontuacao,
      vlRecorde: vlRecorde ?? this.vlRecorde,
      dsMensagem: dsMensagem ?? this.dsMensagem,
      animandoSaida: animandoSaida ?? this.animandoSaida,
      fimDeJogo: fimDeJogo ?? this.fimDeJogo,
      novoRecorde: novoRecorde ?? this.novoRecorde,
    );
  }
}
