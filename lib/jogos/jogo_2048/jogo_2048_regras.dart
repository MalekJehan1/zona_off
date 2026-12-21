import 'dart:math';

enum Direcao2048 { esquerda, direita, cima, baixo }

class ResultadoMovimento2048 {
  final List<int> listaPeca;
  final int vlPontosGanhos;
  final bool alterou;

  const ResultadoMovimento2048({required this.listaPeca, required this.vlPontosGanhos, required this.alterou});
}

class Jogo2048Regras {
  const Jogo2048Regras._();

  static const int qtLado = 4;
  static const int vlMetaVitoria = 2048;

  static List<int> criarTabuleiroInicial({Random? aleatorio}) {
    final List<int> listaVazia = List<int>.filled(qtLado * qtLado, 0);
    final List<int> listaComUma = adicionarPecaAleatoria(listaVazia, aleatorio: aleatorio);

    return adicionarPecaAleatoria(listaComUma, aleatorio: aleatorio);
  }

  static List<int> adicionarPecaAleatoria(List<int> listaPeca, {Random? aleatorio}) {
    final List<int> listaVazia = <int>[];

    for (int indice = 0; indice < listaPeca.length; indice++) {
      if (listaPeca[indice] == 0) {
        listaVazia.add(indice);
      }
    }

    if (listaVazia.isEmpty) {
      return List<int>.from(listaPeca);
    }

    final Random gerador = aleatorio ?? Random();
    final int indiceAlvo = listaVazia[gerador.nextInt(listaVazia.length)];
    final int vlNova = gerador.nextDouble() < 0.9 ? 2 : 4;
    final List<int> listaNova = List<int>.from(listaPeca);

    listaNova[indiceAlvo] = vlNova;
    return listaNova;
  }

  static ResultadoMovimento2048 deslizarTabuleiro(List<int> listaPeca, Direcao2048 direcao) {
    final List<int> listaNova = List<int>.from(listaPeca);
    int vlPontosTotal = 0;
    bool alterou = false;

    for (int nrFaixa = 0; nrFaixa < qtLado; nrFaixa++) {
      final List<int> listaIndice = _listarIndicesFaixa(nrFaixa, direcao);
      final List<int> listaEntrada = <int>[];

      for (final int indice in listaIndice) {
        listaEntrada.add(listaPeca[indice]);
      }

      final _ResultadoLinha resultado = _deslizarLinha(listaEntrada);
      vlPontosTotal += resultado.vlPontosGanhos;

      for (int posicao = 0; posicao < qtLado; posicao++) {
        final int indiceDestino = listaIndice[posicao];
        final int vlNovo = resultado.listaValor[posicao];

        if (listaNova[indiceDestino] != vlNovo) {
          alterou = true;
        }

        listaNova[indiceDestino] = vlNovo;
      }
    }

    return ResultadoMovimento2048(
      listaPeca: listaNova,
      vlPontosGanhos: vlPontosTotal,
      alterou: alterou,
    );
  }

  static List<int> _listarIndicesFaixa(int nrFaixa, Direcao2048 direcao) {
    final List<int> listaIndice = <int>[];
    final bool horizontal = direcao == Direcao2048.esquerda || direcao == Direcao2048.direita;

    for (int posicao = 0; posicao < qtLado; posicao++) {
      final int indice = horizontal ? nrFaixa * qtLado + posicao : posicao * qtLado + nrFaixa;
      listaIndice.add(indice);
    }

    if (direcao == Direcao2048.direita || direcao == Direcao2048.baixo) {
      return listaIndice.reversed.toList();
    }

    return listaIndice;
  }

  static _ResultadoLinha _deslizarLinha(List<int> listaEntrada) {
    final List<int> listaCompactada = <int>[];

    for (final int vlAtual in listaEntrada) {
      if (vlAtual != 0) {
        listaCompactada.add(vlAtual);
      }
    }

    final List<int> listaSaida = <int>[];
    int vlPontos = 0;
    int indice = 0;

    while (indice < listaCompactada.length) {
      final int vlAtual = listaCompactada[indice];
      final bool podeMesclar = indice + 1 < listaCompactada.length && listaCompactada[indice + 1] == vlAtual;

      if (podeMesclar) {
        final int vlMesclado = vlAtual * 2;
        listaSaida.add(vlMesclado);
        vlPontos += vlMesclado;
        indice += 2;
      } else {
        listaSaida.add(vlAtual);
        indice += 1;
      }
    }

    while (listaSaida.length < qtLado) {
      listaSaida.add(0);
    }

    return _ResultadoLinha(listaValor: listaSaida, vlPontosGanhos: vlPontos);
  }

  static int buscarMaiorPeca(List<int> listaPeca) {
    int vlMaior = 0;

    for (final int vlPeca in listaPeca) {
      if (vlPeca > vlMaior) {
        vlMaior = vlPeca;
      }
    }

    return vlMaior;
  }

  static bool verificarVitoria(List<int> listaPeca) {
    return buscarMaiorPeca(listaPeca) >= vlMetaVitoria;
  }

  static bool verificarFimDeJogo(List<int> listaPeca) {
    for (final int vlPeca in listaPeca) {
      if (vlPeca == 0) {
        return false;
      }
    }

    for (int nrLinha = 0; nrLinha < qtLado; nrLinha++) {
      for (int nrColuna = 0; nrColuna < qtLado; nrColuna++) {
        final int vlAtual = listaPeca[nrLinha * qtLado + nrColuna];

        if (nrColuna + 1 < qtLado && listaPeca[nrLinha * qtLado + nrColuna + 1] == vlAtual) {
          return false;
        }

        if (nrLinha + 1 < qtLado && listaPeca[(nrLinha + 1) * qtLado + nrColuna] == vlAtual) {
          return false;
        }
      }
    }

    return true;
  }
}

class _ResultadoLinha {
  final List<int> listaValor;
  final int vlPontosGanhos;

  const _ResultadoLinha({required this.listaValor, required this.vlPontosGanhos});
}
