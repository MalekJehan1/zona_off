class ResultadoSequencia {
  final int qtDia;
  final String dtUltimoJogo;

  const ResultadoSequencia({required this.qtDia, required this.dtUltimoJogo});
}

class HubRegras {
  const HubRegras._();

  static String saudarPorHorario(int nrHora) {
    if (nrHora >= 5 && nrHora < 12) {
      return 'Bom dia!';
    }

    if (nrHora >= 12 && nrHora < 18) {
      return 'Boa tarde!';
    }

    return 'Boa noite!';
  }

  static String formatarDataIso(DateTime dtReferencia) {
    final String dsAno = dtReferencia.year.toString().padLeft(4, '0');
    final String dsMes = dtReferencia.month.toString().padLeft(2, '0');
    final String dsDia = dtReferencia.day.toString().padLeft(2, '0');

    return '$dsAno-$dsMes-$dsDia';
  }

  static int escolherIndiceDesafioDoDia(DateTime dtHoje, int qtJogoDisponivel) {
    if (qtJogoDisponivel <= 0) {
      return 0;
    }

    final DateTime dtBase = DateTime.utc(2026, 1, 1);
    final DateTime dtDiaUtc = DateTime.utc(dtHoje.year, dtHoje.month, dtHoje.day);
    final int qtDia = dtDiaUtc.difference(dtBase).inDays.abs();

    return qtDia % qtJogoDisponivel;
  }

  static ResultadoSequencia calcularNovaSequencia({required int qtDiaAtual, required String dtUltimoJogo, required DateTime dtHoje}) {
    final String dsHoje = formatarDataIso(dtHoje);

    if (dtUltimoJogo == dsHoje) {
      return ResultadoSequencia(
        qtDia: qtDiaAtual <= 0 ? 1 : qtDiaAtual,
        dtUltimoJogo: dsHoje,
      );
    }

    final DateTime? dtAnterior = _interpretarDataIso(dtUltimoJogo);

    if (dtAnterior == null) {
      return ResultadoSequencia(
        qtDia: 1,
        dtUltimoJogo: dsHoje,
      );
    }

    final DateTime dtHojeUtc = DateTime.utc(dtHoje.year, dtHoje.month, dtHoje.day);
    final int qtDiferenca = dtHojeUtc.difference(dtAnterior).inDays;

    if (qtDiferenca == 1) {
      return ResultadoSequencia(
        qtDia: qtDiaAtual + 1,
        dtUltimoJogo: dsHoje,
      );
    }

    if (qtDiferenca <= 0) {
      return ResultadoSequencia(
        qtDia: qtDiaAtual <= 0 ? 1 : qtDiaAtual,
        dtUltimoJogo: dsHoje,
      );
    }

    return ResultadoSequencia(
      qtDia: 1,
      dtUltimoJogo: dsHoje,
    );
  }

  static DateTime? _interpretarDataIso(String dsData) {
    if (dsData.length != 10) {
      return null;
    }

    final List<String> listaParte = dsData.split('-');

    if (listaParte.length != 3) {
      return null;
    }

    final int? nrAno = int.tryParse(listaParte[0]);
    final int? nrMes = int.tryParse(listaParte[1]);
    final int? nrDia = int.tryParse(listaParte[2]);

    if (nrAno == null || nrMes == null || nrDia == null) {
      return null;
    }

    return DateTime.utc(nrAno, nrMes, nrDia);
  }
}
