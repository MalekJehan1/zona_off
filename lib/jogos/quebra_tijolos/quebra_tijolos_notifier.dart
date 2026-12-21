import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/hub/hub_notifier.dart';
import 'package:zona_off/jogos/quebra_tijolos/quebra_tijolos_estado.dart';
import 'package:zona_off/jogos/quebra_tijolos/quebra_tijolos_regras.dart';

class QuebraTijolosNotifier extends Notifier<QuebraTijolosEstado> {
  static const String _dsMensagemLancar = 'Arraste a raquete e toque para lançar a bola';
  static const String _dsMensagemJogando = 'Arraste para rebater a bola';
  static const String _dsMensagemPausado = 'Jogo pausado';

  QuebraTijolosEstado _criarPartida() {
    final RecordeQuebraTijolos recorde = ref.read(recordeRepositorioProvider).lerRecordeQuebraTijolos();
    final List<TijoloQuebra> listaFase = QuebraTijolosRegras.gerarFase(1);

    return QuebraTijolosEstado(
      nrFase: 1,
      qtVida: QuebraTijolosRegras.qtVidaInicial,
      qtTijoloRestante: listaFase.length,
      vlPontuacao: 0,
      vlRecorde: recorde.vlPontuacao,
      bolaPresa: true,
      pausado: false,
      fimDeJogo: false,
      novoRecorde: false,
      dsMensagem: _dsMensagemLancar,
    );
  }

  void lancarBola() {
    if (state.fimDeJogo || state.pausado || !state.bolaPresa) {
      return;
    }

    ref.read(vibracaoProvider).vibrarLeve();
    ref.read(somServicoProvider).tocarToque();
    state = state.copyWith(bolaPresa: false, dsMensagem: _dsMensagemJogando);
  }

  void alternarPausa() {
    if (state.fimDeJogo) {
      return;
    }

    final bool novoPausado = !state.pausado;

    state = state.copyWith(pausado: novoPausado, dsMensagem: novoPausado ? _dsMensagemPausado : (state.bolaPresa ? _dsMensagemLancar : _dsMensagemJogando));
  }

  void pausarPartida() {
    if (state.fimDeJogo || state.pausado) {
      return;
    }

    state = state.copyWith(pausado: true, dsMensagem: _dsMensagemPausado);
  }

  void reiniciarPartida() {
    state = _criarPartida();
  }

  Future<void> registrarPontuacao(int vlPontuacaoGanha, int qtTijoloRestante) async {
    if (state.fimDeJogo) {
      return;
    }

    final int vlPontuacao = state.vlPontuacao + vlPontuacaoGanha;
    final bool bateuRecorde = vlPontuacao > state.vlRecorde;
    final int vlRecorde = bateuRecorde ? vlPontuacao : state.vlRecorde;

    ref.read(vibracaoProvider).vibrarLeve();
    ref.read(somServicoProvider).tocarAcerto();

    state = state.copyWith(qtTijoloRestante: qtTijoloRestante, vlPontuacao: vlPontuacao, vlRecorde: vlRecorde, novoRecorde: state.novoRecorde || bateuRecorde);

    if (!bateuRecorde) {
      return;
    }

    await ref
        .read(recordeRepositorioProvider)
        .salvarRecordeQuebraTijolos(
          RecordeQuebraTijolos(
            vlPontuacao: vlPontuacao,
          ),
        );
  }

  Future<void> registrarPerdaVida(int qtVidaRestante) async {
    if (state.fimDeJogo) {
      return;
    }

    if (qtVidaRestante <= 0) {
      state = state.copyWith(qtVida: 0, bolaPresa: true, pausado: false, fimDeJogo: true, dsMensagem: 'Fim de jogo!');
      ref.read(vibracaoProvider).vibrarSucesso();
      ref.read(somServicoProvider).tocarDerrota();
      await ref
          .read(recordeRepositorioProvider)
          .salvarRecordeQuebraTijolos(
            RecordeQuebraTijolos(
              vlPontuacao: state.vlPontuacao,
            ),
          );
      await ref.read(hubProvider.notifier).registrarPartidaJogada();
      return;
    }

    ref.read(vibracaoProvider).vibrarLeve();
    ref.read(somServicoProvider).tocarErro();
    state = state.copyWith(qtVida: qtVidaRestante, bolaPresa: true, dsMensagem: _dsMensagemLancar);
  }

  void registrarConclusaoFase(int nrNovaFase, int qtTijoloNovaFase) {
    if (state.fimDeJogo) {
      return;
    }

    ref.read(vibracaoProvider).vibrarSucesso();
    ref.read(somServicoProvider).tocarVitoria();
    state = state.copyWith(nrFase: nrNovaFase, qtTijoloRestante: qtTijoloNovaFase, bolaPresa: true, dsMensagem: 'Fase $nrNovaFase! Toque para lançar');
  }

  @override
  QuebraTijolosEstado build() {
    return _criarPartida();
  }
}

final NotifierProvider<QuebraTijolosNotifier, QuebraTijolosEstado> quebraTijolosProvider =
    NotifierProvider.autoDispose<QuebraTijolosNotifier, QuebraTijolosEstado>(QuebraTijolosNotifier.new);
