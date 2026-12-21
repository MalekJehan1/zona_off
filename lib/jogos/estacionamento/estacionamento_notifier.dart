import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/partida_repositorio.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/estacionamento/estacionamento_estado.dart';
import 'package:zona_off/jogos/estacionamento/estacionamento_regras.dart';

class EstacionamentoNotifier extends Notifier<EstacionamentoEstado> {
  static const Duration _tempoAnimacaoSaida = Duration(milliseconds: 420);

  int _nrPartida = 0;

  EstacionamentoEstado _criarEstadoNivel(int nrNivel) {
    _nrPartida++;

    final NivelEstacionamento nivel = EstacionamentoRegras.gerarNivel(nrNivel);

    return EstacionamentoEstado(
      nrNivel: nivel.nrNivel,
      listaVeiculo: EstacionamentoRegras.copiarVeiculos(nivel.listaVeiculo),
      listaVeiculoInicial: EstacionamentoRegras.copiarVeiculos(nivel.listaVeiculo),
      listaHistorico: const <List<VeiculoEstacionamento>>[],
      qtMovimento: 0,
      qtMeta: nivel.qtMeta,
      resolvido: false,
      saindo: false,
    );
  }

  EstacionamentoEstado? _restaurarPartidaSalva() {
    final PartidaEstacionamento? partida = ref.read(partidaRepositorioProvider).lerPartidaEstacionamento();

    if (partida == null) {
      return null;
    }

    if (EstacionamentoRegras.verificarResolvido(partida.listaVeiculo)) {
      return null;
    }

    final NivelEstacionamento nivelInicial = EstacionamentoRegras.gerarNivel(partida.nrNivel);

    return EstacionamentoEstado(
      nrNivel: partida.nrNivel,
      listaVeiculo: EstacionamentoRegras.copiarVeiculos(partida.listaVeiculo),
      listaVeiculoInicial: EstacionamentoRegras.copiarVeiculos(nivelInicial.listaVeiculo),
      listaHistorico: const <List<VeiculoEstacionamento>>[],
      qtMovimento: partida.qtMovimento,
      qtMeta: partida.qtMeta,
      resolvido: false,
      saindo: false,
    );
  }

  Future<void> _salvarEstadoAtual(int nrNivel, int qtMovimento, int qtMeta, List<VeiculoEstacionamento> listaVeiculo) async {
    await ref
        .read(partidaRepositorioProvider)
        .salvarPartidaEstacionamento(
          PartidaEstacionamento(
            nrNivel: nrNivel,
            qtMovimento: qtMovimento,
            qtMeta: qtMeta,
            listaVeiculo: listaVeiculo,
          ),
        );
  }

  Future<void> moverVeiculo(int idVeiculo, int nrNovaPosicao) async {
    if (state.resolvido || state.saindo) {
      return;
    }

    final List<VeiculoEstacionamento> listaNova = EstacionamentoRegras.moverVeiculo(state.listaVeiculo, idVeiculo, nrNovaPosicao);

    if (identical(listaNova, state.listaVeiculo)) {
      return;
    }

    final List<List<VeiculoEstacionamento>> listaHistoricoNova = List<List<VeiculoEstacionamento>>.from(state.listaHistorico)
      ..add(EstacionamentoRegras.copiarVeiculos(state.listaVeiculo));

    final int qtMovimento = state.qtMovimento + 1;
    final bool resolvido = EstacionamentoRegras.verificarResolvido(listaNova);

    ref.read(vibracaoProvider).vibrarLeve();

    if (!resolvido) {
      ref.read(somServicoProvider).tocarToque();

      state = state.copyWith(
        listaVeiculo: listaNova,
        listaHistorico: listaHistoricoNova,
        qtMovimento: qtMovimento,
      );

      await _salvarEstadoAtual(state.nrNivel, qtMovimento, state.qtMeta, listaNova);
      return;
    }

    final int nrPartidaAtual = _nrPartida;

    state = state.copyWith(
      listaVeiculo: listaNova,
      listaHistorico: listaHistoricoNova,
      qtMovimento: qtMovimento,
      saindo: true,
    );

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarVitoria();

    await ref.read(partidaRepositorioProvider).apagarPartidaEstacionamento();
    await ref
        .read(recordeRepositorioProvider)
        .salvarRecordeEstacionamento(
          RecordeEstacionamento(
            qtNivelConcluido: state.nrNivel,
          ),
        );
    await ref.read(hubProvider.notifier).registrarPartidaJogada();

    await Future<void>.delayed(_tempoAnimacaoSaida);

    if (!ref.mounted || _nrPartida != nrPartidaAtual) {
      return;
    }

    state = state.copyWith(
      resolvido: true,
      saindo: false,
    );
  }

  Future<void> desfazerMovimento() async {
    if (state.resolvido || state.saindo || state.listaHistorico.isEmpty) {
      return;
    }

    final List<List<VeiculoEstacionamento>> listaHistoricoNova = List<List<VeiculoEstacionamento>>.from(state.listaHistorico);
    final List<VeiculoEstacionamento> listaRestaurada = listaHistoricoNova.removeLast();
    final int qtMovimento = state.qtMovimento > 0 ? state.qtMovimento - 1 : 0;

    ref.read(vibracaoProvider).vibrarLeve();
    ref.read(somServicoProvider).tocarToque();

    state = state.copyWith(
      listaVeiculo: listaRestaurada,
      listaHistorico: listaHistoricoNova,
      qtMovimento: qtMovimento,
    );

    if (qtMovimento == 0) {
      await ref.read(partidaRepositorioProvider).apagarPartidaEstacionamento();
      return;
    }

    await _salvarEstadoAtual(state.nrNivel, qtMovimento, state.qtMeta, listaRestaurada);
  }

  void reiniciarNivel() {
    _nrPartida++;
    ref.read(partidaRepositorioProvider).apagarPartidaEstacionamento();

    state = state.copyWith(
      listaVeiculo: EstacionamentoRegras.copiarVeiculos(state.listaVeiculoInicial),
      listaHistorico: const <List<VeiculoEstacionamento>>[],
      qtMovimento: 0,
      resolvido: false,
      saindo: false,
    );
  }

  void avancarNivel() {
    ref.read(partidaRepositorioProvider).apagarPartidaEstacionamento();
    state = _criarEstadoNivel(state.nrNivel + 1);
  }

  @override
  EstacionamentoEstado build() {
    final EstacionamentoEstado? restaurada = _restaurarPartidaSalva();

    if (restaurada != null) {
      return restaurada;
    }

    final RecordeEstacionamento recorde = ref.read(recordeRepositorioProvider).lerRecordeEstacionamento();

    return _criarEstadoNivel(recorde.qtNivelConcluido + 1);
  }
}

final NotifierProvider<EstacionamentoNotifier, EstacionamentoEstado> estacionamentoProvider =
    NotifierProvider.autoDispose<EstacionamentoNotifier, EstacionamentoEstado>(EstacionamentoNotifier.new);
