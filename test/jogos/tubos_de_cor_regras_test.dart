import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/tubos_de_cor/tubos_de_cor_regras.dart';

void main() {
  group('TubosDeCorRegras', () {
    test('calcula quantidade de cores crescente com limite em 7', () {
      expect(TubosDeCorRegras.calcularQuantidadeCor(1), 3);
      expect(TubosDeCorRegras.calcularQuantidadeCor(2), 4);
      expect(TubosDeCorRegras.calcularQuantidadeCor(3), 5);
      expect(TubosDeCorRegras.calcularQuantidadeCor(4), 6);
      expect(TubosDeCorRegras.calcularQuantidadeCor(5), 7);
      expect(TubosDeCorRegras.calcularQuantidadeCor(20), 7);
    });

    test('gera níveis 1 a 100 determinísticos, sem tubo pronto e sempre solúveis', () {
      expect(TubosDeCorRegras.gerarNivel(1), TubosDeCorRegras.gerarNivel(1));

      for (int nrNivel = 1; nrNivel <= 100; nrNivel++) {
        final int qtCor = TubosDeCorRegras.calcularQuantidadeCor(nrNivel);
        final List<List<int>> listaTubo = TubosDeCorRegras.gerarNivel(nrNivel);
        final Map<int, int> mapaContagem = <int, int>{};

        expect(listaTubo.length, qtCor + TubosDeCorRegras.qtTuboVazio);
        expect(listaTubo[qtCor], isEmpty);
        expect(listaTubo[qtCor + 1], isEmpty);

        for (final List<int> listaSegmento in listaTubo) {
          if (listaSegmento.isEmpty) {
            continue;
          }

          expect(listaSegmento.length, TubosDeCorRegras.qtCapacidade);
          expect(TubosDeCorRegras.verificarTuboMonocromatico(listaSegmento), isFalse);

          for (final int cdCor in listaSegmento) {
            mapaContagem[cdCor] = (mapaContagem[cdCor] ?? 0) + 1;
          }
        }

        for (int cdCor = 0; cdCor < qtCor; cdCor++) {
          expect(mapaContagem[cdCor], TubosDeCorRegras.qtCapacidade);
        }

        expect(TubosDeCorRegras.verificarTravado(listaTubo), isFalse);
        expect(TubosDeCorRegras.verificarSoluvel(listaTubo), isTrue);
      }
    });

    test('despeja bloco contíguo respeitando capacidade e cor do topo', () {
      final List<List<int>> inicial = <List<int>>[
        <int>[0, 1, 1],
        <int>[2, 1],
        <int>[0, 0, 0, 0],
        <int>[],
      ];

      expect(TubosDeCorRegras.verificarPodeDespejar(inicial, 0, 1), isTrue);
      expect(TubosDeCorRegras.verificarPodeDespejar(inicial, 0, 2), isFalse);
      expect(TubosDeCorRegras.verificarPodeDespejar(inicial, 3, 1), isFalse);
      expect(TubosDeCorRegras.verificarPodeDespejar(inicial, 1, 1), isFalse);

      final List<List<int>> aposDespejo = TubosDeCorRegras.despejar(inicial, 0, 1);

      expect(aposDespejo[0], <int>[0]);
      expect(aposDespejo[1], <int>[2, 1, 1, 1]);
      expect(inicial[0], <int>[0, 1, 1]);
    });

    test('respeita espaço disponível ao despejar parcialmente', () {
      final List<List<int>> inicial = <List<int>>[
        <int>[0, 1, 1, 1],
        <int>[2, 2, 1],
      ];

      final List<List<int>> aposDespejo = TubosDeCorRegras.despejar(inicial, 0, 1);

      expect(aposDespejo[0], <int>[0, 1, 1]);
      expect(aposDespejo[1], <int>[2, 2, 1, 1]);
    });

    test('identifica vitória e travamento corretamente', () {
      final List<List<int>> resolvido = <List<int>>[
        <int>[0, 0, 0, 0],
        <int>[1, 1, 1, 1],
        <int>[],
        <int>[],
      ];

      expect(TubosDeCorRegras.verificarResolvido(resolvido), isTrue);
      expect(TubosDeCorRegras.verificarTravado(resolvido), isFalse);

      final List<List<int>> travado = <List<int>>[
        <int>[0, 1, 0, 1],
        <int>[1, 0, 1, 0],
        <int>[0, 0, 0, 0],
      ];

      expect(TubosDeCorRegras.verificarResolvido(travado), isFalse);
      expect(TubosDeCorRegras.verificarTravado(travado), isTrue);

      final List<List<int>> somenteInutil = <List<int>>[
        <int>[0, 0, 0],
        <int>[1, 1, 1, 0],
        <int>[],
      ];

      expect(TubosDeCorRegras.verificarMovimentoUtil(somenteInutil, 0, 2), isFalse);
      expect(TubosDeCorRegras.verificarTravado(somenteInutil), isFalse);
    });
  });
}
