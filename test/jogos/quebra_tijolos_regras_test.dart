import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/quebra_tijolos/quebra_tijolos_regras.dart';

void main() {
  group('QuebraTijolosRegras', () {
    test('limita raquete nas bordas e mantém bola presa antes do lançamento', () {
      expect(QuebraTijolosRegras.limitarRaqueteX(-0.5), QuebraTijolosRegras.vlLarguraRaquete * 0.5);
      expect(QuebraTijolosRegras.limitarRaqueteX(1.5), QuebraTijolosRegras.vlLarguraArea - QuebraTijolosRegras.vlLarguraRaquete * 0.5);

      final ResultadoQuadroQuebra resultado = QuebraTijolosRegras.avancarQuadro(
        nrFase: 1,
        listaTijolo: QuebraTijolosRegras.gerarFase(1),
        vlRaqueteX: 0.35,
        vlBolaX: 0.5,
        vlBolaY: 0.5,
        vlVelocidadeX: 0.0,
        vlVelocidadeY: -0.8,
        qtVida: QuebraTijolosRegras.qtVidaInicial,
        bolaPresa: true,
        vlDeltaTempo: 0.016,
      );

      expect(resultado.bolaPresa, isTrue);
      expect(resultado.vlBolaX, 0.35);
      expect(resultado.vlBolaY, QuebraTijolosRegras.calcularBolaPresaY());
    });

    test('gera fases determinísticas com padrões variados e aumento suave de velocidade', () {
      final List<TijoloQuebra> listaFaseUm = QuebraTijolosRegras.gerarFase(1);
      final List<TijoloQuebra> listaFaseUmRepetida = QuebraTijolosRegras.gerarFase(1);

      expect(listaFaseUm.length, listaFaseUmRepetida.length);
      expect(listaFaseUm.every((TijoloQuebra tijolo) => tijolo.qtResistencia == 1), isTrue);

      for (int nrFase = 1; nrFase <= 10; nrFase++) {
        final List<TijoloQuebra> listaFase = QuebraTijolosRegras.gerarFase(nrFase);

        expect(listaFase, isNotEmpty);

        if (nrFase >= 2) {
          expect(listaFase.any((TijoloQuebra tijolo) => tijolo.qtResistencia == 2), isTrue);
        }
      }

      expect(QuebraTijolosRegras.calcularVelocidadeBola(1), lessThan(QuebraTijolosRegras.calcularVelocidadeBola(5)));
      expect(QuebraTijolosRegras.calcularVelocidadeBola(50), 1.3);
    });

    test('rebate nas paredes e na raquete com ângulo proporcional ao impacto', () {
      final ResultadoQuadroQuebra resultadoParede = QuebraTijolosRegras.avancarQuadro(
        nrFase: 1,
        listaTijolo: const <TijoloQuebra>[],
        vlRaqueteX: 0.5,
        vlBolaX: QuebraTijolosRegras.vlRaioBola + 0.002,
        vlBolaY: 0.5,
        vlVelocidadeX: -0.6,
        vlVelocidadeY: -0.5,
        qtVida: 3,
        bolaPresa: false,
        vlDeltaTempo: 0.016,
      );

      expect(resultadoParede.rebotouParede, isTrue);
      expect(resultadoParede.vlVelocidadeX, greaterThan(0.0));

      final ResultadoQuadroQuebra resultadoRaquete = QuebraTijolosRegras.avancarQuadro(
        nrFase: 1,
        listaTijolo: const <TijoloQuebra>[],
        vlRaqueteX: 0.5,
        vlBolaX: 0.59,
        vlBolaY: QuebraTijolosRegras.vlRaqueteY - QuebraTijolosRegras.vlRaioBola - 0.002,
        vlVelocidadeX: 0.0,
        vlVelocidadeY: 0.8,
        qtVida: 3,
        bolaPresa: false,
        vlDeltaTempo: 0.016,
      );

      expect(resultadoRaquete.rebotouRaquete, isTrue);
      expect(resultadoRaquete.vlVelocidadeY, lessThan(0.0));
      expect(resultadoRaquete.vlVelocidadeX, greaterThan(0.0));
    });

    test('danifica tijolo de resistência 2, conclui fase com bônus e detecta fim de jogo', () {
      const TijoloQuebra tijoloForte = TijoloQuebra(vlX: 0.4, vlY: 0.4, vlLargura: 0.2, vlAltura: 0.06, qtResistencia: 2, cdCor: 0);

      final ResultadoQuadroQuebra resultadoDano = QuebraTijolosRegras.avancarQuadro(
        nrFase: 1,
        listaTijolo: const <TijoloQuebra>[tijoloForte],
        vlRaqueteX: 0.5,
        vlBolaX: 0.5,
        vlBolaY: 0.49,
        vlVelocidadeX: 0.0,
        vlVelocidadeY: -0.8,
        qtVida: 3,
        bolaPresa: false,
        vlDeltaTempo: 0.016,
      );

      expect(resultadoDano.acertouTijolo, isTrue);
      expect(resultadoDano.vlPontuacaoGanha, 5);
      expect(resultadoDano.listaTijolo.single.qtResistencia, 1);
      expect(resultadoDano.faseConcluida, isFalse);

      final ResultadoQuadroQuebra resultadoFaseConcluida = QuebraTijolosRegras.avancarQuadro(
        nrFase: 1,
        listaTijolo: resultadoDano.listaTijolo,
        vlRaqueteX: 0.5,
        vlBolaX: 0.5,
        vlBolaY: 0.49,
        vlVelocidadeX: 0.0,
        vlVelocidadeY: -0.8,
        qtVida: 3,
        bolaPresa: false,
        vlDeltaTempo: 0.016,
      );

      expect(resultadoFaseConcluida.faseConcluida, isTrue);
      expect(resultadoFaseConcluida.vlPontuacaoGanha, QuebraTijolosRegras.vlPontosDestruir + QuebraTijolosRegras.vlBonusFase);

      final ResultadoQuadroQuebra resultadoFim = QuebraTijolosRegras.avancarQuadro(
        nrFase: 1,
        listaTijolo: const <TijoloQuebra>[tijoloForte],
        vlRaqueteX: 0.5,
        vlBolaX: 0.5,
        vlBolaY: QuebraTijolosRegras.vlAlturaArea + QuebraTijolosRegras.vlRaioBola,
        vlVelocidadeX: 0.0,
        vlVelocidadeY: 0.8,
        qtVida: 1,
        bolaPresa: false,
        vlDeltaTempo: 0.016,
      );

      expect(resultadoFim.perdeuVida, isTrue);
      expect(resultadoFim.qtVida, 0);
      expect(resultadoFim.fimDeJogo, isTrue);
    });
  });
}
