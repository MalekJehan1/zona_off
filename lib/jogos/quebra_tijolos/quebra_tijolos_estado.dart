class QuebraTijolosEstado {
  final int nrFase;
  final int qtVida;
  final int qtTijoloRestante;
  final int vlPontuacao;
  final int vlRecorde;
  final bool bolaPresa;
  final bool pausado;
  final bool fimDeJogo;
  final bool novoRecorde;
  final String dsMensagem;

  const QuebraTijolosEstado({
    required this.nrFase,
    required this.qtVida,
    required this.qtTijoloRestante,
    required this.vlPontuacao,
    required this.vlRecorde,
    required this.bolaPresa,
    required this.pausado,
    required this.fimDeJogo,
    required this.novoRecorde,
    required this.dsMensagem,
  });

  QuebraTijolosEstado copyWith({
    int? nrFase,
    int? qtVida,
    int? qtTijoloRestante,
    int? vlPontuacao,
    int? vlRecorde,
    bool? bolaPresa,
    bool? pausado,
    bool? fimDeJogo,
    bool? novoRecorde,
    String? dsMensagem,
  }) {
    return QuebraTijolosEstado(
      nrFase: nrFase ?? this.nrFase,
      qtVida: qtVida ?? this.qtVida,
      qtTijoloRestante: qtTijoloRestante ?? this.qtTijoloRestante,
      vlPontuacao: vlPontuacao ?? this.vlPontuacao,
      vlRecorde: vlRecorde ?? this.vlRecorde,
      bolaPresa: bolaPresa ?? this.bolaPresa,
      pausado: pausado ?? this.pausado,
      fimDeJogo: fimDeJogo ?? this.fimDeJogo,
      novoRecorde: novoRecorde ?? this.novoRecorde,
      dsMensagem: dsMensagem ?? this.dsMensagem,
    );
  }
}
