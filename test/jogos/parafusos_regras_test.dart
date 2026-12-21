import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/parafusos/parafusos_regras.dart';

void main() {
  group('ParafusosRegras', () {
    test('bloqueia furo coberto por barra sólida e libera após queda da placa', () {
      const List<PlacaParafuso> listaPlaca = <PlacaParafuso>[
        PlacaParafuso(
          idPlaca: 0,
          nrCamada: 0,
          cdCor: 0,
          listaFuro: <int>[4, 5],
          listaFuroBloqueado: <int>[],
        ),
        PlacaParafuso(
          idPlaca: 1,
          nrCamada: 1,
          cdCor: 1,
          listaFuro: <int>[1, 9],
          listaFuroBloqueado: <int>[5],
        ),
      ];

      final Set<int> conjuntoPlacaAtiva = ParafusosRegras.criarConjuntoPlacaAtivaInicial(listaPlaca);
      final Set<int> conjuntoParafuso = <int>{1, 4, 5, 9};

      expect(ParafusosRegras.verificarFuroAcessivel(5, 16, listaPlaca, conjuntoPlacaAtiva), isFalse);
      expect(ParafusosRegras.verificarPodeSelecionarParafuso(5, 16, listaPlaca, conjuntoPlacaAtiva, conjuntoParafuso), isFalse);
      expect(ParafusosRegras.verificarPodeSelecionarParafuso(1, 16, listaPlaca, conjuntoPlacaAtiva, conjuntoParafuso), isTrue);

      final ResultadoMovimentoParafuso primeiro = ParafusosRegras.moverParafuso(1, 0, 16, listaPlaca, conjuntoPlacaAtiva, conjuntoParafuso);

      expect(primeiro.alterou, isTrue);
      expect(primeiro.listaIdPlacaSolta, isEmpty);
      expect(primeiro.resolvido, isFalse);

      final ResultadoMovimentoParafuso segundo = ParafusosRegras.moverParafuso(
        9,
        2,
        16,
        listaPlaca,
        primeiro.conjuntoPlacaAtiva,
        primeiro.conjuntoParafuso,
      );

      expect(segundo.alterou, isTrue);
      expect(segundo.listaIdPlacaSolta, <int>[1]);
      expect(ParafusosRegras.verificarFuroAcessivel(5, 16, listaPlaca, segundo.conjuntoPlacaAtiva), isTrue);
    });

    test('detecta vitória quando todas as placas caem', () {
      const List<PlacaParafuso> listaPlaca = <PlacaParafuso>[
        PlacaParafuso(
          idPlaca: 0,
          nrCamada: 0,
          cdCor: 0,
          listaFuro: <int>[0],
          listaFuroBloqueado: <int>[],
        ),
      ];

      final ResultadoMovimentoParafuso resultado = ParafusosRegras.moverParafuso(
        0,
        1,
        16,
        listaPlaca,
        <int>{0},
        <int>{0},
      );

      expect(resultado.alterou, isTrue);
      expect(resultado.listaIdPlacaSolta, <int>[0]);
      expect(resultado.resolvido, isTrue);
    });

    test('todos os tabuleiros reserva são solúveis pelo resolvedor', () {
      final List<NivelParafusos> listaReserva = ParafusosRegras.listarReservasParaTeste();

      for (final NivelParafusos nivel in listaReserva) {
        final Set<int> conjuntoPlacaAtiva = ParafusosRegras.criarConjuntoPlacaAtivaInicial(nivel.listaPlaca);
        final int qtLivre = ParafusosRegras.contarFurosLivresAcessiveis(
          nivel.qtLinha * nivel.qtColuna,
          nivel.listaPlaca,
          conjuntoPlacaAtiva,
          nivel.conjuntoParafusoInicial,
        );

        expect(qtLivre >= 2, isTrue);
        expect(
          ParafusosRegras.verificarSoluvel(
            nivel.qtLinha,
            nivel.qtColuna,
            nivel.listaPlaca,
            conjuntoPlacaAtiva,
            nivel.conjuntoParafusoInicial,
          ),
          isTrue,
        );
      }
    });

    test('gera níveis 1 a 60 determinísticos, não resolvidos e sempre solúveis', () {
      final NivelParafusos primeiroA = ParafusosRegras.gerarNivel(1);
      final NivelParafusos primeiroB = ParafusosRegras.gerarNivel(1);

      expect(primeiroA.qtLinha, 4);
      expect(primeiroA.qtColuna, 4);
      expect(primeiroA.conjuntoParafusoInicial, primeiroB.conjuntoParafusoInicial);
      expect(primeiroA.listaPlaca.length, primeiroB.listaPlaca.length);

      for (int nrNivel = 1; nrNivel <= 60; nrNivel++) {
        final NivelParafusos nivel = ParafusosRegras.gerarNivel(nrNivel);
        final Set<int> conjuntoPlacaAtiva = ParafusosRegras.criarConjuntoPlacaAtivaInicial(nivel.listaPlaca);
        final int qtTotalFuro = nivel.qtLinha * nivel.qtColuna;
        final int qtLivre = ParafusosRegras.contarFurosLivresAcessiveis(
          qtTotalFuro,
          nivel.listaPlaca,
          conjuntoPlacaAtiva,
          nivel.conjuntoParafusoInicial,
        );

        expect(nivel.nrNivel, nrNivel);
        expect(nivel.qtLinha, nrNivel <= 10 ? 4 : 5);
        expect(nivel.listaPlaca.length >= 3, isTrue);
        expect(qtLivre >= 2, isTrue);
        expect(
          ParafusosRegras.verificarSoluvel(
            nivel.qtLinha,
            nivel.qtColuna,
            nivel.listaPlaca,
            conjuntoPlacaAtiva,
            nivel.conjuntoParafusoInicial,
          ),
          isTrue,
        );
      }
    });

    test('valida partida salva contra o nível gerado', () {
      final NivelParafusos nivel = ParafusosRegras.gerarNivel(1);
      final Set<int> conjuntoPlacaAtiva = ParafusosRegras.criarConjuntoPlacaAtivaInicial(nivel.listaPlaca);
      final Set<int> conjuntoParafuso = Set<int>.from(nivel.conjuntoParafusoInicial);

      expect(ParafusosRegras.verificarPartidaValida(nivel, conjuntoParafuso, conjuntoPlacaAtiva), isTrue);
      expect(ParafusosRegras.verificarPartidaValida(nivel, conjuntoParafuso, <int>{}), isFalse);
      expect(ParafusosRegras.verificarPartidaValida(nivel, conjuntoParafuso, <int>{99}), isFalse);
      expect(ParafusosRegras.verificarPartidaValida(nivel, <int>{0}, conjuntoPlacaAtiva), isFalse);

      final Set<int> conjuntoForaLimite = Set<int>.from(conjuntoParafuso);
      final int indiceRemovido = conjuntoForaLimite.first;

      conjuntoForaLimite
        ..remove(indiceRemovido)
        ..add(nivel.qtLinha * nivel.qtColuna);

      expect(ParafusosRegras.verificarPartidaValida(nivel, conjuntoForaLimite, conjuntoPlacaAtiva), isFalse);

      final PlacaParafuso placaAlvo = nivel.listaPlaca.first;
      final Set<int> conjuntoSemParafusoNaPlaca = Set<int>.from(conjuntoParafuso)..removeAll(placaAlvo.listaFuro);
      int indiceFuroSubstituto = 0;

      while (conjuntoSemParafusoNaPlaca.length < conjuntoParafuso.length && indiceFuroSubstituto < nivel.qtLinha * nivel.qtColuna) {
        if (!placaAlvo.listaFuro.contains(indiceFuroSubstituto)) {
          conjuntoSemParafusoNaPlaca.add(indiceFuroSubstituto);
        }

        indiceFuroSubstituto++;
      }

      if (conjuntoSemParafusoNaPlaca.length == conjuntoParafuso.length) {
        expect(ParafusosRegras.verificarPartidaValida(nivel, conjuntoSemParafusoNaPlaca, conjuntoPlacaAtiva), isFalse);
      }
    });
  });
}
