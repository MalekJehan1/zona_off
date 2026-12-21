import 'package:flame_audio/flame_audio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/ajustes/ajustes_notifier.dart';

typedef ReprodutorSom = Future<void> Function(String nmArquivo);

class SomServico {
  static const String _dsPrefixo = 'assets/sons/';
  static const String nmArquivoToque = 'toque.wav';
  static const String nmArquivoAcerto = 'acerto.wav';
  static const String nmArquivoErro = 'erro.wav';
  static const String nmArquivoVitoria = 'vitoria.wav';
  static const String nmArquivoDerrota = 'derrota.wav';

  static const List<String> _listaArquivo = <String>[
    nmArquivoToque,
    nmArquivoAcerto,
    nmArquivoErro,
    nmArquivoVitoria,
    nmArquivoDerrota,
  ];

  final bool Function() _verificarAtivo;
  final ReprodutorSom _tocar;

  const SomServico(
    this._verificarAtivo, {
    ReprodutorSom? tocar,
  }) : _tocar = tocar ?? _tocarComFlameAudio;

  static Future<void> inicializarCache() async {
    try {
      FlameAudio.updatePrefix(_dsPrefixo);
      await FlameAudio.audioCache.loadAll(_listaArquivo);
    } catch (_) {
      return;
    }
  }

  static Future<void> _tocarComFlameAudio(String nmArquivo) async {
    await FlameAudio.play(
      nmArquivo,
      volume: 0.7,
    );
  }

  Future<void> _dispararSom(String nmArquivo) async {
    if (!_verificarAtivo()) {
      return;
    }

    try {
      await _tocar(nmArquivo);
    } catch (_) {
      return;
    }
  }

  Future<void> tocarToque() async {
    await _dispararSom(nmArquivoToque);
  }

  Future<void> tocarAcerto() async {
    await _dispararSom(nmArquivoAcerto);
  }

  Future<void> tocarErro() async {
    await _dispararSom(nmArquivoErro);
  }

  Future<void> tocarVitoria() async {
    await _dispararSom(nmArquivoVitoria);
  }

  Future<void> tocarDerrota() async {
    await _dispararSom(nmArquivoDerrota);
  }
}

final Provider<SomServico> somServicoProvider = Provider<SomServico>((Ref ref) {
  bool verificarAtivo() {
    return ref.read(ajustesProvider).som;
  }

  return SomServico(verificarAtivo);
});
