import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/blocos/blocos_regras.dart';

void main() {
  group('BlocosRegras', () {
    test('mantém tabuleiro 8x8 vazio, 14 formatos e bandeja com no máximo um 3x3', () {
      final List<int> listaCelula = BlocosRegras.criarTabuleiroVazio();
      final Random aleatorio = Random(7);

      expect(listaCelula.length, 64);
      expect(listaCelula.every((int vlCelula) => vlCelula == -1), isTrue);
      expect(BlocosRegras.listaFormato.length, 14);

      for (int rodada = 0; rodada < 200; rodada++) {
        final List<PecaBloco?> listaPeca = BlocosRegras.sortearBandeja(aleatorio: aleatorio);
        int qtQuadradoGrande = 0;

        expect(listaPeca.length, 3);

        for (final PecaBloco? peca in listaPeca) {
          expect(peca, isNotNull);

          if (peca!.listaPosicao.length == 9) {
            qtQuadradoGrande++;
          }
        }

        expect(qtQuadradoGrande, lessThanOrEqualTo(1));
      }
    });

    test('valida limites e ocupação ao encaixar peça e calcular prévia', () {
      final List<int> listaCelula = BlocosRegras.criarTabuleiroVazio();
      final PecaBloco pecaLinha = BlocosRegras.criarPeca(BlocosRegras.listaFormato[3], 2);

      expect(BlocosRegras.verificarPecaCabe(listaCelula, pecaLinha, 0, 5), isTrue);
      expect(BlocosRegras.verificarPecaCabe(listaCelula, pecaLinha, 0, 6), isFalse);
      expect(BlocosRegras.calcularIndicesPrevia(listaCelula, pecaLinha, 0, 5), <int>{5, 6, 7});
      expect(BlocosRegras.calcularIndicesPrevia(listaCelula, pecaLinha, 0, 6), isEmpty);

      listaCelula[6] = 1;
      expect(BlocosRegras.verificarPecaCabe(listaCelula, pecaLinha, 0, 5), isFalse);
    });

    test('limpa linha e coluna simultaneamente e aplica pontuação quadrática', () {
      final List<int> listaCelula = BlocosRegras.criarTabuleiroVazio();

      for (int indice = 1; indice < BlocosRegras.qtLado; indice++) {
        listaCelula[indice] = 0;
        listaCelula[indice * BlocosRegras.qtLado] = 1;
      }

      final PecaBloco pecaUnitaria = BlocosRegras.criarPeca(BlocosRegras.listaFormato[0], 3);
      final ResultadoEncaixeBlocos resultado = BlocosRegras.encaixarPeca(listaCelula, pecaUnitaria, 0, 0);

      expect(resultado.qtLinhaLimpa, 2);
      expect(resultado.vlPontuacaoGanha, 1 + 2 * 2 * 10);
      expect(resultado.listaCelula.every((int vlCelula) => vlCelula == -1), isTrue);
    });

    test('detecta fim de jogo quando nenhuma peça restante cabe', () {
      final List<int> listaCheia = List<int>.filled(BlocosRegras.qtTotalCelula, 0);
      final PecaBloco pecaQuadrado = BlocosRegras.criarPeca(BlocosRegras.listaFormato[7], 1);

      expect(BlocosRegras.verificarFimDeJogo(listaCheia, <PecaBloco?>[pecaQuadrado, null, null]), isTrue);

      listaCheia[0] = -1;
      expect(BlocosRegras.verificarFimDeJogo(listaCheia, <PecaBloco?>[pecaQuadrado, null, null]), isTrue);

      listaCheia[1] = -1;
      listaCheia[8] = -1;
      listaCheia[9] = -1;
      expect(BlocosRegras.verificarFimDeJogo(listaCheia, <PecaBloco?>[pecaQuadrado, null, null]), isFalse);
    });
  });
}
