import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/cobrinha/cobrinha_regras.dart';

void main() {
  group('CobrinhaRegras', () {
    test('cria corpo inicial no centro e sorteia comida apenas em célula livre', () {
      final List<PosicaoCobrinha> listaCorpo = CobrinhaRegras.criarCorpoInicial();
      final Random gerador = Random(42);

      expect(listaCorpo, const <PosicaoCobrinha>[
        PosicaoCobrinha(
          nrLinha: 7,
          nrColuna: 7,
        ),
        PosicaoCobrinha(
          nrLinha: 7,
          nrColuna: 6,
        ),
        PosicaoCobrinha(
          nrLinha: 7,
          nrColuna: 5,
        ),
      ]);

      for (int rodada = 0; rodada < 100; rodada++) {
        final PosicaoCobrinha? comida = CobrinhaRegras.sortearPosicaoComida(listaCorpo, gerador: gerador);

        expect(comida, isNotNull);
        expect(listaCorpo.contains(comida), isFalse);
      }
    });

    test('mantém fila de direção de até 2 comandos e bloqueia inversão de 180 graus', () {
      List<DirecaoCobrinha> listaFila = const <DirecaoCobrinha>[];

      listaFila = CobrinhaRegras.enfileirarDirecao(DirecaoCobrinha.direita, listaFila, DirecaoCobrinha.esquerda);
      expect(listaFila, isEmpty);

      listaFila = CobrinhaRegras.enfileirarDirecao(DirecaoCobrinha.direita, listaFila, DirecaoCobrinha.direita);
      expect(listaFila, isEmpty);

      listaFila = CobrinhaRegras.enfileirarDirecao(DirecaoCobrinha.direita, listaFila, DirecaoCobrinha.cima);
      listaFila = CobrinhaRegras.enfileirarDirecao(DirecaoCobrinha.direita, listaFila, DirecaoCobrinha.baixo);
      expect(listaFila, const <DirecaoCobrinha>[DirecaoCobrinha.cima]);

      listaFila = CobrinhaRegras.enfileirarDirecao(DirecaoCobrinha.direita, listaFila, DirecaoCobrinha.esquerda);
      listaFila = CobrinhaRegras.enfileirarDirecao(DirecaoCobrinha.direita, listaFila, DirecaoCobrinha.baixo);
      expect(listaFila, const <DirecaoCobrinha>[DirecaoCobrinha.cima, DirecaoCobrinha.esquerda]);
    });

    test('come comida, cresce, soma 10 pontos e acelera até o piso de 85 ms', () {
      final List<PosicaoCobrinha> listaCorpo = CobrinhaRegras.criarCorpoInicial();
      const PosicaoCobrinha comida = PosicaoCobrinha(nrLinha: 7, nrColuna: 8);
      final ResultadoPassoCobrinha resultado = CobrinhaRegras.avancarPasso(
        listaCorpo,
        DirecaoCobrinha.direita,
        const <DirecaoCobrinha>[],
        comida,
        gerador: Random(7),
      );

      expect(resultado.colidiu, isFalse);
      expect(resultado.comeuComida, isTrue);
      expect(resultado.vlPontuacaoGanha, 10);
      expect(resultado.listaCorpo.length, 4);
      expect(resultado.listaCorpo.first, comida);
      expect(resultado.posicaoComida, isNotNull);
      expect(resultado.listaCorpo.contains(resultado.posicaoComida), isFalse);

      expect(CobrinhaRegras.calcularIntervaloMs(0), 140);
      expect(CobrinhaRegras.calcularIntervaloMs(10), 120);
      expect(CobrinhaRegras.calcularIntervaloMs(50), 85);
    });

    test('detecta colisão na parede, no próprio corpo e vitória ao preencher tudo', () {
      const List<PosicaoCobrinha> listaParede = <PosicaoCobrinha>[
        PosicaoCobrinha(
          nrLinha: 0,
          nrColuna: 13,
        ),
        PosicaoCobrinha(
          nrLinha: 0,
          nrColuna: 12,
        ),
      ];
      final ResultadoPassoCobrinha resultadoParede = CobrinhaRegras.avancarPasso(listaParede, DirecaoCobrinha.direita, const <DirecaoCobrinha>[], null);

      expect(resultadoParede.colidiu, isTrue);

      const List<PosicaoCobrinha> listaVolta = <PosicaoCobrinha>[
        PosicaoCobrinha(
          nrLinha: 2,
          nrColuna: 2,
        ),
        PosicaoCobrinha(
          nrLinha: 2,
          nrColuna: 3,
        ),
        PosicaoCobrinha(
          nrLinha: 3,
          nrColuna: 3,
        ),
        PosicaoCobrinha(
          nrLinha: 3,
          nrColuna: 2,
        ),
        PosicaoCobrinha(
          nrLinha: 3,
          nrColuna: 1,
        ),
      ];

      final ResultadoPassoCobrinha resultadoCorpo = CobrinhaRegras.avancarPasso(listaVolta, DirecaoCobrinha.baixo, const <DirecaoCobrinha>[], null);

      expect(resultadoCorpo.colidiu, isTrue);

      final List<PosicaoCobrinha> listaQuaseCheia = <PosicaoCobrinha>[];

      for (int nrLinha = 0; nrLinha < CobrinhaRegras.qtLado; nrLinha++) {
        for (int nrColuna = 0; nrColuna < CobrinhaRegras.qtLado; nrColuna++) {
          if (nrLinha == 0 && nrColuna == 0) {
            continue;
          }

          listaQuaseCheia.add(
            PosicaoCobrinha(
              nrLinha: nrLinha,
              nrColuna: nrColuna,
            ),
          );
        }
      }

      final ResultadoPassoCobrinha resultadoVitoria = CobrinhaRegras.avancarPasso(
        listaQuaseCheia,
        DirecaoCobrinha.esquerda,
        const <DirecaoCobrinha>[],
        const PosicaoCobrinha(
          nrLinha: 0,
          nrColuna: 0,
        ),
      );

      expect(resultadoVitoria.colidiu, isFalse);
      expect(resultadoVitoria.venceu, isTrue);
      expect(resultadoVitoria.posicaoComida, isNull);
    });
  });
}
