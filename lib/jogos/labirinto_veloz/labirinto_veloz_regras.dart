import 'dart:collection';
import 'dart:math';

enum DirecaoLabirinto {
  cima,
  direita,
  baixo,
  esquerda,
}

class PosicaoLabirinto {
  final int nrLinha;
  final int nrColuna;

  const PosicaoLabirinto({
    required this.nrLinha,
    required this.nrColuna,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is PosicaoLabirinto && other.nrLinha == nrLinha && other.nrColuna == nrColuna;
  }

  @override
  int get hashCode {
    return Object.hash(nrLinha, nrColuna);
  }
}

class NivelLabirinto {
  final int nrNivel;
  final int qtLado;
  final List<int> listaParede;
  final PosicaoLabirinto posicaoInicial;
  final PosicaoLabirinto posicaoSaida;
  final int qtSegundoLimite;

  const NivelLabirinto({
    required this.nrNivel,
    required this.qtLado,
    required this.listaParede,
    required this.posicaoInicial,
    required this.posicaoSaida,
    required this.qtSegundoLimite,
  });
}

class ResultadoMovimentoLabirinto {
  final bool moveu;
  final PosicaoLabirinto posicaoFinal;
  final List<int> listaIndicePercorrido;
  final bool venceu;

  const ResultadoMovimentoLabirinto({
    required this.moveu,
    required this.posicaoFinal,
    required this.listaIndicePercorrido,
    required this.venceu,
  });
}

class _VizinhoGeracaoLabirinto {
  final PosicaoLabirinto posicao;
  final DirecaoLabirinto direcao;

  const _VizinhoGeracaoLabirinto({
    required this.posicao,
    required this.direcao,
  });
}

class LabirintoVelozRegras {
  const LabirintoVelozRegras._();

  static const int vlMascaraCima = 1;
  static const int vlMascaraDireita = 2;
  static const int vlMascaraBaixo = 4;
  static const int vlMascaraEsquerda = 8;
  static const int vlMascaraTodasParedes = 15;
  static const int _qtTentativaGeracao = 20;

  static int calcularLadoPorNivel(int nrNivel) {
    if (nrNivel <= 5) {
      return 7;
    }

    if (nrNivel <= 15) {
      return 9;
    }

    if (nrNivel <= 30) {
      return 11;
    }

    return 13;
  }

  static int calcularTempoLimiteSegundos(int nrNivel) {
    if (nrNivel <= 5) {
      return 25;
    }

    if (nrNivel <= 15) {
      return 35;
    }

    if (nrNivel <= 30) {
      return 45;
    }

    return 55;
  }

  static int calcularIndice(PosicaoLabirinto posicao, int qtLado) {
    return (posicao.nrLinha * qtLado) + posicao.nrColuna;
  }

  static int _buscarMascaraDirecao(DirecaoLabirinto direcao) {
    switch (direcao) {
      case DirecaoLabirinto.cima:
        return vlMascaraCima;
      case DirecaoLabirinto.direita:
        return vlMascaraDireita;
      case DirecaoLabirinto.baixo:
        return vlMascaraBaixo;
      case DirecaoLabirinto.esquerda:
        return vlMascaraEsquerda;
    }
  }

  static DirecaoLabirinto _buscarDirecaoOposta(DirecaoLabirinto direcao) {
    switch (direcao) {
      case DirecaoLabirinto.cima:
        return DirecaoLabirinto.baixo;
      case DirecaoLabirinto.direita:
        return DirecaoLabirinto.esquerda;
      case DirecaoLabirinto.baixo:
        return DirecaoLabirinto.cima;
      case DirecaoLabirinto.esquerda:
        return DirecaoLabirinto.direita;
    }
  }

  static PosicaoLabirinto _calcularVizinho(PosicaoLabirinto posicao, DirecaoLabirinto direcao) {
    switch (direcao) {
      case DirecaoLabirinto.cima:
        return PosicaoLabirinto(
          nrLinha: posicao.nrLinha - 1,
          nrColuna: posicao.nrColuna,
        );
      case DirecaoLabirinto.direita:
        return PosicaoLabirinto(
          nrLinha: posicao.nrLinha,
          nrColuna: posicao.nrColuna + 1,
        );
      case DirecaoLabirinto.baixo:
        return PosicaoLabirinto(
          nrLinha: posicao.nrLinha + 1,
          nrColuna: posicao.nrColuna,
        );
      case DirecaoLabirinto.esquerda:
        return PosicaoLabirinto(
          nrLinha: posicao.nrLinha,
          nrColuna: posicao.nrColuna - 1,
        );
    }
  }

  static bool verificarDentroDosLimites(PosicaoLabirinto posicao, int qtLado) {
    return posicao.nrLinha >= 0 && posicao.nrLinha < qtLado && posicao.nrColuna >= 0 && posicao.nrColuna < qtLado;
  }

  static bool verificarCaminhoAberto(int qtLado, List<int> listaParede, PosicaoLabirinto posicao, DirecaoLabirinto direcao) {
    if (!verificarDentroDosLimites(posicao, qtLado)) {
      return false;
    }

    final int indice = calcularIndice(posicao, qtLado);
    final int vlMascara = _buscarMascaraDirecao(direcao);

    if ((listaParede[indice] & vlMascara) != 0) {
      return false;
    }

    final PosicaoLabirinto destino = _calcularVizinho(posicao, direcao);

    return verificarDentroDosLimites(destino, qtLado);
  }

  static List<int> _gerarParedesEmProfundidade(int qtLado, Random sorteio) {
    final int qtTotalCelula = qtLado * qtLado;
    final List<int> listaParede = List<int>.filled(qtTotalCelula, vlMascaraTodasParedes);
    final List<bool> listaVisitado = List<bool>.filled(qtTotalCelula, false);
    final List<PosicaoLabirinto> listaPilha = <PosicaoLabirinto>[];

    const PosicaoLabirinto inicial = PosicaoLabirinto(
      nrLinha: 0,
      nrColuna: 0,
    );

    listaVisitado[0] = true;
    listaPilha.add(inicial);

    while (listaPilha.isNotEmpty) {
      final PosicaoLabirinto atual = listaPilha.last;
      final List<_VizinhoGeracaoLabirinto> listaVizinho = <_VizinhoGeracaoLabirinto>[];

      for (final DirecaoLabirinto direcao in DirecaoLabirinto.values) {
        final PosicaoLabirinto vizinho = _calcularVizinho(atual, direcao);

        if (!verificarDentroDosLimites(vizinho, qtLado)) {
          continue;
        }

        final int indiceVizinho = calcularIndice(vizinho, qtLado);

        if (!listaVisitado[indiceVizinho]) {
          listaVizinho.add(
            _VizinhoGeracaoLabirinto(
              posicao: vizinho,
              direcao: direcao,
            ),
          );
        }
      }

      if (listaVizinho.isEmpty) {
        listaPilha.removeLast();
        continue;
      }

      final _VizinhoGeracaoLabirinto escolhido = listaVizinho[sorteio.nextInt(listaVizinho.length)];
      final int indiceAtual = calcularIndice(atual, qtLado);
      final int indiceEscolhido = calcularIndice(escolhido.posicao, qtLado);
      final int vlMascaraIda = _buscarMascaraDirecao(escolhido.direcao);
      final int vlMascaraVolta = _buscarMascaraDirecao(_buscarDirecaoOposta(escolhido.direcao));

      listaParede[indiceAtual] &= ~vlMascaraIda;
      listaParede[indiceEscolhido] &= ~vlMascaraVolta;
      listaVisitado[indiceEscolhido] = true;
      listaPilha.add(escolhido.posicao);
    }

    return listaParede;
  }

  static int calcularDistanciaMinima(
    int qtLado,
    List<int> listaParede,
    PosicaoLabirinto origem,
    PosicaoLabirinto destino,
  ) {
    if (!verificarDentroDosLimites(origem, qtLado) || !verificarDentroDosLimites(destino, qtLado)) {
      return -1;
    }

    if (origem == destino) {
      return 0;
    }

    final int qtTotalCelula = qtLado * qtLado;
    final List<int> listaDistancia = List<int>.filled(qtTotalCelula, -1);
    final Queue<PosicaoLabirinto> fila = Queue<PosicaoLabirinto>();
    final int indiceOrigem = calcularIndice(origem, qtLado);
    final int indiceDestino = calcularIndice(destino, qtLado);

    listaDistancia[indiceOrigem] = 0;
    fila.add(origem);

    while (fila.isNotEmpty) {
      final PosicaoLabirinto atual = fila.removeFirst();
      final int indiceAtual = calcularIndice(atual, qtLado);
      final int qtPassoAtual = listaDistancia[indiceAtual];

      for (final DirecaoLabirinto direcao in DirecaoLabirinto.values) {
        if (!verificarCaminhoAberto(qtLado, listaParede, atual, direcao)) {
          continue;
        }

        final PosicaoLabirinto vizinho = _calcularVizinho(atual, direcao);
        final int indiceVizinho = calcularIndice(vizinho, qtLado);

        if (listaDistancia[indiceVizinho] != -1) {
          continue;
        }

        final int qtProximoPasso = qtPassoAtual + 1;

        if (indiceVizinho == indiceDestino) {
          return qtProximoPasso;
        }

        listaDistancia[indiceVizinho] = qtProximoPasso;
        fila.add(vizinho);
      }
    }

    return -1;
  }

  static NivelLabirinto gerarNivel(int nrNivel) {
    final int nrNivelSeguro = nrNivel < 1 ? 1 : nrNivel;
    final int qtLado = calcularLadoPorNivel(nrNivelSeguro);
    final int qtSegundoLimite = calcularTempoLimiteSegundos(nrNivelSeguro);

    const PosicaoLabirinto posicaoInicial = PosicaoLabirinto(
      nrLinha: 0,
      nrColuna: 0,
    );

    final PosicaoLabirinto posicaoSaida = PosicaoLabirinto(
      nrLinha: qtLado - 1,
      nrColuna: qtLado - 1,
    );

    List<int> listaParedeEscolhida = <int>[];

    for (int nrTentativa = 0; nrTentativa < _qtTentativaGeracao; nrTentativa++) {
      final Random sorteio = Random((nrNivelSeguro * 7919) + 431 + (nrTentativa * 37));
      final List<int> listaParede = _gerarParedesEmProfundidade(qtLado, sorteio);
      final int qtDistancia = calcularDistanciaMinima(qtLado, listaParede, posicaoInicial, posicaoSaida);

      listaParedeEscolhida = listaParede;

      if (qtDistancia >= qtLado) {
        break;
      }
    }

    return NivelLabirinto(
      nrNivel: nrNivelSeguro,
      qtLado: qtLado,
      listaParede: listaParedeEscolhida,
      posicaoInicial: posicaoInicial,
      posicaoSaida: posicaoSaida,
      qtSegundoLimite: qtSegundoLimite,
    );
  }

  static bool _verificarBifurcacaoLateral(int qtLado, List<int> listaParede, PosicaoLabirinto posicao, DirecaoLabirinto direcao) {
    final bool movimentoVertical = direcao == DirecaoLabirinto.cima || direcao == DirecaoLabirinto.baixo;

    if (movimentoVertical) {
      return verificarCaminhoAberto(qtLado, listaParede, posicao, DirecaoLabirinto.esquerda) ||
          verificarCaminhoAberto(qtLado, listaParede, posicao, DirecaoLabirinto.direita);
    }

    return verificarCaminhoAberto(qtLado, listaParede, posicao, DirecaoLabirinto.cima) ||
        verificarCaminhoAberto(qtLado, listaParede, posicao, DirecaoLabirinto.baixo);
  }

  static ResultadoMovimentoLabirinto moverCorredor(
    int qtLado,
    List<int> listaParede,
    PosicaoLabirinto origem,
    PosicaoLabirinto destinoSaida,
    DirecaoLabirinto direcao,
  ) {
    if (!verificarCaminhoAberto(qtLado, listaParede, origem, direcao)) {
      return ResultadoMovimentoLabirinto(
        moveu: false,
        posicaoFinal: origem,
        listaIndicePercorrido: const <int>[],
        venceu: origem == destinoSaida,
      );
    }

    final List<int> listaIndicePercorrido = <int>[];
    PosicaoLabirinto atual = origem;

    while (true) {
      final PosicaoLabirinto proximo = _calcularVizinho(atual, direcao);

      atual = proximo;
      listaIndicePercorrido.add(calcularIndice(atual, qtLado));

      if (atual == destinoSaida) {
        break;
      }

      final bool frenteAberta = verificarCaminhoAberto(qtLado, listaParede, atual, direcao);
      final bool possuiLateral = _verificarBifurcacaoLateral(qtLado, listaParede, atual, direcao);

      if (!frenteAberta || possuiLateral) {
        break;
      }
    }

    return ResultadoMovimentoLabirinto(
      moveu: true,
      posicaoFinal: atual,
      listaIndicePercorrido: listaIndicePercorrido,
      venceu: atual == destinoSaida,
    );
  }

  static bool verificarPartidaValida(
    NivelLabirinto nivel,
    PosicaoLabirinto posicaoAtual,
    int qtPasso,
    int qtSegundoRestante,
    List<int> listaIndiceVisitado,
  ) {
    if (!verificarDentroDosLimites(posicaoAtual, nivel.qtLado)) {
      return false;
    }

    if (posicaoAtual == nivel.posicaoSaida) {
      return false;
    }

    if (qtPasso < 0 || qtSegundoRestante <= 0 || qtSegundoRestante > nivel.qtSegundoLimite) {
      return false;
    }

    final int qtTotalCelula = nivel.qtLado * nivel.qtLado;

    for (final int indice in listaIndiceVisitado) {
      if (indice < 0 || indice >= qtTotalCelula) {
        return false;
      }
    }

    return true;
  }

  static String formatarTempo(double vlSegundoRestante) {
    final int qtSegundo = vlSegundoRestante.ceil().clamp(0, 999);
    final int qtMinuto = qtSegundo ~/ 60;
    final int qtResto = qtSegundo % 60;

    if (qtMinuto <= 0) {
      return '${qtResto}s';
    }

    final String dsResto = qtResto.toString().padLeft(2, '0');

    return '$qtMinuto:$dsResto';
  }
}
