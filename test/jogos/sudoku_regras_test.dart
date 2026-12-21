import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/sudoku/sudoku_gerador.dart';
import 'package:zona_off/jogos/sudoku/sudoku_regras.dart';

void main() {
  group('SudokuRegras e SudokuGerador', () {
    test('detecta conflitos em linha, coluna e bloco 3x3', () {
      final List<int> listaCasa = List<int>.filled(81, 0);
      listaCasa[0] = 5;
      listaCasa[4] = 5;
      expect(SudokuRegras.verificarConflito(listaCasa, 0), isTrue);
      expect(SudokuRegras.verificarConflito(listaCasa, 4), isTrue);

      listaCasa[4] = 0;
      listaCasa[9] = 5;
      expect(SudokuRegras.verificarConflito(listaCasa, 0), isTrue);

      listaCasa[9] = 0;
      listaCasa[10] = 5;
      expect(SudokuRegras.verificarConflito(listaCasa, 0), isTrue);
      expect(SudokuRegras.verificarResolvido(listaCasa), isFalse);
    });

    test('gera 20 jogos únicos por dificuldade com quantidade exata de casas dadas', () {
      for (final DificuldadeSudoku dificuldade in DificuldadeSudoku.values) {
        final int qtEsperada = SudokuRegras.buscarQuantidadeDada(dificuldade);

        for (int indice = 0; indice < 20; indice++) {
          final SudokuPartidaGerada partida = SudokuGerador.gerarPartida(dificuldade, nrSemente: 100 + indice);

          expect(SudokuRegras.contarCasasDadas(partida.listaDada), qtEsperada);
          expect(SudokuRegras.verificarResolvido(partida.listaSolucao), isTrue);
          expect(
            SudokuGerador.contarSolucoes(
              partida.listaDada,
              vlLimite: 2,
            ),
            1,
          );
        }
      }
    });
  });
}
