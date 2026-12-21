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

    test('ajusta encaixe centralizando, respeitando bordas e cobrindo célula tocada', () {
      final List<int> listaCelula = BlocosRegras.criarTabuleiroVazio();
      final PecaBloco pecaQuadradoGrande = BlocosRegras.criarPeca(BlocosRegras.listaFormato[8], 0);
      final PosicaoBloco? origemCentro = BlocosRegras.buscarMelhorOrigemEncaixe(listaCelula, pecaQuadradoGrande, 4, 4);

      expect(origemCentro?.nrLinha, 3);
      expect(origemCentro?.nrColuna, 3);

      final PosicaoBloco? origemBorda = BlocosRegras.buscarMelhorOrigemEncaixe(listaCelula, pecaQuadradoGrande, 7, 7);

      expect(origemBorda?.nrLinha, 5);
      expect(origemBorda?.nrColuna, 5);

      listaCelula[0] = 1;
      listaCelula[1] = 1;
      listaCelula[8] = 1;
      final PecaBloco pecaLinha = BlocosRegras.criarPeca(BlocosRegras.listaFormato[3], 2);
      final PosicaoBloco? origemAjustada = BlocosRegras.buscarMelhorOrigemEncaixe(listaCelula, pecaLinha, 0, 4);

      expect(origemAjustada?.nrLinha, 0);
      expect(origemAjustada?.nrColuna, 3);

      listaCelula[2] = 1;
      listaCelula[3] = 1;
      listaCelula[4] = 1;
      expect(BlocosRegras.buscarMelhorOrigemEncaixe(listaCelula, pecaLinha, 0, 3), isNull);
    });

    test('calcula origem exata pelo centro visual da peça arrastada', () {
      final List<int> listaCelula = BlocosRegras.criarTabuleiroVazio();
      final PecaBloco pecaBarraQuatro = BlocosRegras.criarPeca(BlocosRegras.listaFormato[5], 1);
      final PecaBloco pecaQuadradoTres = BlocosRegras.criarPeca(BlocosRegras.listaFormato[8], 2);
      const double vlTamanhoCelula = 40.0;

      final PosicaoBloco? origemBarra = BlocosRegras.calcularOrigemPorCentro(listaCelula, pecaBarraQuatro, 160.0, 20.0, vlTamanhoCelula);

      expect(origemBarra?.nrLinha, 0);
      expect(origemBarra?.nrColuna, 2);

      final PosicaoBloco? origemQuadrado = BlocosRegras.calcularOrigemPorCentro(listaCelula, pecaQuadradoTres, 140.0, 140.0, vlTamanhoCelula);

      expect(origemQuadrado?.nrLinha, 2);
      expect(origemQuadrado?.nrColuna, 2);

      expect(BlocosRegras.calcularOrigemPorCentro(listaCelula, pecaQuadradoTres, -120.0, 140.0, vlTamanhoCelula), isNull);
    });

    test('limpa linha e coluna simultaneamente e aplica pontuação quadrática', () {
      final List<int> listaCelula = BlocosRegras.criarTabuleiroVazio();

      for (int indice = 1; indice < BlocosRegras.qtLado; indice++) {
        listaCelula[indice] = 0;
        listaCelula[indice * BlocosRegras.qtLado] = 1;
      }

      final PecaBloco pecaUnitaria = BlocosRegras.criarPeca(BlocosRegras.listaFormato[0], 3);
      final Set<int> listaPreviaLimpeza = BlocosRegras.calcularIndicesLimpezaPrevia(listaCelula, pecaUnitaria, 0, 0);

      expect(listaPreviaLimpeza.length, 15);
      expect(listaPreviaLimpeza.contains(0), isTrue);
      expect(listaPreviaLimpeza.contains(7), isTrue);
      expect(listaPreviaLimpeza.contains(56), isTrue);

      final ResultadoEncaixeBlocos resultado = BlocosRegras.encaixarPeca(listaCelula, pecaUnitaria, 0, 0);

      expect(resultado.qtLinhaLimpa, 2);
      expect(resultado.vlPontuacaoGanha, 1 + 2 * 2 * 10);
      expect(resultado.listaCelulaComPeca[0], 3);
      expect(resultado.listaIndiceLimpo.contains(0), isTrue);
      expect(resultado.listaIndiceLimpo.contains(7), isTrue);
      expect(resultado.listaIndiceLimpo.contains(56), isTrue);
      expect(resultado.listaIndiceLimpo.length, 15);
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
