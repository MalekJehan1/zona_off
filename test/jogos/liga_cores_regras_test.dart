import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/liga_cores/liga_cores_regras.dart';

void main() {
  group('LigaCoresRegras', () {
    test('gera níveis 1 a 60 determinísticos com solução completa válida', () {
      for (int nrNivel = 1; nrNivel <= 60; nrNivel++) {
        final NivelLigaCores nivel = LigaCoresRegras.gerarNivel(nrNivel);
        final NivelLigaCores nivelRepetido = LigaCoresRegras.gerarNivel(nrNivel);
        final Set<int> conjuntoCelulaVisitada = <int>{};

        expect(nivel.qtLado, LigaCoresRegras.calcularLado(nrNivel));
        expect(nivel.qtCor, LigaCoresRegras.calcularQuantidadeCor(nrNivel));
        expect(nivel.mapaPonta, nivelRepetido.mapaPonta);
        expect(nivel.mapaPonta.length, nivel.qtCor * 2);
        expect(nivel.listaSolucao.length, nivel.qtCor);

        final Map<int, List<int>> mapaSolucao = <int, List<int>>{};

        for (int cdCor = 0; cdCor < nivel.listaSolucao.length; cdCor++) {
          final List<int> listaCaminho = nivel.listaSolucao[cdCor];

          expect(listaCaminho.length, greaterThanOrEqualTo(3));
          expect(nivel.mapaPonta[listaCaminho.first], cdCor);
          expect(nivel.mapaPonta[listaCaminho.last], cdCor);

          for (int indice = 0; indice < listaCaminho.length; indice++) {
            final int indiceCelula = listaCaminho[indice];

            expect(conjuntoCelulaVisitada.add(indiceCelula), isTrue);

            if (indice > 0) {
              expect(LigaCoresRegras.verificarAdjacente(listaCaminho[indice - 1], indiceCelula, nivel.qtLado), isTrue);
            }
          }

          mapaSolucao[cdCor] = listaCaminho;
        }

        expect(conjuntoCelulaVisitada.length, nivel.qtLado * nivel.qtLado);
        expect(LigaCoresRegras.verificarResolvido(nivel.mapaPonta, mapaSolucao, nivel.qtLado), isTrue);
      }
    });

    test('inicia, reinicia na ponta, trunca no meio e desfaz passo ao voltar', () {
      final Map<int, int> mapaPonta = <int, int>{0: 0, 3: 0, 4: 1, 7: 1};
      Map<int, List<int>> mapaCaminho = LigaCoresRegras.criarMapaCaminhoVazio(2);

      final ResultadoInicioLigaCores? inicioVazio = LigaCoresRegras.iniciarDesenho(mapaPonta, mapaCaminho, 1);

      expect(inicioVazio, isNull);

      final ResultadoInicioLigaCores? inicioCor = LigaCoresRegras.iniciarDesenho(mapaPonta, mapaCaminho, 0);

      expect(inicioCor, isNotNull);
      mapaCaminho = inicioCor!.mapaCaminho;
      mapaCaminho = LigaCoresRegras.moverDesenho(mapaPonta, mapaCaminho, 0, 1, 4);
      mapaCaminho = LigaCoresRegras.moverDesenho(mapaPonta, mapaCaminho, 0, 2, 4);
      expect(mapaCaminho[0], <int>[0, 1, 2]);

      mapaCaminho = LigaCoresRegras.moverDesenho(mapaPonta, mapaCaminho, 0, 1, 4);
      expect(mapaCaminho[0], <int>[0, 1]);

      mapaCaminho = LigaCoresRegras.moverDesenho(mapaPonta, mapaCaminho, 0, 2, 4);
      final ResultadoInicioLigaCores? inicioMeio = LigaCoresRegras.iniciarDesenho(mapaPonta, mapaCaminho, 1);

      expect(inicioMeio!.cdCor, 0);
      expect(inicioMeio.mapaCaminho[0], <int>[0, 1]);

      final ResultadoInicioLigaCores? reinicioPonta = LigaCoresRegras.iniciarDesenho(mapaPonta, inicioMeio.mapaCaminho, 0);

      expect(reinicioPonta!.mapaCaminho[0], <int>[0]);
    });

    test('impede atravessar ponta alheia, corta caminho de outra cor e bloqueia após ligar', () {
      final Map<int, int> mapaPonta = <int, int>{0: 0, 2: 0, 4: 1, 6: 1};
      Map<int, List<int>> mapaCaminho = <int, List<int>>{
        0: <int>[0, 1, 5],
        1: <int>[4],
      };

      mapaCaminho = LigaCoresRegras.moverDesenho(mapaPonta, mapaCaminho, 1, 0, 4);
      expect(mapaCaminho[1], <int>[4]);

      mapaCaminho = LigaCoresRegras.moverDesenho(mapaPonta, mapaCaminho, 1, 5, 4);
      expect(mapaCaminho[1], <int>[4, 5]);
      expect(mapaCaminho[0], <int>[0, 1]);

      mapaCaminho = LigaCoresRegras.moverDesenho(mapaPonta, mapaCaminho, 0, 2, 4);
      expect(mapaCaminho[0], <int>[0, 1, 2]);

      mapaCaminho = LigaCoresRegras.moverDesenho(mapaPonta, mapaCaminho, 0, 3, 4);
      expect(mapaCaminho[0], <int>[0, 1, 2]);
    });

    test('exige todos os pares ligados e tabuleiro 100% preenchido para vencer', () {
      final Map<int, int> mapaPonta = <int, int>{0: 0, 1: 0, 2: 1, 3: 1};
      final Map<int, List<int>> mapaIncompleto = <int, List<int>>{
        0: <int>[0, 1],
        1: <int>[2],
      };

      expect(LigaCoresRegras.verificarTodosLigados(mapaPonta, mapaIncompleto), isFalse);
      expect(LigaCoresRegras.verificarResolvido(mapaPonta, mapaIncompleto, 2), isFalse);
      expect(LigaCoresRegras.calcularPercentualPreenchido(mapaIncompleto, 2), 75);

      final Map<int, List<int>> mapaLigadoComVazio = <int, List<int>>{
        0: <int>[0, 1],
        1: <int>[2, 3],
      };

      expect(LigaCoresRegras.verificarTodosLigados(mapaPonta, mapaLigadoComVazio), isTrue);
      expect(LigaCoresRegras.verificarResolvido(mapaPonta, mapaLigadoComVazio, 3), isFalse);
      expect(LigaCoresRegras.verificarResolvido(mapaPonta, mapaLigadoComVazio, 2), isTrue);
      expect(LigaCoresRegras.calcularPercentualPreenchido(mapaLigadoComVazio, 2), 100);
    });
  });
}
