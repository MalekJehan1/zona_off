import 'dart:math';

class PosicaoBloco {
  final int nrLinha;
  final int nrColuna;

  const PosicaoBloco({required this.nrLinha, required this.nrColuna});
}

class PecaBloco {
  final List<PosicaoBloco> listaPosicao;
  final int cdCor;
  final int qtAltura;
  final int qtLargura;

  const PecaBloco({required this.listaPosicao, required this.cdCor, required this.qtAltura, required this.qtLargura});
}

class ResultadoEncaixeBlocos {
  final List<int> listaCelulaComPeca;
  final List<int> listaCelula;
  final Set<int> listaIndiceLimpo;
  final int vlPontuacaoGanha;
  final int qtLinhaLimpa;

  const ResultadoEncaixeBlocos({
    required this.listaCelulaComPeca,
    required this.listaCelula,
    required this.listaIndiceLimpo,
    required this.vlPontuacaoGanha,
    required this.qtLinhaLimpa,
  });
}

class BlocosRegras {
  const BlocosRegras._();

  static const int qtLado = 8;
  static const int qtTotalCelula = qtLado * qtLado;
  static const int qtPecaBandeja = 3;
  static const int qtCor = 6;
  static const int _qtCelulaQuadradoGrande = 9;

  static const List<List<PosicaoBloco>> listaFormato = <List<PosicaoBloco>>[
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 1,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 0,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 2,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 2,
        nrColuna: 0,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 2,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 3,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 2,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 3,
        nrColuna: 0,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 1,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 2,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 2,
      ),
      PosicaoBloco(
        nrLinha: 2,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 2,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 2,
        nrColuna: 2,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 1,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 1,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 2,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 2,
        nrColuna: 1,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 2,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 1,
      ),
    ],
    <PosicaoBloco>[
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 0,
      ),
      PosicaoBloco(
        nrLinha: 0,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 1,
      ),
      PosicaoBloco(
        nrLinha: 1,
        nrColuna: 2,
      ),
    ],
  ];

  static List<int> criarTabuleiroVazio() {
    return List<int>.filled(qtTotalCelula, -1);
  }

  static PecaBloco criarPeca(List<PosicaoBloco> listaPosicao, int cdCor) {
    int nrMaiorLinha = 0;
    int nrMaiorColuna = 0;

    for (final PosicaoBloco posicao in listaPosicao) {
      if (posicao.nrLinha > nrMaiorLinha) {
        nrMaiorLinha = posicao.nrLinha;
      }

      if (posicao.nrColuna > nrMaiorColuna) {
        nrMaiorColuna = posicao.nrColuna;
      }
    }

    return PecaBloco(
      listaPosicao: listaPosicao,
      cdCor: cdCor,
      qtAltura: nrMaiorLinha + 1,
      qtLargura: nrMaiorColuna + 1,
    );
  }

  static List<PecaBloco?> sortearBandeja({Random? aleatorio}) {
    final Random gerador = aleatorio ?? Random();
    final List<PecaBloco?> listaPeca = <PecaBloco?>[];
    bool possuiQuadradoGrande = false;

    for (int indice = 0; indice < qtPecaBandeja; indice++) {
      List<PosicaoBloco> listaEscolhida = listaFormato[gerador.nextInt(listaFormato.length)];

      // Evita mais de um quadrado 3x3 na mesma rodada para reduzir travamentos injustos
      while (possuiQuadradoGrande && listaEscolhida.length == _qtCelulaQuadradoGrande) {
        listaEscolhida = listaFormato[gerador.nextInt(listaFormato.length)];
      }

      if (listaEscolhida.length == _qtCelulaQuadradoGrande) {
        possuiQuadradoGrande = true;
      }

      final int cdCor = gerador.nextInt(qtCor);

      listaPeca.add(criarPeca(listaEscolhida, cdCor));
    }

    return listaPeca;
  }

  static bool verificarPecaCabe(List<int> listaCelula, PecaBloco peca, int nrLinhaOrigem, int nrColunaOrigem) {
    if (listaCelula.length != qtTotalCelula) {
      return false;
    }

    for (final PosicaoBloco deslocamento in peca.listaPosicao) {
      final int nrLinha = nrLinhaOrigem + deslocamento.nrLinha;
      final int nrColuna = nrColunaOrigem + deslocamento.nrColuna;

      if (nrLinha < 0 || nrLinha >= qtLado || nrColuna < 0 || nrColuna >= qtLado) {
        return false;
      }

      final int indice = nrLinha * qtLado + nrColuna;

      if (listaCelula[indice] != -1) {
        return false;
      }
    }

    return true;
  }

  static Set<int> calcularIndicesPrevia(List<int> listaCelula, PecaBloco peca, int nrLinhaOrigem, int nrColunaOrigem) {
    if (!verificarPecaCabe(listaCelula, peca, nrLinhaOrigem, nrColunaOrigem)) {
      return <int>{};
    }

    final Set<int> listaIndice = <int>{};

    for (final PosicaoBloco deslocamento in peca.listaPosicao) {
      final int nrLinha = nrLinhaOrigem + deslocamento.nrLinha;
      final int nrColuna = nrColunaOrigem + deslocamento.nrColuna;

      listaIndice.add(nrLinha * qtLado + nrColuna);
    }

    return listaIndice;
  }

  static PosicaoBloco? buscarMelhorOrigemEncaixe(List<int> listaCelula, PecaBloco peca, int nrLinhaAlvo, int nrColunaAlvo) {
    final int nrLinhaCentral = (nrLinhaAlvo - (peca.qtAltura - 1) ~/ 2).clamp(0, qtLado - peca.qtAltura);
    final int nrColunaCentral = (nrColunaAlvo - (peca.qtLargura - 1) ~/ 2).clamp(0, qtLado - peca.qtLargura);

    if (verificarPecaCabe(listaCelula, peca, nrLinhaCentral, nrColunaCentral)) {
      return PosicaoBloco(
        nrLinha: nrLinhaCentral,
        nrColuna: nrColunaCentral,
      );
    }

    if (verificarPecaCabe(listaCelula, peca, nrLinhaAlvo, nrColunaAlvo)) {
      return PosicaoBloco(
        nrLinha: nrLinhaAlvo,
        nrColuna: nrColunaAlvo,
      );
    }

    PosicaoBloco? melhorOrigem;
    int vlMenorDistancia = qtTotalCelula;

    for (final PosicaoBloco deslocamento in peca.listaPosicao) {
      final int nrLinhaOrigem = nrLinhaAlvo - deslocamento.nrLinha;
      final int nrColunaOrigem = nrColunaAlvo - deslocamento.nrColuna;

      if (!verificarPecaCabe(listaCelula, peca, nrLinhaOrigem, nrColunaOrigem)) {
        continue;
      }

      final int vlDistancia = (nrLinhaOrigem - nrLinhaCentral).abs() + (nrColunaOrigem - nrColunaCentral).abs();

      if (vlDistancia < vlMenorDistancia) {
        vlMenorDistancia = vlDistancia;
        melhorOrigem = PosicaoBloco(nrLinha: nrLinhaOrigem, nrColuna: nrColunaOrigem);
      }
    }

    return melhorOrigem;
  }

  static PosicaoBloco? calcularOrigemPorCentro(List<int> listaCelula, PecaBloco peca, double vlCentroX, double vlCentroY, double vlTamanhoCelula) {
    if (vlTamanhoCelula <= 0.0) {
      return null;
    }

    final double vlTopoEsquerdaX = vlCentroX - (peca.qtLargura * vlTamanhoCelula * 0.5);
    final double vlTopoEsquerdaY = vlCentroY - (peca.qtAltura * vlTamanhoCelula * 0.5);
    final int nrColunaBruta = (vlTopoEsquerdaX / vlTamanhoCelula).round();
    final int nrLinhaBruta = (vlTopoEsquerdaY / vlTamanhoCelula).round();
    final int nrLinhaMaxima = qtLado - peca.qtAltura;
    final int nrColunaMaxima = qtLado - peca.qtLargura;

    if (nrLinhaBruta < -1 || nrLinhaBruta > nrLinhaMaxima + 1 || nrColunaBruta < -1 || nrColunaBruta > nrColunaMaxima + 1) {
      return null;
    }

    final int nrLinhaOrigem = nrLinhaBruta.clamp(0, nrLinhaMaxima);
    final int nrColunaOrigem = nrColunaBruta.clamp(0, nrColunaMaxima);

    if (!verificarPecaCabe(listaCelula, peca, nrLinhaOrigem, nrColunaOrigem)) {
      return null;
    }

    return PosicaoBloco(
      nrLinha: nrLinhaOrigem,
      nrColuna: nrColunaOrigem,
    );
  }

  static _ResultadoFaixasLimpas _encontrarFaixasLimpas(List<int> listaCelula) {
    final Set<int> listaIndiceLimpo = <int>{};
    int qtLinhaLimpa = 0;

    for (int nrFaixa = 0; nrFaixa < qtLado; nrFaixa++) {
      final bool linhaCompleta = _verificarLinhaCompleta(listaCelula, nrFaixa);
      final bool colunaCompleta = _verificarColunaCompleta(listaCelula, nrFaixa);

      if (linhaCompleta) {
        qtLinhaLimpa++;

        for (int nrColuna = 0; nrColuna < qtLado; nrColuna++) {
          listaIndiceLimpo.add(nrFaixa * qtLado + nrColuna);
        }
      }

      if (colunaCompleta) {
        qtLinhaLimpa++;

        for (int nrLinha = 0; nrLinha < qtLado; nrLinha++) {
          listaIndiceLimpo.add(nrLinha * qtLado + nrFaixa);
        }
      }
    }

    return _ResultadoFaixasLimpas(listaIndiceLimpo: listaIndiceLimpo, qtLinhaLimpa: qtLinhaLimpa);
  }

  static Set<int> calcularIndicesLimpezaPrevia(List<int> listaCelula, PecaBloco peca, int nrLinhaOrigem, int nrColunaOrigem) {
    if (!verificarPecaCabe(listaCelula, peca, nrLinhaOrigem, nrColunaOrigem)) {
      return const <int>{};
    }

    final List<int> listaComPeca = List<int>.from(listaCelula);

    for (final PosicaoBloco deslocamento in peca.listaPosicao) {
      final int nrLinha = nrLinhaOrigem + deslocamento.nrLinha;
      final int nrColuna = nrColunaOrigem + deslocamento.nrColuna;

      listaComPeca[nrLinha * qtLado + nrColuna] = peca.cdCor;
    }

    return _encontrarFaixasLimpas(listaComPeca).listaIndiceLimpo;
  }

  static ResultadoEncaixeBlocos encaixarPeca(List<int> listaCelula, PecaBloco peca, int nrLinhaOrigem, int nrColunaOrigem) {
    if (!verificarPecaCabe(listaCelula, peca, nrLinhaOrigem, nrColunaOrigem)) {
      final List<int> listaCopia = List<int>.from(listaCelula);

      return ResultadoEncaixeBlocos(
        listaCelulaComPeca: listaCopia,
        listaCelula: listaCopia,
        listaIndiceLimpo: const <int>{},
        vlPontuacaoGanha: 0,
        qtLinhaLimpa: 0,
      );
    }

    final List<int> listaComPeca = List<int>.from(listaCelula);

    for (final PosicaoBloco deslocamento in peca.listaPosicao) {
      final int nrLinha = nrLinhaOrigem + deslocamento.nrLinha;
      final int nrColuna = nrColunaOrigem + deslocamento.nrColuna;

      listaComPeca[nrLinha * qtLado + nrColuna] = peca.cdCor;
    }

    final _ResultadoFaixasLimpas faixas = _encontrarFaixasLimpas(listaComPeca);
    final List<int> listaNova = List<int>.from(listaComPeca);

    for (final int indice in faixas.listaIndiceLimpo) {
      listaNova[indice] = -1;
    }

    final int vlPontuacaoGanha = peca.listaPosicao.length + (faixas.qtLinhaLimpa * faixas.qtLinhaLimpa * 10);

    return ResultadoEncaixeBlocos(
      listaCelulaComPeca: listaComPeca,
      listaCelula: listaNova,
      listaIndiceLimpo: faixas.listaIndiceLimpo,
      vlPontuacaoGanha: vlPontuacaoGanha,
      qtLinhaLimpa: faixas.qtLinhaLimpa,
    );
  }

  static bool _verificarLinhaCompleta(List<int> listaCelula, int nrLinha) {
    for (int nrColuna = 0; nrColuna < qtLado; nrColuna++) {
      if (listaCelula[nrLinha * qtLado + nrColuna] == -1) {
        return false;
      }
    }

    return true;
  }

  static bool _verificarColunaCompleta(List<int> listaCelula, int nrColuna) {
    for (int nrLinha = 0; nrLinha < qtLado; nrLinha++) {
      if (listaCelula[nrLinha * qtLado + nrColuna] == -1) {
        return false;
      }
    }

    return true;
  }

  static bool verificarBandejaVazia(List<PecaBloco?> listaPeca) {
    for (final PecaBloco? peca in listaPeca) {
      if (peca != null) {
        return false;
      }
    }

    return true;
  }

  static bool verificarFimDeJogo(List<int> listaCelula, List<PecaBloco?> listaPeca) {
    for (final PecaBloco? peca in listaPeca) {
      if (peca == null) {
        continue;
      }

      for (int nrLinha = 0; nrLinha < qtLado; nrLinha++) {
        for (int nrColuna = 0; nrColuna < qtLado; nrColuna++) {
          if (verificarPecaCabe(listaCelula, peca, nrLinha, nrColuna)) {
            return false;
          }
        }
      }
    }

    return true;
  }
}

class _ResultadoFaixasLimpas {
  final Set<int> listaIndiceLimpo;
  final int qtLinhaLimpa;

  const _ResultadoFaixasLimpas({required this.listaIndiceLimpo, required this.qtLinhaLimpa});
}
