import 'package:zona_off/jogos/cobrinha/cobrinha_regras.dart';

class CobrinhaEstado {
  final List<PosicaoCobrinha> listaCorpo;
  final DirecaoCobrinha direcaoAtual;
  final List<DirecaoCobrinha> listaFilaDirecao;
  final PosicaoCobrinha? posicaoComida;
  final int vlPontuacao;
  final int vlRecorde;
  final int qtComida;
  final bool emExecucao;
  final bool pausada;
  final bool fimDeJogo;
  final bool venceu;
  final bool novoRecorde;

  const CobrinhaEstado({
    required this.listaCorpo,
    required this.direcaoAtual,
    required this.listaFilaDirecao,
    required this.posicaoComida,
    required this.vlPontuacao,
    required this.vlRecorde,
    required this.qtComida,
    required this.emExecucao,
    required this.pausada,
    required this.fimDeJogo,
    required this.venceu,
    required this.novoRecorde,
  });

  CobrinhaEstado copyWith({
    List<PosicaoCobrinha>? listaCorpo,
    DirecaoCobrinha? direcaoAtual,
    List<DirecaoCobrinha>? listaFilaDirecao,
    PosicaoCobrinha? posicaoComida,
    bool limparComida = false,
    int? vlPontuacao,
    int? vlRecorde,
    int? qtComida,
    bool? emExecucao,
    bool? pausada,
    bool? fimDeJogo,
    bool? venceu,
    bool? novoRecorde,
  }) {
    return CobrinhaEstado(
      listaCorpo: listaCorpo ?? this.listaCorpo,
      direcaoAtual: direcaoAtual ?? this.direcaoAtual,
      listaFilaDirecao: listaFilaDirecao ?? this.listaFilaDirecao,
      posicaoComida: limparComida ? null : (posicaoComida ?? this.posicaoComida),
      vlPontuacao: vlPontuacao ?? this.vlPontuacao,
      vlRecorde: vlRecorde ?? this.vlRecorde,
      qtComida: qtComida ?? this.qtComida,
      emExecucao: emExecucao ?? this.emExecucao,
      pausada: pausada ?? this.pausada,
      fimDeJogo: fimDeJogo ?? this.fimDeJogo,
      venceu: venceu ?? this.venceu,
      novoRecorde: novoRecorde ?? this.novoRecorde,
    );
  }
}
