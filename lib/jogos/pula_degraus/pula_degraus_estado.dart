class PulaDegrausEstado {
  final int vlPontuacao;
  final int vlRecorde;
  final bool pausado;
  final bool fimDeJogo;
  final bool novoRecorde;
  final String dsMensagem;

  const PulaDegrausEstado({
    required this.vlPontuacao,
    required this.vlRecorde,
    required this.pausado,
    required this.fimDeJogo,
    required this.novoRecorde,
    required this.dsMensagem,
  });

  PulaDegrausEstado copyWith({
    int? vlPontuacao,
    int? vlRecorde,
    bool? pausado,
    bool? fimDeJogo,
    bool? novoRecorde,
    String? dsMensagem,
  }) {
    return PulaDegrausEstado(
      vlPontuacao: vlPontuacao ?? this.vlPontuacao,
      vlRecorde: vlRecorde ?? this.vlRecorde,
      pausado: pausado ?? this.pausado,
      fimDeJogo: fimDeJogo ?? this.fimDeJogo,
      novoRecorde: novoRecorde ?? this.novoRecorde,
      dsMensagem: dsMensagem ?? this.dsMensagem,
    );
  }
}
