import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/estacionamento/estacionamento_regras.dart';

void main() {
  group('EstacionamentoRegras', () {
    test('valida geometria, limites de movimento e bloqueio entre veículos', () {
      const List<VeiculoEstacionamento> listaBase = <VeiculoEstacionamento>[
        VeiculoEstacionamento(
          idVeiculo: 0,
          nrLinha: 2,
          nrColuna: 1,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 0,
        ),
        VeiculoEstacionamento(
          idVeiculo: 1,
          nrLinha: 0,
          nrColuna: 3,
          qtTamanho: 3,
          horizontal: false,
          cdCor: 1,
        ),
        VeiculoEstacionamento(
          idVeiculo: 2,
          nrLinha: 3,
          nrColuna: 3,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 2,
        ),
      ];

      expect(EstacionamentoRegras.validarConfiguracao(listaBase), isTrue);
      expect(EstacionamentoRegras.verificarResolvido(listaBase), isFalse);

      final IntervaloMovimentoEstacionamento intervaloPrincipal = EstacionamentoRegras.calcularIntervaloMovimento(listaBase, 0);
      final IntervaloMovimentoEstacionamento intervaloBloqueador = EstacionamentoRegras.calcularIntervaloMovimento(listaBase, 1);

      expect(intervaloPrincipal.nrInicioMinimo, 0);
      expect(intervaloPrincipal.nrInicioMaximo, 1);
      expect(intervaloBloqueador.nrInicioMinimo, 0);
      expect(intervaloBloqueador.nrInicioMaximo, 0);

      final List<VeiculoEstacionamento> semMudanca = EstacionamentoRegras.moverVeiculo(listaBase, 0, 4);

      expect(identical(semMudanca, listaBase), isTrue);

      final List<VeiculoEstacionamento> aposMoverBaixo = EstacionamentoRegras.moverVeiculo(listaBase, 2, 0);
      final IntervaloMovimentoEstacionamento intervaloLiberado = EstacionamentoRegras.calcularIntervaloMovimento(aposMoverBaixo, 1);

      expect(EstacionamentoRegras.buscarVeiculoPorId(aposMoverBaixo, 2)?.nrColuna, 0);
      expect(intervaloLiberado.nrInicioMaximo, 3);

      final List<VeiculoEstacionamento> aposDescer = EstacionamentoRegras.moverVeiculo(aposMoverBaixo, 1, 3);
      final List<VeiculoEstacionamento> aposSair = EstacionamentoRegras.moverVeiculo(aposDescer, 0, 4);

      expect(EstacionamentoRegras.verificarResolvido(aposSair), isTrue);
    });

    test('rejeita configurações inválidas ou sobrepostas', () {
      const List<VeiculoEstacionamento> listaSobreposta = <VeiculoEstacionamento>[
        VeiculoEstacionamento(
          idVeiculo: 0,
          nrLinha: 2,
          nrColuna: 1,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 0,
        ),
        VeiculoEstacionamento(
          idVeiculo: 1,
          nrLinha: 1,
          nrColuna: 2,
          qtTamanho: 2,
          horizontal: false,
          cdCor: 1,
        ),
      ];

      expect(EstacionamentoRegras.validarConfiguracao(listaSobreposta), isFalse);
      expect(EstacionamentoRegras.validarConfiguracao(const <VeiculoEstacionamento>[]), isFalse);
    });

    test('todos os layouts de reserva são válidos e solúveis por BFS', () {
      final List<List<VeiculoEstacionamento>> listaReserva = EstacionamentoRegras.listarReservasParaTeste();

      for (final List<VeiculoEstacionamento> listaVeiculo in listaReserva) {
        expect(EstacionamentoRegras.validarConfiguracao(listaVeiculo), isTrue);
        expect(EstacionamentoRegras.verificarResolvido(listaVeiculo), isFalse);

        final int? qtMeta = EstacionamentoRegras.calcularMinimoMovimentos(listaVeiculo);

        expect(qtMeta, isNotNull);
        expect(qtMeta! > 0, isTrue);
      }
    });

    test('gera níveis 1 a 60 determinísticos, válidos, não resolvidos e sempre solúveis', () {
      final NivelEstacionamento primeiroA = EstacionamentoRegras.gerarNivel(1);
      final NivelEstacionamento primeiroB = EstacionamentoRegras.gerarNivel(1);

      expect(primeiroA.qtMeta, primeiroB.qtMeta);
      expect(primeiroA.listaVeiculo.length, primeiroB.listaVeiculo.length);

      for (int nrNivel = 1; nrNivel <= 60; nrNivel++) {
        final NivelEstacionamento nivel = EstacionamentoRegras.gerarNivel(nrNivel);

        expect(nivel.nrNivel, nrNivel);
        expect(EstacionamentoRegras.validarConfiguracao(nivel.listaVeiculo), isTrue);
        expect(EstacionamentoRegras.verificarResolvido(nivel.listaVeiculo), isFalse);
        expect(nivel.qtMeta >= 3, isTrue);
        expect(EstacionamentoRegras.calcularMinimoMovimentos(nivel.listaVeiculo), nivel.qtMeta);
      }
    });
  });
}
