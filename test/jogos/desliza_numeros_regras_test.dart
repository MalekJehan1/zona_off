import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/desliza_numeros/desliza_numeros_regras.dart';

void main() {
  group('DeslizaNumerosRegras', () {
    test('embaralha tabuleiros 3x3 a 8x8 sempre solúveis e não resolvidos', () {
      final Random aleatorio = Random(42);

      for (int qtLado = 3; qtLado <= 8; qtLado++) {
        final List<int> listaPeca = DeslizaNumerosRegras.embaralharTabuleiro(qtLado, aleatorio: aleatorio);

        expect(listaPeca.length, qtLado * qtLado);
        expect(DeslizaNumerosRegras.verificarSoluvel(listaPeca, qtLado), isTrue);
        expect(DeslizaNumerosRegras.verificarResolvido(listaPeca), isFalse);
      }
    });

    test('desliza fileira inteira na mesma linha ou coluna do vazio', () {
      final List<int> inicial = <int>[1, 2, 3, 4, 5, 6, 7, 8, 0];

      expect(DeslizaNumerosRegras.verificarPodeDeslizar(inicial, 6, 3), isTrue);
      expect(DeslizaNumerosRegras.verificarPodeDeslizar(inicial, 2, 3), isTrue);
      expect(DeslizaNumerosRegras.verificarPodeDeslizar(inicial, 4, 3), isFalse);

      final List<int> aposLinha = DeslizaNumerosRegras.deslizarFileira(inicial, 6, 3);
      expect(aposLinha, <int>[1, 2, 3, 4, 5, 6, 0, 7, 8]);

      final List<int> aposColuna = DeslizaNumerosRegras.deslizarFileira(inicial, 2, 3);
      expect(aposColuna, <int>[1, 2, 0, 4, 5, 3, 7, 8, 6]);
    });

    test('identifica tabuleiro resolvido, peça no lugar e formata tempo', () {
      final List<int> resolvido = DeslizaNumerosRegras.criarTabuleiroResolvido(3);

      expect(DeslizaNumerosRegras.verificarResolvido(resolvido), isTrue);
      expect(DeslizaNumerosRegras.verificarPecaNoLugar(1, 0), isTrue);
      expect(DeslizaNumerosRegras.verificarPecaNoLugar(2, 0), isFalse);
      expect(DeslizaNumerosRegras.verificarPecaNoLugar(0, 8), isFalse);
      expect(DeslizaNumerosRegras.formatarTempo(0), '0:00');
      expect(DeslizaNumerosRegras.formatarTempo(65), '1:05');
    });
  });
}
