import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/hub/hub_regras.dart';

void main() {
  group('HubRegras', () {
    test('saúda conforme o horário do dia', () {
      expect(HubRegras.saudarPorHorario(8), 'Bom dia!');
      expect(HubRegras.saudarPorHorario(14), 'Boa tarde!');
      expect(HubRegras.saudarPorHorario(21), 'Boa noite!');
      expect(HubRegras.saudarPorHorario(2), 'Boa noite!');
    });

    test('escolhe o mesmo desafio durante todo o dia e muda à meia-noite', () {
      final int manha = HubRegras.escolherIndiceDesafioDoDia(DateTime(2026, 12, 20, 6, 0), 5);
      final int noite = HubRegras.escolherIndiceDesafioDoDia(DateTime(2026, 12, 20, 23, 59), 5);
      final int diaSeguinte = HubRegras.escolherIndiceDesafioDoDia(DateTime(2026, 12, 21, 0, 0), 5);

      expect(manha, noite);
      expect(diaSeguinte, isNot(manha));
    });

    test('atualiza sequência de dias corretamente', () {
      final ResultadoSequencia primeiro = HubRegras.calcularNovaSequencia(qtDiaAtual: 0, dtUltimoJogo: '', dtHoje: DateTime(2026, 12, 20));
      expect(primeiro.qtDia, 1);
      expect(primeiro.dtUltimoJogo, '2026-12-20');

      final ResultadoSequencia mesmoDia = HubRegras.calcularNovaSequencia(qtDiaAtual: 3, dtUltimoJogo: '2026-12-20', dtHoje: DateTime(2026, 12, 20, 22, 0));
      expect(mesmoDia.qtDia, 3);

      final ResultadoSequencia diaSeguido = HubRegras.calcularNovaSequencia(qtDiaAtual: 3, dtUltimoJogo: '2026-12-20', dtHoje: DateTime(2026, 12, 21));
      expect(diaSeguido.qtDia, 4);
      expect(diaSeguido.dtUltimoJogo, '2026-12-21');

      final ResultadoSequencia pulouDia = HubRegras.calcularNovaSequencia(qtDiaAtual: 5, dtUltimoJogo: '2026-12-20', dtHoje: DateTime(2026, 12, 22));
      expect(pulouDia.qtDia, 1);
      expect(pulouDia.dtUltimoJogo, '2026-12-22');
    });
  });
}
