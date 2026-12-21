import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_regras.dart';

void main() {
  group('HexagonosRegras', () {
    test('monta grade hexagonal raio 4 com 61 células e 27 linhas nos 3 eixos', () {
      expect(HexagonosRegras.listaCoordenadaTabuleiro.length, 61);
      expect(HexagonosRegras.listaLinhaTabuleiro.length, 27);
      expect(HexagonosRegras.criarTabuleiroVazio().length, 61);

      for (int indice = 0; indice < HexagonosRegras.listaCoordenadaTabuleiro.length; indice++) {
        final CoordenadaHexagono coordenada = HexagonosRegras.listaCoordenadaTabuleiro[indice];

        expect(HexagonosRegras.verificarDentroTabuleiro(coordenada.nrQ, coordenada.nrR), isTrue);
        expect(HexagonosRegras.buscarIndicePorCoordenada(coordenada), indice);
      }

      expect(HexagonosRegras.verificarDentroTabuleiro(5, 0), isFalse);
      expect(HexagonosRegras.verificarDentroTabuleiro(3, 3), isFalse);
    });

    test('calcula pixel para axial e volta com cube round em todas as 61 células', () {
      const double vlRaioHexagono = 22.0;

      for (final CoordenadaHexagono coordenada in HexagonosRegras.listaCoordenadaTabuleiro) {
        final PontoHexagono centro = HexagonosRegras.calcularPixelPorCoordenada(coordenada, vlRaioHexagono);
        final CoordenadaHexagono convertida = HexagonosRegras.calcularCoordenadaPorPixel(centro.vlX, centro.vlY, vlRaioHexagono);

        expect(convertida, coordenada);
      }
    });

    test('sorteia bandeja com 3 peças e limita linhas retas de 4 células', () {
      final Random aleatorio = Random(42);

      for (int nrRodada = 0; nrRodada < 40; nrRodada++) {
        final List<PecaHexagono?> listaPeca = HexagonosRegras.sortearBandeja(
          aleatorio: aleatorio,
        );

        int qtLinhaGrande = 0;

        expect(listaPeca.length, 3);

        for (final PecaHexagono? peca in listaPeca) {
          expect(peca, isNotNull);
          expect(peca!.cdCor >= 0 && peca.cdCor < HexagonosRegras.qtCor, isTrue);

          if (peca.listaCoordenada.length == 4) {
            final int nrQ = peca.listaCoordenada.first.nrQ;
            final int nrR = peca.listaCoordenada.first.nrR;
            final int nrS = peca.listaCoordenada.first.nrS;
            final bool reta =
                peca.listaCoordenada.every((CoordenadaHexagono coordenada) => coordenada.nrQ == nrQ) ||
                peca.listaCoordenada.every((CoordenadaHexagono coordenada) => coordenada.nrR == nrR) ||
                peca.listaCoordenada.every((CoordenadaHexagono coordenada) => coordenada.nrS == nrS);

            if (reta) {
              qtLinhaGrande++;
            }
          }
        }

        expect(qtLinhaGrande <= 1, isTrue);
      }
    });

    test('verifica encaixe e busca melhor origem próxima', () {
      final List<int> listaCelula = HexagonosRegras.criarTabuleiroVazio();
      const PecaHexagono peca = PecaHexagono(
        listaCoordenada: <CoordenadaHexagono>[
          CoordenadaHexagono(
            nrQ: 0,
            nrR: 0,
          ),
          CoordenadaHexagono(
            nrQ: 1,
            nrR: 0,
          ),
        ],
        cdCor: 1,
      );

      expect(
        HexagonosRegras.verificarPecaCabe(
          listaCelula,
          peca,
          const CoordenadaHexagono(
            nrQ: 0,
            nrR: 0,
          ),
        ),
        isTrue,
      );

      expect(
        HexagonosRegras.verificarPecaCabe(
          listaCelula,
          peca,
          const CoordenadaHexagono(
            nrQ: 4,
            nrR: 0,
          ),
        ),
        isFalse,
      );

      final CoordenadaHexagono? melhor = HexagonosRegras.buscarMelhorOrigemEncaixe(
        listaCelula,
        peca,
        const CoordenadaHexagono(
          nrQ: 4,
          nrR: 0,
        ),
      );

      expect(
        melhor,
        const CoordenadaHexagono(
          nrQ: 3,
          nrR: 0,
        ),
      );
    });

    test('limpa linhas completas nos 3 eixos (q, r e s) e calcula combo', () {
      const PecaHexagono pecaUnica = PecaHexagono(
        listaCoordenada: <CoordenadaHexagono>[
          CoordenadaHexagono(
            nrQ: 0,
            nrR: 0,
          ),
        ],
        cdCor: 0,
      );

      const CoordenadaHexagono centro = CoordenadaHexagono(
        nrQ: 0,
        nrR: 0,
      );

      final int indiceCentro = HexagonosRegras.buscarIndicePorCoordenada(centro);
      final List<int> listaCelula = HexagonosRegras.criarTabuleiroVazio();

      for (int indice = 0; indice < HexagonosRegras.listaCoordenadaTabuleiro.length; indice++) {
        final CoordenadaHexagono coordenada = HexagonosRegras.listaCoordenadaTabuleiro[indice];

        if ((coordenada.nrQ == 0 || coordenada.nrR == 0 || coordenada.nrS == 0) && indice != indiceCentro) {
          listaCelula[indice] = 2;
        }
      }

      final Set<int> listaIndicePreviaLimpeza = HexagonosRegras.calcularIndicesLimpezaPrevia(listaCelula, pecaUnica, centro);
      final ResultadoEncaixeHexagonos resultado = HexagonosRegras.encaixarPeca(listaCelula, pecaUnica, centro);

      expect(resultado.qtLinhaLimpa, 3);
      expect(resultado.vlPontuacaoGanha, 1 + 90);
      expect(listaIndicePreviaLimpeza, resultado.listaIndiceLimpo);
      expect(resultado.listaCelula[indiceCentro], -1);
      expect(resultado.listaCelula.every((int valor) => valor == -1), isTrue);
    });

    test('detecta fim de jogo e valida integridade da partida salva', () {
      final List<int> listaCheia = List<int>.filled(HexagonosRegras.qtTotalCelula, 0);
      const PecaHexagono pecaUnica = PecaHexagono(
        listaCoordenada: <CoordenadaHexagono>[
          CoordenadaHexagono(
            nrQ: 0,
            nrR: 0,
          ),
        ],
        cdCor: 2,
      );

      const List<PecaHexagono?> listaPecaBandeja = <PecaHexagono?>[pecaUnica, null, null];

      expect(HexagonosRegras.verificarFimDeJogo(listaCheia, listaPecaBandeja), isTrue);
      expect(HexagonosRegras.verificarPartidaValida(listaCheia, listaPecaBandeja, 10), isFalse);

      final List<int> listaValida = List<int>.from(listaCheia);
      listaValida[0] = -1;

      expect(HexagonosRegras.verificarFimDeJogo(listaValida, listaPecaBandeja), isFalse);
      expect(HexagonosRegras.verificarPartidaValida(listaValida, listaPecaBandeja, 10), isTrue);
      expect(HexagonosRegras.verificarPartidaValida(listaValida, const <PecaHexagono?>[null, null, null], 10), isFalse);
      expect(HexagonosRegras.verificarPartidaValida(listaValida, listaPecaBandeja, -5), isFalse);
    });
  });
}
