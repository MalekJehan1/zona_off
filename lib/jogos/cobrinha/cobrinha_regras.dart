import 'dart:math';

enum DirecaoCobrinha { cima, baixo, esquerda, direita }

class PosicaoCobrinha {
  final int nrLinha;
  final int nrColuna;

  const PosicaoCobrinha({required this.nrLinha, required this.nrColuna});

  @override
  bool operator ==(Object other) {
    return other is PosicaoCobrinha && other.nrLinha == nrLinha && other.nrColuna == nrColuna;
  }

  @override
  int get hashCode {
    return Object.hash(nrLinha, nrColuna);
  }
}

class ResultadoPassoCobrinha {
  final List<PosicaoCobrinha> listaCorpo;
  final DirecaoCobrinha direcaoAtual;
  final List<DirecaoCobrinha> listaFilaDirecao;
  final PosicaoCobrinha? posicaoComida;
  final int vlPontuacaoGanha;
  final bool comeuComida;
  final bool colidiu;
  final bool venceu;

  const ResultadoPassoCobrinha({
    required this.listaCorpo,
    required this.direcaoAtual,
    required this.listaFilaDirecao,
    required this.posicaoComida,
    required this.vlPontuacaoGanha,
    required this.comeuComida,
    required this.colidiu,
    required this.venceu,
  });
}

class CobrinhaRegras {
  const CobrinhaRegras._();

  static const int qtLado = 14;
  static const int qtTotalCelula = qtLado * qtLado;
  static const int vlPontosPorComida = 10;
  static const int _qtMaximoFila = 2;
  static const int _vlIntervaloInicialMs = 140;
  static const int _vlIntervaloMinimoMs = 85;
  static const int _vlReducaoPorComidaMs = 2;

  static List<PosicaoCobrinha> criarCorpoInicial() {
    return const <PosicaoCobrinha>[
      PosicaoCobrinha(
        nrLinha: 7,
        nrColuna: 7,
      ),
      PosicaoCobrinha(
        nrLinha: 7,
        nrColuna: 6,
      ),
      PosicaoCobrinha(
        nrLinha: 7,
        nrColuna: 5,
      ),
    ];
  }

  static bool _verificarDirecoesOpostas(DirecaoCobrinha origem, DirecaoCobrinha destino) {
    if (origem == DirecaoCobrinha.cima && destino == DirecaoCobrinha.baixo) {
      return true;
    }

    if (origem == DirecaoCobrinha.baixo && destino == DirecaoCobrinha.cima) {
      return true;
    }

    if (origem == DirecaoCobrinha.esquerda && destino == DirecaoCobrinha.direita) {
      return true;
    }

    return origem == DirecaoCobrinha.direita && destino == DirecaoCobrinha.esquerda;
  }

  static List<DirecaoCobrinha> enfileirarDirecao(DirecaoCobrinha direcaoAtual, List<DirecaoCobrinha> listaFilaAtual, DirecaoCobrinha novaDirecao) {
    if (listaFilaAtual.length >= _qtMaximoFila) {
      return listaFilaAtual;
    }

    final DirecaoCobrinha direcaoReferencia = listaFilaAtual.isEmpty ? direcaoAtual : listaFilaAtual.last;

    if (novaDirecao == direcaoReferencia || _verificarDirecoesOpostas(direcaoReferencia, novaDirecao)) {
      return listaFilaAtual;
    }

    final List<DirecaoCobrinha> listaNova = List<DirecaoCobrinha>.from(listaFilaAtual);

    listaNova.add(novaDirecao);

    return listaNova;
  }

  static PosicaoCobrinha? sortearPosicaoComida(List<PosicaoCobrinha> listaCorpo, {Random? gerador}) {
    final Set<PosicaoCobrinha> conjuntoCorpo = listaCorpo.toSet();
    final List<PosicaoCobrinha> listaLivre = <PosicaoCobrinha>[];

    for (int nrLinha = 0; nrLinha < qtLado; nrLinha++) {
      for (int nrColuna = 0; nrColuna < qtLado; nrColuna++) {
        final PosicaoCobrinha posicao = PosicaoCobrinha(nrLinha: nrLinha, nrColuna: nrColuna);

        if (!conjuntoCorpo.contains(posicao)) {
          listaLivre.add(posicao);
        }
      }
    }

    if (listaLivre.isEmpty) {
      return null;
    }

    final Random geradorEfetivo = gerador ?? Random();

    return listaLivre[geradorEfetivo.nextInt(listaLivre.length)];
  }

  static int calcularIntervaloMs(int qtComida) {
    final int vlReducao = qtComida * _vlReducaoPorComidaMs;
    final int vlIntervalo = _vlIntervaloInicialMs - vlReducao;

    if (vlIntervalo < _vlIntervaloMinimoMs) {
      return _vlIntervaloMinimoMs;
    }

    return vlIntervalo;
  }

  static PosicaoCobrinha _calcularProximaCabeca(PosicaoCobrinha cabeca, DirecaoCobrinha direcao) {
    switch (direcao) {
      case DirecaoCobrinha.cima:
        return PosicaoCobrinha(
          nrLinha: cabeca.nrLinha - 1,
          nrColuna: cabeca.nrColuna,
        );
      case DirecaoCobrinha.baixo:
        return PosicaoCobrinha(
          nrLinha: cabeca.nrLinha + 1,
          nrColuna: cabeca.nrColuna,
        );
      case DirecaoCobrinha.esquerda:
        return PosicaoCobrinha(
          nrLinha: cabeca.nrLinha,
          nrColuna: cabeca.nrColuna - 1,
        );
      case DirecaoCobrinha.direita:
        return PosicaoCobrinha(
          nrLinha: cabeca.nrLinha,
          nrColuna: cabeca.nrColuna + 1,
        );
    }
  }

  static bool _verificarForaDosLimites(PosicaoCobrinha posicao) {
    return posicao.nrLinha < 0 || posicao.nrLinha >= qtLado || posicao.nrColuna < 0 || posicao.nrColuna >= qtLado;
  }

  static ResultadoPassoCobrinha avancarPasso(
    List<PosicaoCobrinha> listaCorpo,
    DirecaoCobrinha direcaoAtual,
    List<DirecaoCobrinha> listaFilaDirecao,
    PosicaoCobrinha? posicaoComida, {
    Random? gerador,
  }) {
    final List<DirecaoCobrinha> listaFilaNova = List<DirecaoCobrinha>.from(listaFilaDirecao);
    final DirecaoCobrinha proximaDirecao = listaFilaNova.isEmpty ? direcaoAtual : listaFilaNova.removeAt(0);
    final PosicaoCobrinha novaCabeca = _calcularProximaCabeca(listaCorpo.first, proximaDirecao);

    if (_verificarForaDosLimites(novaCabeca)) {
      return ResultadoPassoCobrinha(
        listaCorpo: listaCorpo,
        direcaoAtual: proximaDirecao,
        listaFilaDirecao: listaFilaNova,
        posicaoComida: posicaoComida,
        vlPontuacaoGanha: 0,
        comeuComida: false,
        colidiu: true,
        venceu: false,
      );
    }

    final bool comeuComida = posicaoComida != null && novaCabeca == posicaoComida;
    final int qtLimiteColisao = comeuComida ? listaCorpo.length : listaCorpo.length - 1;

    // Permite ocupar a posição atual da cauda quando a cobra não cresce neste passo
    for (int indice = 0; indice < qtLimiteColisao; indice++) {
      if (listaCorpo[indice] == novaCabeca) {
        return ResultadoPassoCobrinha(
          listaCorpo: listaCorpo,
          direcaoAtual: proximaDirecao,
          listaFilaDirecao: listaFilaNova,
          posicaoComida: posicaoComida,
          vlPontuacaoGanha: 0,
          comeuComida: false,
          colidiu: true,
          venceu: false,
        );
      }
    }

    final List<PosicaoCobrinha> listaCorpoNova = <PosicaoCobrinha>[novaCabeca, ...listaCorpo];

    if (!comeuComida) {
      listaCorpoNova.removeLast();

      return ResultadoPassoCobrinha(
        listaCorpo: listaCorpoNova,
        direcaoAtual: proximaDirecao,
        listaFilaDirecao: listaFilaNova,
        posicaoComida: posicaoComida,
        vlPontuacaoGanha: 0,
        comeuComida: false,
        colidiu: false,
        venceu: false,
      );
    }

    final bool venceu = listaCorpoNova.length >= qtTotalCelula;
    final PosicaoCobrinha? proximaComida = venceu ? null : sortearPosicaoComida(listaCorpoNova, gerador: gerador);

    return ResultadoPassoCobrinha(
      listaCorpo: listaCorpoNova,
      direcaoAtual: proximaDirecao,
      listaFilaDirecao: listaFilaNova,
      posicaoComida: proximaComida,
      vlPontuacaoGanha: vlPontosPorComida,
      comeuComida: true,
      colidiu: false,
      venceu: venceu,
    );
  }
}
