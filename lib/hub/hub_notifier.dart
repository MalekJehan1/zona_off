import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/catalogo/jogo_info.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/hub/hub_regras.dart';

class HubEstado {
  final CategoriaJogo categoriaSelecionada;
  final int qtDiaSequencia;
  final String dtUltimoJogo;
  final int nrVersaoRecorde;

  const HubEstado({required this.categoriaSelecionada, required this.qtDiaSequencia, required this.dtUltimoJogo, required this.nrVersaoRecorde});

  HubEstado copyWith({CategoriaJogo? categoriaSelecionada, int? qtDiaSequencia, String? dtUltimoJogo, int? nrVersaoRecorde}) {
    return HubEstado(
      categoriaSelecionada: categoriaSelecionada ?? this.categoriaSelecionada,
      qtDiaSequencia: qtDiaSequencia ?? this.qtDiaSequencia,
      dtUltimoJogo: dtUltimoJogo ?? this.dtUltimoJogo,
      nrVersaoRecorde: nrVersaoRecorde ?? this.nrVersaoRecorde,
    );
  }
}

class HubNotifier extends Notifier<HubEstado> {
  void selecionarCategoria(CategoriaJogo categoria) {
    if (categoria == state.categoriaSelecionada) {
      return;
    }

    state = state.copyWith(categoriaSelecionada: categoria);
  }

  void recarregarRecordes() {
    state = state.copyWith(nrVersaoRecorde: state.nrVersaoRecorde + 1);
  }

  Future<void> registrarPartidaJogada({DateTime? dtReferencia}) async {
    final DateTime dtHoje = dtReferencia ?? DateTime.now();
    final ResultadoSequencia resultado = HubRegras.calcularNovaSequencia(qtDiaAtual: state.qtDiaSequencia, dtUltimoJogo: state.dtUltimoJogo, dtHoje: dtHoje);

    await ref
        .read(recordeRepositorioProvider)
        .salvarSequenciaDia(
          SequenciaDiaDados(
            qtDia: resultado.qtDia,
            dtUltimoJogo: resultado.dtUltimoJogo,
          ),
        );

    state = state.copyWith(qtDiaSequencia: resultado.qtDia, dtUltimoJogo: resultado.dtUltimoJogo, nrVersaoRecorde: state.nrVersaoRecorde + 1);
  }

  @override
  HubEstado build() {
    final SequenciaDiaDados sequencia = ref.read(recordeRepositorioProvider).lerSequenciaDia();

    return HubEstado(
      categoriaSelecionada: CategoriaJogo.todos,
      qtDiaSequencia: sequencia.qtDia,
      dtUltimoJogo: sequencia.dtUltimoJogo,
      nrVersaoRecorde: 0,
    );
  }
}

final NotifierProvider<HubNotifier, HubEstado> hubProvider = NotifierProvider<HubNotifier, HubEstado>(HubNotifier.new);
