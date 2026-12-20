import 'dart:math';

enum ModoJogoDaVelha { cpuNormal, cpuDificil, doisJogadores }

class JogoDaVelhaRegras {
  const JogoDaVelhaRegras._();

  static const String simboloX = 'X';
  static const String simboloO = 'O';
  static const String resultadoEmpate = 'empate';

  static const List<List<int>> _listaLinhaVitoria = <List<int>>[
    <int>[0, 1, 2],
    <int>[3, 4, 5],
    <int>[6, 7, 8],
    <int>[0, 3, 6],
    <int>[1, 4, 7],
    <int>[2, 5, 8],
    <int>[0, 4, 8],
    <int>[2, 4, 6],
  ];

  static String? verificarVencedor(List<String> listaCasa) {
    for (final List<int> listaTrio in _listaLinhaVitoria) {
      final String dsA = listaCasa[listaTrio[0]];

      if (dsA.isEmpty) {
        continue;
      }

      if (dsA == listaCasa[listaTrio[1]] && dsA == listaCasa[listaTrio[2]]) {
        return dsA;
      }
    }

    for (final String dsCasa in listaCasa) {
      if (dsCasa.isEmpty) {
        return null;
      }
    }

    return resultadoEmpate;
  }

  static List<int> listarCasasLivres(List<String> listaCasa) {
    final List<int> listaLivre = <int>[];

    for (int indice = 0; indice < listaCasa.length; indice++) {
      if (listaCasa[indice].isEmpty) {
        listaLivre.add(indice);
      }
    }

    return listaLivre;
  }

  static int escolherJogadaNormal(List<String> listaCasa, {Random? aleatorio}) {
    final List<int> listaLivre = listarCasasLivres(listaCasa);

    if (listaLivre.isEmpty) {
      return -1;
    }

    final int? indiceGanhar = _buscarJogadaVencedora(listaCasa, listaLivre, simboloO);

    if (indiceGanhar != null) {
      return indiceGanhar;
    }

    final int? indiceBloquear = _buscarJogadaVencedora(listaCasa, listaLivre, simboloX);

    if (indiceBloquear != null) {
      return indiceBloquear;
    }

    if (listaCasa[4].isEmpty) {
      return 4;
    }

    final Random gerador = aleatorio ?? Random();

    return listaLivre[gerador.nextInt(listaLivre.length)];
  }

  static int? _buscarJogadaVencedora(List<String> listaCasa, List<int> listaLivre, String dsSimbolo) {
    for (final int indice in listaLivre) {
      final List<String> listaCopia = List<String>.from(listaCasa);
      listaCopia[indice] = dsSimbolo;

      if (verificarVencedor(listaCopia) == dsSimbolo) {
        return indice;
      }
    }

    return null;
  }

  static int escolherJogadaMinimax(List<String> listaCasa) {
    final List<int> listaLivre = listarCasasLivres(listaCasa);

    if (listaLivre.isEmpty) {
      return -1;
    }

    int vlMelhorPontuacao = -1000;
    int melhorIndice = listaLivre.first;

    for (final int indice in listaLivre) {
      final List<String> listaCopia = List<String>.from(listaCasa);
      listaCopia[indice] = simboloO;

      final int vlPontuacao = _calcularMinimax(listaCopia, false, 0);

      if (vlPontuacao > vlMelhorPontuacao) {
        vlMelhorPontuacao = vlPontuacao;
        melhorIndice = indice;
      }
    }

    return melhorIndice;
  }

  static int _calcularMinimax(List<String> listaCasa, bool turnoCpu, int vlProfundidade) {
    final String? dsResultado = verificarVencedor(listaCasa);

    if (dsResultado == simboloO) {
      return 10 - vlProfundidade;
    }

    if (dsResultado == simboloX) {
      return vlProfundidade - 10;
    }

    if (dsResultado == resultadoEmpate) {
      return 0;
    }

    final List<int> listaLivre = listarCasasLivres(listaCasa);

    if (turnoCpu) {
      int vlMelhor = -1000;

      for (final int indice in listaLivre) {
        final List<String> listaCopia = List<String>.from(listaCasa);
        listaCopia[indice] = simboloO;
        final int vlAtual = _calcularMinimax(listaCopia, false, vlProfundidade + 1);

        if (vlAtual > vlMelhor) {
          vlMelhor = vlAtual;
        }
      }

      return vlMelhor;
    }

    int vlPior = 1000;

    for (final int indice in listaLivre) {
      final List<String> listaCopia = List<String>.from(listaCasa);
      listaCopia[indice] = simboloX;
      final int vlAtual = _calcularMinimax(listaCopia, true, vlProfundidade + 1);

      if (vlAtual < vlPior) {
        vlPior = vlAtual;
      }
    }

    return vlPior;
  }
}
