import 'dart:math';

class CoordenadaHexagono {
  final int nrQ;
  final int nrR;

  const CoordenadaHexagono({
    required this.nrQ,
    required this.nrR,
  });

  int get nrS {
    return -nrQ - nrR;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is CoordenadaHexagono && other.nrQ == nrQ && other.nrR == nrR;
  }

  @override
  int get hashCode {
    return Object.hash(nrQ, nrR);
  }
}

class PontoHexagono {
  final double vlX;
  final double vlY;

  const PontoHexagono({
    required this.vlX,
    required this.vlY,
  });
}

class PecaHexagono {
  final List<CoordenadaHexagono> listaCoordenada;
  final int cdCor;

  const PecaHexagono({
    required this.listaCoordenada,
    required this.cdCor,
  });
}

class ResultadoEncaixeHexagonos {
  final List<int> listaCelulaComPeca;
  final List<int> listaCelula;
  final Set<int> listaIndiceLimpo;
  final int vlPontuacaoGanha;
  final int qtLinhaLimpa;

  const ResultadoEncaixeHexagonos({
    required this.listaCelulaComPeca,
    required this.listaCelula,
    required this.listaIndiceLimpo,
    required this.vlPontuacaoGanha,
    required this.qtLinhaLimpa,
  });
}

class HexagonosRegras {
  const HexagonosRegras._();

  static const int nrRaioTabuleiro = 4;
  static const int qtTotalCelula = 61;
  static const int qtPecaBandeja = 3;
  static const int qtCor = 6;
  static const double _vlRaizTres = 1.7320508075688772;
  static const int _qtCelulaLinhaGrande = 4;

  static final List<CoordenadaHexagono> listaCoordenadaTabuleiro = _montarListaCoordenada();
  static final Map<CoordenadaHexagono, int> _mapaIndicePorCoordenada = _montarMapaIndice();
  static final List<List<int>> listaLinhaTabuleiro = _montarListaLinha();

  static const List<List<CoordenadaHexagono>> listaFormato = <List<CoordenadaHexagono>>[
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: 0,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: -1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: 0,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: -1,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 1,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: -1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 1,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: -1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 2,
        nrR: 0,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: -1,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 1,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 2,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 1,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: -1,
      ),
      CoordenadaHexagono(
        nrQ: 2,
        nrR: -2,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 1,
      ),
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 1,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: -1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: -1,
      ),
    ],
    <CoordenadaHexagono>[
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: -1,
        nrR: 0,
      ),
      CoordenadaHexagono(
        nrQ: 0,
        nrR: 1,
      ),
      CoordenadaHexagono(
        nrQ: 1,
        nrR: 1,
      ),
    ],
  ];

  static List<CoordenadaHexagono> _montarListaCoordenada() {
    final List<CoordenadaHexagono> listaCoordenada = <CoordenadaHexagono>[];

    for (int nrR = -nrRaioTabuleiro; nrR <= nrRaioTabuleiro; nrR++) {
      for (int nrQ = -nrRaioTabuleiro; nrQ <= nrRaioTabuleiro; nrQ++) {
        if (verificarDentroTabuleiro(nrQ, nrR)) {
          listaCoordenada.add(
            CoordenadaHexagono(
              nrQ: nrQ,
              nrR: nrR,
            ),
          );
        }
      }
    }

    return listaCoordenada;
  }

  static Map<CoordenadaHexagono, int> _montarMapaIndice() {
    final Map<CoordenadaHexagono, int> mapa = <CoordenadaHexagono, int>{};

    for (int indice = 0; indice < listaCoordenadaTabuleiro.length; indice++) {
      mapa[listaCoordenadaTabuleiro[indice]] = indice;
    }

    return mapa;
  }

  static List<List<int>> _montarListaLinha() {
    final List<List<int>> listaLinha = <List<int>>[];

    for (int nrValor = -nrRaioTabuleiro; nrValor <= nrRaioTabuleiro; nrValor++) {
      final List<int> listaEixoQ = <int>[];
      final List<int> listaEixoR = <int>[];
      final List<int> listaEixoS = <int>[];

      for (int indice = 0; indice < listaCoordenadaTabuleiro.length; indice++) {
        final CoordenadaHexagono coordenada = listaCoordenadaTabuleiro[indice];

        if (coordenada.nrQ == nrValor) {
          listaEixoQ.add(indice);
        }

        if (coordenada.nrR == nrValor) {
          listaEixoR.add(indice);
        }

        if (coordenada.nrS == nrValor) {
          listaEixoS.add(indice);
        }
      }

      listaLinha.add(listaEixoQ);
      listaLinha.add(listaEixoR);
      listaLinha.add(listaEixoS);
    }

    return listaLinha;
  }

  static bool verificarDentroTabuleiro(int nrQ, int nrR) {
    final int nrS = -nrQ - nrR;

    return nrQ.abs() <= nrRaioTabuleiro && nrR.abs() <= nrRaioTabuleiro && nrS.abs() <= nrRaioTabuleiro;
  }

  static int buscarIndicePorCoordenada(CoordenadaHexagono coordenada) {
    return _mapaIndicePorCoordenada[coordenada] ?? -1;
  }

  static PontoHexagono calcularPixelPorCoordenada(CoordenadaHexagono coordenada, double vlRaioHexagono) {
    final double vlX = vlRaioHexagono * _vlRaizTres * (coordenada.nrQ + (coordenada.nrR * 0.5));
    final double vlY = vlRaioHexagono * 1.5 * coordenada.nrR;

    return PontoHexagono(
      vlX: vlX,
      vlY: vlY,
    );
  }

  static CoordenadaHexagono calcularCoordenadaPorPixel(double vlX, double vlY, double vlRaioHexagono) {
    if (vlRaioHexagono <= 0.0) {
      return const CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      );
    }

    final double vlQFracionario = ((_vlRaizTres / 3.0) * vlX - (1.0 / 3.0) * vlY) / vlRaioHexagono;
    final double vlRFracionario = ((2.0 / 3.0) * vlY) / vlRaioHexagono;
    final double vlSFracionario = -vlQFracionario - vlRFracionario;

    int nrQ = vlQFracionario.round();
    int nrR = vlRFracionario.round();
    final int nrS = vlSFracionario.round();

    final double vlDiferencaQ = (nrQ - vlQFracionario).abs();
    final double vlDiferencaR = (nrR - vlRFracionario).abs();
    final double vlDiferencaS = (nrS - vlSFracionario).abs();

    if (vlDiferencaQ > vlDiferencaR && vlDiferencaQ > vlDiferencaS) {
      nrQ = -nrR - nrS;
    } else if (vlDiferencaR > vlDiferencaS) {
      nrR = -nrQ - nrS;
    }

    return CoordenadaHexagono(
      nrQ: nrQ,
      nrR: nrR,
    );
  }

  static double calcularRaioHexagonoParaLargura(double vlLarguraTotal) {
    return vlLarguraTotal / (9.0 * _vlRaizTres);
  }

  static double calcularAlturaTabuleiro(double vlRaioHexagono) {
    return 14.0 * vlRaioHexagono;
  }

  static List<int> criarTabuleiroVazio() {
    return List<int>.filled(qtTotalCelula, -1);
  }

  static bool _verificarFormatoLinhaGrande(List<CoordenadaHexagono> listaCoordenada) {
    if (listaCoordenada.length != _qtCelulaLinhaGrande) {
      return false;
    }

    final int nrQBase = listaCoordenada.first.nrQ;
    final int nrRBase = listaCoordenada.first.nrR;
    final int nrSBase = listaCoordenada.first.nrS;

    bool mesmoQ = true;
    bool mesmoR = true;
    bool mesmoS = true;

    for (final CoordenadaHexagono coordenada in listaCoordenada) {
      if (coordenada.nrQ != nrQBase) {
        mesmoQ = false;
      }

      if (coordenada.nrR != nrRBase) {
        mesmoR = false;
      }

      if (coordenada.nrS != nrSBase) {
        mesmoS = false;
      }
    }

    return mesmoQ || mesmoR || mesmoS;
  }

  static List<PecaHexagono?> sortearBandeja({Random? aleatorio}) {
    final Random gerador = aleatorio ?? Random();
    final List<PecaHexagono?> listaPeca = <PecaHexagono?>[];
    bool possuiLinhaGrande = false;

    for (int indice = 0; indice < qtPecaBandeja; indice++) {
      List<CoordenadaHexagono> listaEscolhida = listaFormato[gerador.nextInt(listaFormato.length)];

      while (possuiLinhaGrande && _verificarFormatoLinhaGrande(listaEscolhida)) {
        listaEscolhida = listaFormato[gerador.nextInt(listaFormato.length)];
      }

      if (_verificarFormatoLinhaGrande(listaEscolhida)) {
        possuiLinhaGrande = true;
      }

      final int cdCor = gerador.nextInt(qtCor);

      listaPeca.add(
        PecaHexagono(
          listaCoordenada: listaEscolhida,
          cdCor: cdCor,
        ),
      );
    }

    return listaPeca;
  }

  static bool verificarPecaCabe(List<int> listaCelula, PecaHexagono peca, CoordenadaHexagono origem) {
    if (listaCelula.length != qtTotalCelula || peca.listaCoordenada.isEmpty) {
      return false;
    }

    for (final CoordenadaHexagono deslocamento in peca.listaCoordenada) {
      final CoordenadaHexagono alvo = CoordenadaHexagono(
        nrQ: origem.nrQ + deslocamento.nrQ,
        nrR: origem.nrR + deslocamento.nrR,
      );

      final int indice = buscarIndicePorCoordenada(alvo);

      if (indice < 0 || listaCelula[indice] != -1) {
        return false;
      }
    }

    return true;
  }

  static Set<int> calcularIndicesPrevia(List<int> listaCelula, PecaHexagono peca, CoordenadaHexagono origem) {
    if (!verificarPecaCabe(listaCelula, peca, origem)) {
      return const <int>{};
    }

    final Set<int> listaIndice = <int>{};

    for (final CoordenadaHexagono deslocamento in peca.listaCoordenada) {
      final CoordenadaHexagono alvo = CoordenadaHexagono(
        nrQ: origem.nrQ + deslocamento.nrQ,
        nrR: origem.nrR + deslocamento.nrR,
      );

      listaIndice.add(buscarIndicePorCoordenada(alvo));
    }

    return listaIndice;
  }

  static CoordenadaHexagono? buscarMelhorOrigemEncaixe(List<int> listaCelula, PecaHexagono peca, CoordenadaHexagono alvo) {
    if (verificarPecaCabe(listaCelula, peca, alvo)) {
      return alvo;
    }

    CoordenadaHexagono? melhorOrigem;
    int vlMenorDistancia = qtTotalCelula;

    for (final CoordenadaHexagono deslocamento in peca.listaCoordenada) {
      final CoordenadaHexagono candidata = CoordenadaHexagono(
        nrQ: alvo.nrQ - deslocamento.nrQ,
        nrR: alvo.nrR - deslocamento.nrR,
      );

      if (!verificarPecaCabe(listaCelula, peca, candidata)) {
        continue;
      }

      final int vlDiferencaQ = (candidata.nrQ - alvo.nrQ).abs();
      final int vlDiferencaR = (candidata.nrR - alvo.nrR).abs();
      final int vlDiferencaS = (candidata.nrS - alvo.nrS).abs();
      final int vlDistancia = vlDiferencaQ + vlDiferencaR + vlDiferencaS;

      if (vlDistancia < vlMenorDistancia) {
        vlMenorDistancia = vlDistancia;
        melhorOrigem = candidata;
      }
    }

    return melhorOrigem;
  }

  static _ResultadoLinhasLimpas _encontrarLinhasCompletas(List<int> listaCelula) {
    final Set<int> listaIndiceLimpo = <int>{};
    int qtLinhaLimpa = 0;

    for (final List<int> listaLinha in listaLinhaTabuleiro) {
      bool completa = true;

      for (final int indice in listaLinha) {
        if (listaCelula[indice] == -1) {
          completa = false;
          break;
        }
      }

      if (completa) {
        qtLinhaLimpa++;
        listaIndiceLimpo.addAll(listaLinha);
      }
    }

    return _ResultadoLinhasLimpas(
      listaIndiceLimpo: listaIndiceLimpo,
      qtLinhaLimpa: qtLinhaLimpa,
    );
  }

  static Set<int> calcularIndicesLimpezaPrevia(List<int> listaCelula, PecaHexagono peca, CoordenadaHexagono origem) {
    if (!verificarPecaCabe(listaCelula, peca, origem)) {
      return const <int>{};
    }

    final List<int> listaComPeca = List<int>.from(listaCelula);

    for (final CoordenadaHexagono deslocamento in peca.listaCoordenada) {
      final CoordenadaHexagono alvo = CoordenadaHexagono(
        nrQ: origem.nrQ + deslocamento.nrQ,
        nrR: origem.nrR + deslocamento.nrR,
      );

      listaComPeca[buscarIndicePorCoordenada(alvo)] = peca.cdCor;
    }

    return _encontrarLinhasCompletas(listaComPeca).listaIndiceLimpo;
  }

  static ResultadoEncaixeHexagonos encaixarPeca(List<int> listaCelula, PecaHexagono peca, CoordenadaHexagono origem) {
    if (!verificarPecaCabe(listaCelula, peca, origem)) {
      final List<int> listaCopia = List<int>.from(listaCelula);

      return ResultadoEncaixeHexagonos(
        listaCelulaComPeca: listaCopia,
        listaCelula: listaCopia,
        listaIndiceLimpo: const <int>{},
        vlPontuacaoGanha: 0,
        qtLinhaLimpa: 0,
      );
    }

    final List<int> listaComPeca = List<int>.from(listaCelula);

    for (final CoordenadaHexagono deslocamento in peca.listaCoordenada) {
      final CoordenadaHexagono alvo = CoordenadaHexagono(
        nrQ: origem.nrQ + deslocamento.nrQ,
        nrR: origem.nrR + deslocamento.nrR,
      );

      listaComPeca[buscarIndicePorCoordenada(alvo)] = peca.cdCor;
    }

    final _ResultadoLinhasLimpas linhas = _encontrarLinhasCompletas(listaComPeca);
    final List<int> listaNova = List<int>.from(listaComPeca);

    for (final int indice in linhas.listaIndiceLimpo) {
      listaNova[indice] = -1;
    }

    final int vlPontuacaoGanha = peca.listaCoordenada.length + (linhas.qtLinhaLimpa * linhas.qtLinhaLimpa * 10);

    return ResultadoEncaixeHexagonos(
      listaCelulaComPeca: listaComPeca,
      listaCelula: listaNova,
      listaIndiceLimpo: linhas.listaIndiceLimpo,
      vlPontuacaoGanha: vlPontuacaoGanha,
      qtLinhaLimpa: linhas.qtLinhaLimpa,
    );
  }

  static bool verificarBandejaVazia(List<PecaHexagono?> listaPeca) {
    for (final PecaHexagono? peca in listaPeca) {
      if (peca != null) {
        return false;
      }
    }

    return true;
  }

  static bool verificarFimDeJogo(List<int> listaCelula, List<PecaHexagono?> listaPeca) {
    for (final PecaHexagono? peca in listaPeca) {
      if (peca == null) {
        continue;
      }

      for (final CoordenadaHexagono origem in listaCoordenadaTabuleiro) {
        if (verificarPecaCabe(listaCelula, peca, origem)) {
          return false;
        }
      }
    }

    return true;
  }

  static bool verificarPartidaValida(
    List<int> listaCelula,
    List<PecaHexagono?> listaPeca,
    int vlPontuacao,
  ) {
    if (listaCelula.length != qtTotalCelula || listaPeca.length != qtPecaBandeja || vlPontuacao < 0) {
      return false;
    }

    for (final int cdCelula in listaCelula) {
      if (cdCelula < -1 || cdCelula >= qtCor) {
        return false;
      }
    }

    if (verificarBandejaVazia(listaPeca)) {
      return false;
    }

    for (final PecaHexagono? peca in listaPeca) {
      if (peca == null) {
        continue;
      }

      if (peca.cdCor < 0 || peca.cdCor >= qtCor || peca.listaCoordenada.isEmpty) {
        return false;
      }
    }

    return !verificarFimDeJogo(listaCelula, listaPeca);
  }
}

class _ResultadoLinhasLimpas {
  final Set<int> listaIndiceLimpo;
  final int qtLinhaLimpa;

  const _ResultadoLinhasLimpas({
    required this.listaIndiceLimpo,
    required this.qtLinhaLimpa,
  });
}
