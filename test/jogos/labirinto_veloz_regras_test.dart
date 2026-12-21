import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_regras.dart';

void main() {
  group('LabirintoVelozRegras', () {
    test('define progressão de tamanho e tempo limite por nível', () {
      expect(LabirintoVelozRegras.calcularLadoPorNivel(1), 7);
      expect(LabirintoVelozRegras.calcularLadoPorNivel(5), 7);
      expect(LabirintoVelozRegras.calcularLadoPorNivel(6), 9);
      expect(LabirintoVelozRegras.calcularLadoPorNivel(16), 11);
      expect(LabirintoVelozRegras.calcularLadoPorNivel(31), 13);

      expect(LabirintoVelozRegras.calcularTempoLimiteSegundos(1), 25);
      expect(LabirintoVelozRegras.calcularTempoLimiteSegundos(10), 35);
      expect(LabirintoVelozRegras.calcularTempoLimiteSegundos(20), 45);
      expect(LabirintoVelozRegras.calcularTempoLimiteSegundos(40), 55);
    });

    test('gera níveis 1 a 60 determinísticos, conexos e com distância mínima válida', () {
      final NivelLabirinto nivelUmA = LabirintoVelozRegras.gerarNivel(1);
      final NivelLabirinto nivelUmB = LabirintoVelozRegras.gerarNivel(1);

      expect(nivelUmA.listaParede, nivelUmB.listaParede);

      for (int nrNivel = 1; nrNivel <= 60; nrNivel++) {
        final NivelLabirinto nivel = LabirintoVelozRegras.gerarNivel(nrNivel);
        final int qtDistancia = LabirintoVelozRegras.calcularDistanciaMinima(
          nivel.qtLado,
          nivel.listaParede,
          nivel.posicaoInicial,
          nivel.posicaoSaida,
        );

        expect(nivel.nrNivel, nrNivel);
        expect(nivel.listaParede.length, nivel.qtLado * nivel.qtLado);
        expect(qtDistancia >= nivel.qtLado, isTrue);
      }
    });

    test('desliza rápido pelo corredor até a esquina ou saída e registra rastro', () {
      const int qtLado = 3;
      final List<int> listaParede = List<int>.filled(qtLado * qtLado, LabirintoVelozRegras.vlMascaraTodasParedes);

      // Abre corredor de (0,0) até (2,2) para testar deslize e saída
      listaParede[0] &= ~LabirintoVelozRegras.vlMascaraDireita;
      listaParede[1] &= ~(LabirintoVelozRegras.vlMascaraEsquerda | LabirintoVelozRegras.vlMascaraDireita);
      listaParede[2] &= ~(LabirintoVelozRegras.vlMascaraEsquerda | LabirintoVelozRegras.vlMascaraBaixo);
      listaParede[5] &= ~(LabirintoVelozRegras.vlMascaraCima | LabirintoVelozRegras.vlMascaraBaixo);
      listaParede[8] &= ~LabirintoVelozRegras.vlMascaraCima;

      const PosicaoLabirinto origem = PosicaoLabirinto(
        nrLinha: 0,
        nrColuna: 0,
      );

      const PosicaoLabirinto saida = PosicaoLabirinto(
        nrLinha: 2,
        nrColuna: 2,
      );

      final ResultadoMovimentoLabirinto bloqueado = LabirintoVelozRegras.moverCorredor(
        qtLado,
        listaParede,
        origem,
        saida,
        DirecaoLabirinto.baixo,
      );

      expect(bloqueado.moveu, isFalse);
      expect(bloqueado.posicaoFinal, origem);
      expect(bloqueado.listaIndicePercorrido, isEmpty);
      expect(bloqueado.venceu, isFalse);

      final ResultadoMovimentoLabirinto primeiro = LabirintoVelozRegras.moverCorredor(
        qtLado,
        listaParede,
        origem,
        saida,
        DirecaoLabirinto.direita,
      );

      expect(primeiro.moveu, isTrue);
      expect(
        primeiro.posicaoFinal,
        const PosicaoLabirinto(
          nrLinha: 0,
          nrColuna: 2,
        ),
      );
      expect(primeiro.listaIndicePercorrido, <int>[1, 2]);
      expect(primeiro.venceu, isFalse);

      final ResultadoMovimentoLabirinto segundo = LabirintoVelozRegras.moverCorredor(
        qtLado,
        listaParede,
        primeiro.posicaoFinal,
        saida,
        DirecaoLabirinto.baixo,
      );

      expect(segundo.moveu, isTrue);
      expect(segundo.posicaoFinal, saida);
      expect(segundo.listaIndicePercorrido, <int>[5, 8]);
      expect(segundo.venceu, isTrue);
    });

    test('para em bifurcação lateral durante o deslize no corredor', () {
      const int qtLado = 3;
      final List<int> listaParede = List<int>.filled(qtLado * qtLado, LabirintoVelozRegras.vlMascaraTodasParedes);

      // Abre desvio lateral em (0,1)->(1,1) para forçar parada na bifurcação
      listaParede[0] &= ~LabirintoVelozRegras.vlMascaraDireita;
      listaParede[1] &= ~(LabirintoVelozRegras.vlMascaraEsquerda | LabirintoVelozRegras.vlMascaraDireita | LabirintoVelozRegras.vlMascaraBaixo);
      listaParede[2] &= ~LabirintoVelozRegras.vlMascaraEsquerda;
      listaParede[4] &= ~LabirintoVelozRegras.vlMascaraCima;

      final ResultadoMovimentoLabirinto resultado = LabirintoVelozRegras.moverCorredor(
        qtLado,
        listaParede,
        const PosicaoLabirinto(
          nrLinha: 0,
          nrColuna: 0,
        ),
        const PosicaoLabirinto(
          nrLinha: 2,
          nrColuna: 2,
        ),
        DirecaoLabirinto.direita,
      );

      expect(resultado.moveu, isTrue);
      expect(
        resultado.posicaoFinal,
        const PosicaoLabirinto(
          nrLinha: 0,
          nrColuna: 1,
        ),
      );
      expect(resultado.listaIndicePercorrido, <int>[1]);
    });

    test('formata tempo restante em segundos e minutos', () {
      expect(LabirintoVelozRegras.formatarTempo(24.1), '25s');
      expect(LabirintoVelozRegras.formatarTempo(0.0), '0s');
      expect(LabirintoVelozRegras.formatarTempo(65.0), '1:05');
    });

    test('valida integridade da partida salva', () {
      final NivelLabirinto nivel = LabirintoVelozRegras.gerarNivel(1);

      expect(
        LabirintoVelozRegras.verificarPartidaValida(
          nivel,
          const PosicaoLabirinto(
            nrLinha: 0,
            nrColuna: 0,
          ),
          2,
          18,
          <int>[0, 1],
        ),
        isTrue,
      );

      expect(
        LabirintoVelozRegras.verificarPartidaValida(
          nivel,
          nivel.posicaoSaida,
          4,
          10,
          <int>[0],
        ),
        isFalse,
      );

      expect(
        LabirintoVelozRegras.verificarPartidaValida(
          nivel,
          const PosicaoLabirinto(
            nrLinha: 0,
            nrColuna: 0,
          ),
          1,
          nivel.qtSegundoLimite + 5,
          <int>[0],
        ),
        isFalse,
      );

      expect(
        LabirintoVelozRegras.verificarPartidaValida(
          nivel,
          const PosicaoLabirinto(
            nrLinha: 0,
            nrColuna: 0,
          ),
          1,
          10,
          <int>[999],
        ),
        isFalse,
      );
    });
  });
}
