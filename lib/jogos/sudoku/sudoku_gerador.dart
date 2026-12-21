import 'dart:math';

import 'package:zona_off/jogos/sudoku/sudoku_regras.dart';

class SudokuPartidaGerada {
  final List<int> listaDada;
  final List<int> listaSolucao;

  const SudokuPartidaGerada({required this.listaDada, required this.listaSolucao});
}

class SudokuGerador {
  const SudokuGerador._();

  static const int _vlMascaraCompleta = 0x1FF;

  static SudokuPartidaGerada gerarPartida(DificuldadeSudoku dificuldade, {int? nrSemente}) {
    final Random gerador = nrSemente == null ? Random() : Random(nrSemente);
    final int qtAlvo = SudokuRegras.buscarQuantidadeDada(dificuldade);

    for (int tentativa = 0; tentativa < 200; tentativa++) {
      final List<int> listaSolucao = _gerarTabuleiroCompleto(gerador);
      final List<int> listaDada = List<int>.from(listaSolucao);
      final List<int> listaOrdem = List<int>.generate(SudokuRegras.qtTotalCasa, (int indice) {
        return indice;
      });

      _embaralharLista(listaOrdem, gerador);

      int qtAtual = SudokuRegras.qtTotalCasa;

      for (final int indice in listaOrdem) {
        if (qtAtual <= qtAlvo) {
          break;
        }

        final int vlAnterior = listaDada[indice];
        listaDada[indice] = 0;

        if (contarSolucoes(listaDada, vlLimite: 2) == 1) {
          qtAtual--;
        } else {
          listaDada[indice] = vlAnterior;
        }
      }

      if (qtAtual == qtAlvo) {
        return SudokuPartidaGerada(
          listaDada: listaDada,
          listaSolucao: listaSolucao,
        );
      }
    }

    throw StateError('Não foi possível gerar Sudoku único para $dificuldade');
  }

  static int contarSolucoes(List<int> listaTabuleiro, {int vlLimite = 2}) {
    final List<int> listaCopia = List<int>.from(listaTabuleiro);
    final List<int> listaMascaraLinha = List<int>.filled(9, 0);
    final List<int> listaMascaraColuna = List<int>.filled(9, 0);
    final List<int> listaMascaraBloco = List<int>.filled(9, 0);

    for (int indice = 0; indice < SudokuRegras.qtTotalCasa; indice++) {
      final int vlCasa = listaCopia[indice];

      if (vlCasa == 0) {
        continue;
      }

      final int nrLinha = indice ~/ 9;
      final int nrColuna = indice % 9;
      final int nrBloco = (nrLinha ~/ 3) * 3 + (nrColuna ~/ 3);
      final int vlBit = 1 << (vlCasa - 1);

      if ((listaMascaraLinha[nrLinha] & vlBit) != 0 || (listaMascaraColuna[nrColuna] & vlBit) != 0 || (listaMascaraBloco[nrBloco] & vlBit) != 0) {
        return 0;
      }

      listaMascaraLinha[nrLinha] |= vlBit;
      listaMascaraColuna[nrColuna] |= vlBit;
      listaMascaraBloco[nrBloco] |= vlBit;
    }

    return _resolverComLimite(listaCopia, listaMascaraLinha, listaMascaraColuna, listaMascaraBloco, vlLimite);
  }

  static int _resolverComLimite(List<int> listaCasa, List<int> listaMascaraLinha, List<int> listaMascaraColuna, List<int> listaMascaraBloco, int vlLimite) {
    int melhorIndice = -1;
    int vlMelhorMascara = 0;
    int qtMenorOpcao = 10;

    for (int indice = 0; indice < SudokuRegras.qtTotalCasa; indice++) {
      if (listaCasa[indice] != 0) {
        continue;
      }

      final int nrLinha = indice ~/ 9;
      final int nrColuna = indice % 9;
      final int nrBloco = (nrLinha ~/ 3) * 3 + (nrColuna ~/ 3);
      final int vlUsados = listaMascaraLinha[nrLinha] | listaMascaraColuna[nrColuna] | listaMascaraBloco[nrBloco];
      final int vlDisponiveis = _vlMascaraCompleta & (~vlUsados);

      if (vlDisponiveis == 0) {
        return 0;
      }

      final int qtOpcao = _contarBits(vlDisponiveis);

      if (qtOpcao < qtMenorOpcao) {
        qtMenorOpcao = qtOpcao;
        melhorIndice = indice;
        vlMelhorMascara = vlDisponiveis;

        if (qtOpcao == 1) {
          break;
        }
      }
    }

    if (melhorIndice == -1) {
      return 1;
    }

    final int nrLinha = melhorIndice ~/ 9;
    final int nrColuna = melhorIndice % 9;
    final int nrBloco = (nrLinha ~/ 3) * 3 + (nrColuna ~/ 3);
    int qtSolucao = 0;

    for (int nrDigito = 1; nrDigito <= 9; nrDigito++) {
      final int vlBit = 1 << (nrDigito - 1);

      if ((vlMelhorMascara & vlBit) == 0) {
        continue;
      }

      listaCasa[melhorIndice] = nrDigito;
      listaMascaraLinha[nrLinha] |= vlBit;
      listaMascaraColuna[nrColuna] |= vlBit;
      listaMascaraBloco[nrBloco] |= vlBit;

      qtSolucao += _resolverComLimite(listaCasa, listaMascaraLinha, listaMascaraColuna, listaMascaraBloco, vlLimite - qtSolucao);

      listaCasa[melhorIndice] = 0;
      listaMascaraLinha[nrLinha] &= ~vlBit;
      listaMascaraColuna[nrColuna] &= ~vlBit;
      listaMascaraBloco[nrBloco] &= ~vlBit;

      if (qtSolucao >= vlLimite) {
        return qtSolucao;
      }
    }

    return qtSolucao;
  }

  static List<int> _gerarTabuleiroCompleto(Random gerador) {
    final List<int> listaCasa = List<int>.filled(SudokuRegras.qtTotalCasa, 0);
    final List<int> listaMascaraLinha = List<int>.filled(9, 0);
    final List<int> listaMascaraColuna = List<int>.filled(9, 0);
    final List<int> listaMascaraBloco = List<int>.filled(9, 0);

    _preencherAleatorio(listaCasa, listaMascaraLinha, listaMascaraColuna, listaMascaraBloco, 0, gerador);

    return listaCasa;
  }

  static bool _preencherAleatorio(
    List<int> listaCasa,
    List<int> listaMascaraLinha,
    List<int> listaMascaraColuna,
    List<int> listaMascaraBloco,
    int indice,
    Random gerador,
  ) {
    if (indice == SudokuRegras.qtTotalCasa) {
      return true;
    }

    final int nrLinha = indice ~/ 9;
    final int nrColuna = indice % 9;
    final int nrBloco = (nrLinha ~/ 3) * 3 + (nrColuna ~/ 3);
    final List<int> listaDigito = <int>[1, 2, 3, 4, 5, 6, 7, 8, 9];

    _embaralharLista(listaDigito, gerador);

    for (final int nrDigito in listaDigito) {
      final int vlBit = 1 << (nrDigito - 1);

      if ((listaMascaraLinha[nrLinha] & vlBit) != 0 || (listaMascaraColuna[nrColuna] & vlBit) != 0 || (listaMascaraBloco[nrBloco] & vlBit) != 0) {
        continue;
      }

      listaCasa[indice] = nrDigito;
      listaMascaraLinha[nrLinha] |= vlBit;
      listaMascaraColuna[nrColuna] |= vlBit;
      listaMascaraBloco[nrBloco] |= vlBit;

      if (_preencherAleatorio(listaCasa, listaMascaraLinha, listaMascaraColuna, listaMascaraBloco, indice + 1, gerador)) {
        return true;
      }

      listaCasa[indice] = 0;
      listaMascaraLinha[nrLinha] &= ~vlBit;
      listaMascaraColuna[nrColuna] &= ~vlBit;
      listaMascaraBloco[nrBloco] &= ~vlBit;
    }

    return false;
  }

  static void _embaralharLista(List<int> lista, Random gerador) {
    for (int indice = lista.length - 1; indice > 0; indice--) {
      final int indiceTroca = gerador.nextInt(indice + 1);
      final int vlAtual = lista[indice];

      lista[indice] = lista[indiceTroca];
      lista[indiceTroca] = vlAtual;
    }
  }

  static int _contarBits(int vlMascara) {
    int qtBit = 0;
    int vlAtual = vlMascara;

    while (vlAtual != 0) {
      vlAtual &= vlAtual - 1;
      qtBit++;
    }

    return qtBit;
  }
}
