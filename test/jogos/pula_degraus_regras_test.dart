import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/pula_degraus/pula_degraus_regras.dart';

void main() {
  group('PulaDegrausRegras', () {
    test('gera degraus iniciais com base larga e espaçamento alcançável', () {
      final Random sorteio = Random(7);
      final List<DegrauPula> listaDegrau = PulaDegrausRegras.criarDegrausIniciais(sorteio);

      expect(listaDegrau.isNotEmpty, isTrue);
      expect(listaDegrau.first.vlLargura, PulaDegrausRegras.vlLarguraArea);
      expect(listaDegrau.first.tipo, TipoDegrauPula.fixo);

      for (int indice = 1; indice < listaDegrau.length; indice++) {
        final double vlDiferencaY = listaDegrau[indice - 1].vlY - listaDegrau[indice].vlY;

        expect(vlDiferencaY > 0.0, isTrue);
        expect(vlDiferencaY <= PulaDegrausRegras.vlEspacoVerticalMaximo, isTrue);
      }
    });

    test('aplica wrap-around nas bordas laterais', () {
      expect(PulaDegrausRegras.contornarBordaX(-0.15), closeTo(0.85, 0.0001));
      expect(PulaDegrausRegras.contornarBordaX(1.2), closeTo(0.2, 0.0001));
      expect(PulaDegrausRegras.contornarBordaX(0.5), closeTo(0.5, 0.0001));
    });

    test('detecta pouso em degrau fixo, mola e frágil usando colisão contínua', () {
      final Random sorteio = Random(1);
      final List<DegrauPula> listaBase = <DegrauPula>[
        const DegrauPula(
          idDegrau: 1,
          vlX: 0.4,
          vlY: 0.8,
          vlLargura: 0.21,
          vlAltura: 0.032,
          tipo: TipoDegrauPula.mola,
          vlVelocidadeX: 0.0,
        ),
      ];

      final ResultadoQuadroPula resultadoMola = PulaDegrausRegras.avancarQuadro(
        listaDegrau: listaBase,
        vlJogadorX: 0.5,
        vlJogadorY: 0.8 - PulaDegrausRegras.vlRaioJogador - 0.005,
        vlVelocidadeY: 0.8,
        vlAlturaMaxima: 0.0,
        idProximoDegrau: 2,
        vlDeltaTempo: 0.02,
        sorteio: sorteio,
      );

      expect(resultadoMola.pulouMola, isTrue);
      expect(resultadoMola.vlVelocidadeY, PulaDegrausRegras.vlImpulsoMola);

      final List<DegrauPula> listaFragil = <DegrauPula>[
        const DegrauPula(
          idDegrau: 2,
          vlX: 0.4,
          vlY: 0.8,
          vlLargura: 0.21,
          vlAltura: 0.032,
          tipo: TipoDegrauPula.fragil,
          vlVelocidadeX: 0.0,
        ),
      ];

      final ResultadoQuadroPula resultadoFragil = PulaDegrausRegras.avancarQuadro(
        listaDegrau: listaFragil,
        vlJogadorX: 0.5,
        vlJogadorY: 0.8 - PulaDegrausRegras.vlRaioJogador - 0.005,
        vlVelocidadeY: 0.8,
        vlAlturaMaxima: 0.0,
        idProximoDegrau: 3,
        vlDeltaTempo: 0.02,
        sorteio: sorteio,
      );

      expect(resultadoFragil.quebrouDegrau, isTrue);
      expect(resultadoFragil.vlVelocidadeY, PulaDegrausRegras.vlImpulsoPulo);
      expect(resultadoFragil.listaDegrau, isEmpty);
      expect(resultadoFragil.vlPosicaoXQuebrado, isNotNull);
    });

    test('move degrau móvel, rola câmera ao subir e detecta queda', () {
      final Random sorteio = Random(13);
      final List<DegrauPula> listaMovel = <DegrauPula>[
        const DegrauPula(
          idDegrau: 1,
          vlX: 0.2,
          vlY: 0.9,
          vlLargura: 0.21,
          vlAltura: 0.032,
          tipo: TipoDegrauPula.movel,
          vlVelocidadeX: 0.3,
        ),
      ];

      final ResultadoQuadroPula resultadoSubida = PulaDegrausRegras.avancarQuadro(
        listaDegrau: listaMovel,
        vlJogadorX: 0.5,
        vlJogadorY: 0.4,
        vlVelocidadeY: -1.0,
        vlAlturaMaxima: 0.0,
        idProximoDegrau: 2,
        vlDeltaTempo: 0.02,
        sorteio: sorteio,
      );

      expect(resultadoSubida.vlAlturaMaxima > 0.0, isTrue);
      expect(resultadoSubida.vlPontuacao > 0, isTrue);
      expect(resultadoSubida.listaDegrau.first.vlX > 0.2, isTrue);
      expect(resultadoSubida.listaDegrau.length > 1, isTrue);

      final ResultadoQuadroPula resultadoQueda = PulaDegrausRegras.avancarQuadro(
        listaDegrau: const <DegrauPula>[],
        vlJogadorX: 0.5,
        vlJogadorY: PulaDegrausRegras.vlAlturaArea + PulaDegrausRegras.vlRaioJogador + 0.05,
        vlVelocidadeY: 1.0,
        vlAlturaMaxima: 2.0,
        idProximoDegrau: 10,
        vlDeltaTempo: 0.02,
        sorteio: sorteio,
      );

      expect(resultadoQueda.fimDeJogo, isTrue);
    });
  });
}
