class TubosDeCorEstado {
  final int nrNivel;
  final List<List<int>> listaTubo;
  final List<List<int>> listaTuboInicial;
  final int? indiceSelecionado;
  final List<List<List<int>>> listaHistorico;
  final int qtMovimento;
  final bool resolvido;
  final bool travado;

  const TubosDeCorEstado({
    required this.nrNivel,
    required this.listaTubo,
    required this.listaTuboInicial,
    required this.indiceSelecionado,
    required this.listaHistorico,
    required this.qtMovimento,
    required this.resolvido,
    required this.travado,
  });

  TubosDeCorEstado copyWith({
    int? nrNivel,
    List<List<int>>? listaTubo,
    List<List<int>>? listaTuboInicial,
    int? indiceSelecionado,
    bool limparSelecao = false,
    List<List<List<int>>>? listaHistorico,
    int? qtMovimento,
    bool? resolvido,
    bool? travado,
  }) {
    return TubosDeCorEstado(
      nrNivel: nrNivel ?? this.nrNivel,
      listaTubo: listaTubo ?? this.listaTubo,
      listaTuboInicial: listaTuboInicial ?? this.listaTuboInicial,
      indiceSelecionado: limparSelecao ? null : (indiceSelecionado ?? this.indiceSelecionado),
      listaHistorico: listaHistorico ?? this.listaHistorico,
      qtMovimento: qtMovimento ?? this.qtMovimento,
      resolvido: resolvido ?? this.resolvido,
      travado: travado ?? this.travado,
    );
  }
}
