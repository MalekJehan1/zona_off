import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/liga_cores/liga_cores_estado.dart';
import 'package:zona_off/jogos/liga_cores/liga_cores_regras.dart';

class LigaCoresNotifier extends Notifier<LigaCoresEstado> {
  LigaCoresEstado _criarEstadoNivel(int nrNivel) {
    final NivelLigaCores nivel = LigaCoresRegras.gerarNivel(nrNivel);
    final Map<int, List<int>> mapaCaminho = LigaCoresRegras.criarMapaCaminhoVazio(nivel.qtCor);

    return LigaCoresEstado(
      nrNivel: nivel.nrNivel,
      qtLado: nivel.qtLado,
      mapaPonta: nivel.mapaPonta,
      mapaCaminho: mapaCaminho,
      cdCorDesenhando: null,
      qtParLigado: 0,
      qtTotalPar: nivel.qtCor,
      vlPercentualPreenchido: 0,
      todosLigados: false,
      resolvido: false,
    );
  }

  void _atualizarProgresso(Map<int, List<int>> mapaCaminho, {int? cdCorDesenhando, bool limparDesenho = false}) {
    final int qtParLigado = LigaCoresRegras.contarParesLigados(state.mapaPonta, mapaCaminho);
    final int vlPercentualPreenchido = LigaCoresRegras.calcularPercentualPreenchido(mapaCaminho, state.qtLado);
    final bool todosLigados = LigaCoresRegras.verificarTodosLigados(state.mapaPonta, mapaCaminho);

    state = state.copyWith(
      mapaCaminho: mapaCaminho,
      cdCorDesenhando: cdCorDesenhando,
      limparDesenho: limparDesenho,
      qtParLigado: qtParLigado,
      vlPercentualPreenchido: vlPercentualPreenchido,
      todosLigados: todosLigados,
    );
  }

  void iniciarDesenho(int indiceCelula) {
    if (state.resolvido) {
      return;
    }

    final ResultadoInicioLigaCores? resultado = LigaCoresRegras.iniciarDesenho(state.mapaPonta, state.mapaCaminho, indiceCelula);

    if (resultado == null) {
      return;
    }

    ref.read(vibracaoProvider).vibrarLeve();
    _atualizarProgresso(resultado.mapaCaminho, cdCorDesenhando: resultado.cdCor);
  }

  void moverDesenho(int indiceCelula) {
    if (state.resolvido) {
      return;
    }

    final int? cdCor = state.cdCorDesenhando;

    if (cdCor == null) {
      return;
    }

    final Map<int, List<int>> mapaAnterior = state.mapaCaminho;
    final Map<int, List<int>> mapaNovo = LigaCoresRegras.moverDesenho(state.mapaPonta, mapaAnterior, cdCor, indiceCelula, state.qtLado);

    if (identical(mapaNovo, mapaAnterior)) {
      return;
    }

    final int qtParAntes = state.qtParLigado;
    final int qtParDepois = LigaCoresRegras.contarParesLigados(state.mapaPonta, mapaNovo);

    if (qtParDepois > qtParAntes) {
      ref.read(vibracaoProvider).vibrarLeve();
    }

    _atualizarProgresso(mapaNovo, cdCorDesenhando: cdCor);
  }

  Future<void> finalizarDesenho() async {
    if (state.cdCorDesenhando == null) {
      return;
    }

    final bool resolvido = LigaCoresRegras.verificarResolvido(state.mapaPonta, state.mapaCaminho, state.qtLado);

    state = state.copyWith(limparDesenho: true, resolvido: resolvido);

    if (!resolvido) {
      return;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    await ref
        .read(recordeRepositorioProvider)
        .salvarRecordeLigaCores(
          RecordeLigaCores(
            qtNivelConcluido: state.nrNivel,
          ),
        );
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  void reiniciarNivel() {
    final Map<int, List<int>> mapaVazio = LigaCoresRegras.criarMapaCaminhoVazio(state.qtTotalPar);

    state = state.copyWith(mapaCaminho: mapaVazio, limparDesenho: true, qtParLigado: 0, vlPercentualPreenchido: 0, todosLigados: false, resolvido: false);
  }

  void avancarNivel() {
    state = _criarEstadoNivel(state.nrNivel + 1);
  }

  @override
  LigaCoresEstado build() {
    final RecordeLigaCores recorde = ref.read(recordeRepositorioProvider).lerRecordeLigaCores();

    return _criarEstadoNivel(recorde.qtNivelConcluido + 1);
  }
}

final NotifierProvider<LigaCoresNotifier, LigaCoresEstado> ligaCoresProvider = NotifierProvider.autoDispose<LigaCoresNotifier, LigaCoresEstado>(
  LigaCoresNotifier.new,
);
