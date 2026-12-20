enum DificuldadeSudoku { facil, medio, dificil }

class SudokuRegras {
  const SudokuRegras._();

  static const int qtTotalCasa = 81;
  static const int qtLado = 9;

  static int buscarQuantidadeDada(DificuldadeSudoku dificuldade) {
    switch (dificuldade) {
      case DificuldadeSudoku.facil:
        return 40;
      case DificuldadeSudoku.medio:
        return 32;
      case DificuldadeSudoku.dificil:
        return 26;
    }
  }

  static String buscarRotuloDificuldade(DificuldadeSudoku dificuldade) {
    switch (dificuldade) {
      case DificuldadeSudoku.facil:
        return 'Fácil';
      case DificuldadeSudoku.medio:
        return 'Médio';
      case DificuldadeSudoku.dificil:
        return 'Difícil';
    }
  }

  static int contarCasasDadas(List<int> listaCasa) {
    int qtDada = 0;

    for (final int vlCasa in listaCasa) {
      if (vlCasa != 0) {
        qtDada++;
      }
    }

    return qtDada;
  }

  static bool verificarConflito(List<int> listaCasa, int indice) {
    final int vlAlvo = listaCasa[indice];

    if (vlAlvo == 0) {
      return false;
    }

    final int nrLinha = indice ~/ qtLado;
    final int nrColuna = indice % qtLado;
    final int nrBlocoLinha = nrLinha ~/ 3;
    final int nrBlocoColuna = nrColuna ~/ 3;

    for (int indiceOutro = 0; indiceOutro < qtTotalCasa; indiceOutro++) {
      if (indiceOutro == indice || listaCasa[indiceOutro] != vlAlvo) {
        continue;
      }

      final int nrOutraLinha = indiceOutro ~/ qtLado;
      final int nrOutraColuna = indiceOutro % qtLado;
      final bool mesmaLinha = nrOutraLinha == nrLinha;
      final bool mesmaColuna = nrOutraColuna == nrColuna;
      final bool mesmoBloco = (nrOutraLinha ~/ 3) == nrBlocoLinha && (nrOutraColuna ~/ 3) == nrBlocoColuna;

      if (mesmaLinha || mesmaColuna || mesmoBloco) {
        return true;
      }
    }

    return false;
  }

  static Set<int> listarIndicesConflito(List<int> listaCasa) {
    final Set<int> listaConflito = <int>{};

    for (int indice = 0; indice < qtTotalCasa; indice++) {
      if (verificarConflito(listaCasa, indice)) {
        listaConflito.add(indice);
      }
    }

    return listaConflito;
  }

  static bool verificarResolvido(List<int> listaCasa) {
    if (listaCasa.length != qtTotalCasa) {
      return false;
    }

    for (int indice = 0; indice < qtTotalCasa; indice++) {
      final int vlCasa = listaCasa[indice];

      if (vlCasa < 1 || vlCasa > 9) {
        return false;
      }

      if (verificarConflito(listaCasa, indice)) {
        return false;
      }
    }

    return true;
  }
}
