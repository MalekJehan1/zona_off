import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/tubos_de_cor/tubos_de_cor_estado.dart';
import 'package:zona_off/jogos/tubos_de_cor/tubos_de_cor_regras.dart';

class TubosDeCorNotifier extends Notifier<TubosDeCorEstado> {
  TubosDeCorEstado _criarEstadoNivel(int nrNivel) {
    final List<List<int>> listaInicial = TubosDeCorRegras.gerarNivel(nrNivel);

    return TubosDeCorEstado(
      nrNivel: nrNivel,
      listaTubo: TubosDeCorRegras.copiarTubos(listaInicial),
      listaTuboInicial: listaInicial,
      indiceSelecionado: null,
      listaHistorico: const <List<List<int>>>[],
      qtMovimento: 0,
      resolvido: false,
      travado: TubosDeCorRegras.verificarTravado(listaInicial),
    );
  }

  Future<void> tocarTubo(int indice) async {
    if (state.resolvido) {
      return;
    }

    if (indice < 0 || indice >= state.listaTubo.length) {
      return;
    }

    final int? indiceOrigem = state.indiceSelecionado;

    if (indiceOrigem == null) {
      if (state.listaTubo[indice].isEmpty) {
        return;
      }

      ref.read(vibracaoProvider).vibrarLeve();
      ref.read(somServicoProvider).tocarToque();
      state = state.copyWith(indiceSelecionado: indice);
      return;
    }

    if (indiceOrigem == indice) {
      state = state.copyWith(limparSelecao: true);
      return;
    }

    if (!TubosDeCorRegras.verificarPodeDespejar(state.listaTubo, indiceOrigem, indice)) {
      if (state.listaTubo[indice].isNotEmpty) {
        ref.read(vibracaoProvider).vibrarLeve();
        ref.read(somServicoProvider).tocarToque();
        state = state.copyWith(indiceSelecionado: indice);
        return;
      }

      state = state.copyWith(limparSelecao: true);
      return;
    }

    final List<List<int>> listaAnterior = TubosDeCorRegras.copiarTubos(state.listaTubo);
    final List<List<List<int>>> listaHistoricoNova = List<List<List<int>>>.from(state.listaHistorico)..add(listaAnterior);
    final List<List<int>> listaNova = TubosDeCorRegras.despejar(state.listaTubo, indiceOrigem, indice);
    final int qtMovimento = state.qtMovimento + 1;
    final bool resolvido = TubosDeCorRegras.verificarResolvido(listaNova);
    final bool travado = TubosDeCorRegras.verificarTravado(listaNova);

    ref.read(vibracaoProvider).vibrarLeve();

    state = state.copyWith(
      listaTubo: listaNova,
      limparSelecao: true,
      listaHistorico: listaHistoricoNova,
      qtMovimento: qtMovimento,
      resolvido: resolvido,
      travado: travado,
    );

    if (!resolvido) {
      ref.read(somServicoProvider).tocarToque();
      return;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarVitoria();
    await ref
        .read(recordeRepositorioProvider)
        .salvarRecordeTubosDeCor(
          RecordeTubosDeCor(
            qtNivelConcluido: state.nrNivel,
          ),
        );
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
  }

  void desfazerMovimento() {
    if (state.resolvido || state.listaHistorico.isEmpty) {
      return;
    }

    final List<List<List<int>>> listaHistoricoNova = List<List<List<int>>>.from(state.listaHistorico);
    final List<List<int>> listaRestaurada = listaHistoricoNova.removeLast();
    final int qtMovimento = state.qtMovimento > 0 ? state.qtMovimento - 1 : 0;
    final bool travado = TubosDeCorRegras.verificarTravado(listaRestaurada);

    ref.read(vibracaoProvider).vibrarLeve();
    ref.read(somServicoProvider).tocarToque();

    state = state.copyWith(listaTubo: listaRestaurada, limparSelecao: true, listaHistorico: listaHistoricoNova, qtMovimento: qtMovimento, travado: travado);
  }

  void reiniciarNivel() {
    final List<List<int>> listaInicial = TubosDeCorRegras.copiarTubos(state.listaTuboInicial);

    state = state.copyWith(
      listaTubo: listaInicial,
      limparSelecao: true,
      listaHistorico: const <List<List<int>>>[],
      qtMovimento: 0,
      resolvido: false,
      travado: TubosDeCorRegras.verificarTravado(listaInicial),
    );
  }

  void avancarNivel() {
    state = _criarEstadoNivel(state.nrNivel + 1);
  }

  @override
  TubosDeCorEstado build() {
    final RecordeTubosDeCor recorde = ref.read(recordeRepositorioProvider).lerRecordeTubosDeCor();

    return _criarEstadoNivel(recorde.qtNivelConcluido + 1);
  }
}

final NotifierProvider<TubosDeCorNotifier, TubosDeCorEstado> tubosDeCorProvider = NotifierProvider.autoDispose<TubosDeCorNotifier, TubosDeCorEstado>(
  TubosDeCorNotifier.new,
);
