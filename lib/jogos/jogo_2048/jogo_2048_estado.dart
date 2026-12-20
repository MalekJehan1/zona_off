class Jogo2048Estado {
  final List<int> listaPeca;
  final int vlPontuacao;
  final int vlRecorde;
  final int vlMaiorPeca;
  final bool venceu;
  final bool continuandoAposVitoria;
  final bool fimDeJogo;
  final bool dialogoVitoriaPendente;

  const Jogo2048Estado({
    required this.listaPeca,
    required this.vlPontuacao,
    required this.vlRecorde,
    required this.vlMaiorPeca,
    required this.venceu,
    required this.continuandoAposVitoria,
    required this.fimDeJogo,
    required this.dialogoVitoriaPendente,
  });

  Jogo2048Estado copyWith({
    List<int>? listaPeca,
    int? vlPontuacao,
    int? vlRecorde,
    int? vlMaiorPeca,
    bool? venceu,
    bool? continuandoAposVitoria,
    bool? fimDeJogo,
    bool? dialogoVitoriaPendente,
  }) {
    return Jogo2048Estado(
      listaPeca: listaPeca ?? this.listaPeca,
      vlPontuacao: vlPontuacao ?? this.vlPontuacao,
      vlRecorde: vlRecorde ?? this.vlRecorde,
      vlMaiorPeca: vlMaiorPeca ?? this.vlMaiorPeca,
      venceu: venceu ?? this.venceu,
      continuandoAposVitoria: continuandoAposVitoria ?? this.continuandoAposVitoria,
      fimDeJogo: fimDeJogo ?? this.fimDeJogo,
      dialogoVitoriaPendente: dialogoVitoriaPendente ?? this.dialogoVitoriaPendente,
    );
  }
}
