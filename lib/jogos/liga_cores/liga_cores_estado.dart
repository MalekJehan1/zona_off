class LigaCoresEstado {
  final int nrNivel;
  final int qtLado;
  final Map<int, int> mapaPonta;
  final Map<int, List<int>> mapaCaminho;
  final int? cdCorDesenhando;
  final int qtParLigado;
  final int qtTotalPar;
  final int vlPercentualPreenchido;
  final bool todosLigados;
  final bool resolvido;

  const LigaCoresEstado({
    required this.nrNivel,
    required this.qtLado,
    required this.mapaPonta,
    required this.mapaCaminho,
    required this.cdCorDesenhando,
    required this.qtParLigado,
    required this.qtTotalPar,
    required this.vlPercentualPreenchido,
    required this.todosLigados,
    required this.resolvido,
  });

  LigaCoresEstado copyWith({
    int? nrNivel,
    int? qtLado,
    Map<int, int>? mapaPonta,
    Map<int, List<int>>? mapaCaminho,
    int? cdCorDesenhando,
    bool limparDesenho = false,
    int? qtParLigado,
    int? qtTotalPar,
    int? vlPercentualPreenchido,
    bool? todosLigados,
    bool? resolvido,
  }) {
    return LigaCoresEstado(
      nrNivel: nrNivel ?? this.nrNivel,
      qtLado: qtLado ?? this.qtLado,
      mapaPonta: mapaPonta ?? this.mapaPonta,
      mapaCaminho: mapaCaminho ?? this.mapaCaminho,
      cdCorDesenhando: limparDesenho ? null : (cdCorDesenhando ?? this.cdCorDesenhando),
      qtParLigado: qtParLigado ?? this.qtParLigado,
      qtTotalPar: qtTotalPar ?? this.qtTotalPar,
      vlPercentualPreenchido: vlPercentualPreenchido ?? this.vlPercentualPreenchido,
      todosLigados: todosLigados ?? this.todosLigados,
      resolvido: resolvido ?? this.resolvido,
    );
  }
}
