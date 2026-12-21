import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/partida_repositorio.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/parafusos/parafusos_estado.dart';
import 'package:zona_off/jogos/parafusos/parafusos_regras.dart';

class ParafusosNotifier extends Notifier<ParafusosEstado> {
  static const Duration _tempoAnimacaoQueda = Duration(
    milliseconds: 360,
  );

  int _nrPartida = 0;

  ParafusosEstado _criarEstadoNivel(int nrNivel) {
    _nrPartida++;

    final NivelParafusos nivel = ParafusosRegras.gerarNivel(nrNivel);
    final Set<int> conjuntoPlacaAtiva = ParafusosRegras.criarConjuntoPlacaAtivaInicial(nivel.listaPlaca);
    final Set<int> conjuntoParafuso = Set<int>.from(nivel.conjuntoParafusoInicial);

    return ParafusosEstado(
      nrNivel: nivel.nrNivel,
      qtLinha: nivel.qtLinha,
      qtColuna: nivel.qtColuna,
      listaPlaca: nivel.listaPlaca,
      conjuntoPlacaAtiva: conjuntoPlacaAtiva,
      conjuntoPlacaCaindo: const <int>{},
      conjuntoParafuso: conjuntoParafuso,
      conjuntoParafusoInicial: Set<int>.from(nivel.conjuntoParafusoInicial),
      indiceSelecionado: null,
      listaHistorico: const <RegistroHistoricoParafuso>[],
      qtMovimento: 0,
      qtPlacaTotal: nivel.listaPlaca.length,
      dsMensagem: '',
      resolvido: false,
    );
  }

  ParafusosEstado? _restaurarPartidaSalva() {
    final PartidaParafusos? partida = ref.read(partidaRepositorioProvider).lerPartidaParafusos();

    if (partida == null) {
      return null;
    }

    final NivelParafusos nivel = ParafusosRegras.gerarNivel(partida.nrNivel);
    final Set<int> conjuntoParafuso = Set<int>.from(partida.listaParafuso);
    final Set<int> conjuntoPlacaAtiva = Set<int>.from(partida.listaIdPlacaAtiva);

    if (!ParafusosRegras.verificarPartidaValida(nivel, conjuntoParafuso, conjuntoPlacaAtiva)) {
      return null;
    }

    return ParafusosEstado(
      nrNivel: nivel.nrNivel,
      qtLinha: nivel.qtLinha,
      qtColuna: nivel.qtColuna,
      listaPlaca: nivel.listaPlaca,
      conjuntoPlacaAtiva: conjuntoPlacaAtiva,
      conjuntoPlacaCaindo: const <int>{},
      conjuntoParafuso: conjuntoParafuso,
      conjuntoParafusoInicial: Set<int>.from(nivel.conjuntoParafusoInicial),
      indiceSelecionado: null,
      listaHistorico: const <RegistroHistoricoParafuso>[],
      qtMovimento: partida.qtMovimento,
      qtPlacaTotal: nivel.listaPlaca.length,
      dsMensagem: '',
      resolvido: false,
    );
  }

  Future<void> _salvarEstadoAtual(
    int nrNivel,
    int qtMovimento,
    Set<int> conjuntoParafuso,
    Set<int> conjuntoPlacaAtiva,
  ) async {
    final List<int> listaParafuso = conjuntoParafuso.toList()..sort();
    final List<int> listaIdPlacaAtiva = conjuntoPlacaAtiva.toList()..sort();

    await ref
        .read(partidaRepositorioProvider)
        .salvarPartidaParafusos(
          PartidaParafusos(
            nrNivel: nrNivel,
            qtMovimento: qtMovimento,
            listaParafuso: listaParafuso,
            listaIdPlacaAtiva: listaIdPlacaAtiva,
          ),
        );
  }

  Future<void> tocarFuro(int indiceFuro) async {
    if (state.resolvido || state.conjuntoPlacaCaindo.isNotEmpty) {
      return;
    }

    final int qtTotalFuro = state.qtLinha * state.qtColuna;

    if (indiceFuro < 0 || indiceFuro >= qtTotalFuro) {
      return;
    }

    final int? indiceOrigem = state.indiceSelecionado;
    final bool possuiParafuso = state.conjuntoParafuso.contains(indiceFuro);
    final bool acessivel = ParafusosRegras.verificarFuroAcessivel(indiceFuro, qtTotalFuro, state.listaPlaca, state.conjuntoPlacaAtiva);

    if (indiceOrigem == null) {
      if (possuiParafuso && acessivel) {
        ref.read(vibracaoProvider).vibrarLeve();
        ref.read(somServicoProvider).tocarToque();

        state = state.copyWith(
          indiceSelecionado: indiceFuro,
          dsMensagem: 'Escolha um furo livre',
        );

        return;
      }

      if (!acessivel) {
        ref.read(somServicoProvider).tocarErro();

        state = state.copyWith(
          dsMensagem: possuiParafuso ? 'Parafuso bloqueado pela placa acima' : 'Furo bloqueado pela placa acima',
        );
      }

      return;
    }

    if (indiceOrigem == indiceFuro) {
      ref.read(somServicoProvider).tocarToque();

      state = state.copyWith(
        limparSelecao: true,
        dsMensagem: '',
      );

      return;
    }

    if (possuiParafuso) {
      if (acessivel) {
        ref.read(vibracaoProvider).vibrarLeve();
        ref.read(somServicoProvider).tocarToque();

        state = state.copyWith(
          indiceSelecionado: indiceFuro,
          dsMensagem: 'Escolha um furo livre',
        );

        return;
      }

      ref.read(somServicoProvider).tocarErro();

      state = state.copyWith(
        dsMensagem: 'Parafuso bloqueado pela placa acima',
      );

      return;
    }

    if (!acessivel) {
      ref.read(somServicoProvider).tocarErro();

      state = state.copyWith(
        dsMensagem: 'Furo bloqueado pela placa acima',
      );

      return;
    }

    final ResultadoMovimentoParafuso resultado = ParafusosRegras.moverParafuso(
      indiceOrigem,
      indiceFuro,
      qtTotalFuro,
      state.listaPlaca,
      state.conjuntoPlacaAtiva,
      state.conjuntoParafuso,
    );

    if (!resultado.alterou) {
      return;
    }

    final List<RegistroHistoricoParafuso> listaHistoricoNova = List<RegistroHistoricoParafuso>.from(state.listaHistorico)
      ..add(
        RegistroHistoricoParafuso(
          conjuntoParafuso: Set<int>.from(state.conjuntoParafuso),
          conjuntoPlacaAtiva: Set<int>.from(state.conjuntoPlacaAtiva),
        ),
      );

    final int qtMovimento = state.qtMovimento + 1;

    ref.read(vibracaoProvider).vibrarLeve();

    if (resultado.listaIdPlacaSolta.isEmpty) {
      ref.read(somServicoProvider).tocarToque();

      state = state.copyWith(
        conjuntoParafuso: resultado.conjuntoParafuso,
        conjuntoPlacaAtiva: resultado.conjuntoPlacaAtiva,
        limparSelecao: true,
        listaHistorico: listaHistoricoNova,
        qtMovimento: qtMovimento,
        dsMensagem: '',
      );

      await _salvarEstadoAtual(state.nrNivel, qtMovimento, resultado.conjuntoParafuso, resultado.conjuntoPlacaAtiva);
      return;
    }

    final int nrPartidaAtual = _nrPartida;
    final Set<int> conjuntoCaindo = Set<int>.from(resultado.listaIdPlacaSolta);

    if (!resultado.resolvido) {
      final int qtSolta = resultado.listaIdPlacaSolta.length;
      final String dsMensagem = qtSolta == 1 ? 'Placa liberada!' : '$qtSolta placas liberadas!';

      ref.read(somServicoProvider).tocarAcerto();

      state = state.copyWith(
        conjuntoParafuso: resultado.conjuntoParafuso,
        conjuntoPlacaAtiva: resultado.conjuntoPlacaAtiva,
        conjuntoPlacaCaindo: conjuntoCaindo,
        limparSelecao: true,
        listaHistorico: listaHistoricoNova,
        qtMovimento: qtMovimento,
        dsMensagem: dsMensagem,
      );

      await _salvarEstadoAtual(state.nrNivel, qtMovimento, resultado.conjuntoParafuso, resultado.conjuntoPlacaAtiva);
      await Future<void>.delayed(_tempoAnimacaoQueda);

      if (!ref.mounted || _nrPartida != nrPartidaAtual) {
        return;
      }

      state = state.copyWith(
        conjuntoPlacaCaindo: const <int>{},
      );

      return;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarVitoria();

    state = state.copyWith(
      conjuntoParafuso: resultado.conjuntoParafuso,
      conjuntoPlacaAtiva: resultado.conjuntoPlacaAtiva,
      conjuntoPlacaCaindo: conjuntoCaindo,
      limparSelecao: true,
      listaHistorico: listaHistoricoNova,
      qtMovimento: qtMovimento,
      dsMensagem: 'Todas as placas soltas!',
    );

    await ref.read(partidaRepositorioProvider).apagarPartidaParafusos();
    await ref
        .read(recordeRepositorioProvider)
        .salvarRecordeParafusos(
          RecordeParafusos(
            qtNivelConcluido: state.nrNivel,
          ),
        );
    await ref.read(hubProvider.notifier).registrarPartidaJogada();
    await Future<void>.delayed(_tempoAnimacaoQueda);

    if (!ref.mounted || _nrPartida != nrPartidaAtual) {
      return;
    }

    state = state.copyWith(
      conjuntoPlacaCaindo: const <int>{},
      resolvido: true,
    );
  }

  Future<void> desfazerMovimento() async {
    if (state.resolvido || state.conjuntoPlacaCaindo.isNotEmpty || state.listaHistorico.isEmpty) {
      return;
    }

    final List<RegistroHistoricoParafuso> listaHistoricoNova = List<RegistroHistoricoParafuso>.from(state.listaHistorico);
    final RegistroHistoricoParafuso registro = listaHistoricoNova.removeLast();
    final int qtMovimento = state.qtMovimento > 0 ? state.qtMovimento - 1 : 0;

    ref.read(vibracaoProvider).vibrarLeve();
    ref.read(somServicoProvider).tocarToque();

    state = state.copyWith(
      conjuntoParafuso: registro.conjuntoParafuso,
      conjuntoPlacaAtiva: registro.conjuntoPlacaAtiva,
      conjuntoPlacaCaindo: const <int>{},
      limparSelecao: true,
      listaHistorico: listaHistoricoNova,
      qtMovimento: qtMovimento,
      dsMensagem: '',
    );

    if (qtMovimento == 0) {
      await ref.read(partidaRepositorioProvider).apagarPartidaParafusos();
      return;
    }

    await _salvarEstadoAtual(state.nrNivel, qtMovimento, registro.conjuntoParafuso, registro.conjuntoPlacaAtiva);
  }

  void reiniciarNivel() {
    _nrPartida++;
    ref.read(partidaRepositorioProvider).apagarPartidaParafusos();

    state = state.copyWith(
      conjuntoPlacaAtiva: ParafusosRegras.criarConjuntoPlacaAtivaInicial(state.listaPlaca),
      conjuntoPlacaCaindo: const <int>{},
      conjuntoParafuso: Set<int>.from(state.conjuntoParafusoInicial),
      limparSelecao: true,
      listaHistorico: const <RegistroHistoricoParafuso>[],
      qtMovimento: 0,
      dsMensagem: '',
      resolvido: false,
    );
  }

  void avancarNivel() {
    _nrPartida++;
    ref.read(partidaRepositorioProvider).apagarPartidaParafusos();
    state = _criarEstadoNivel(state.nrNivel + 1);
  }

  @override
  ParafusosEstado build() {
    final ParafusosEstado? restaurada = _restaurarPartidaSalva();

    if (restaurada != null) {
      return restaurada;
    }

    final RecordeParafusos recorde = ref.read(recordeRepositorioProvider).lerRecordeParafusos();

    return _criarEstadoNivel(recorde.qtNivelConcluido + 1);
  }
}

final NotifierProvider<ParafusosNotifier, ParafusosEstado> parafusosProvider = NotifierProvider.autoDispose<ParafusosNotifier, ParafusosEstado>(
  ParafusosNotifier.new,
);
