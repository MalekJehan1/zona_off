import 'package:zona_off/jogos/memoria/memoria_regras.dart';

class MemoriaEstado {
  final List<CartaMemoria> listaCarta;
  final List<int> listaIndiceAberta;
  final int qtJogada;
  final int? qtJogadaRecorde;
  final bool bloqueado;
  final bool concluido;
  final bool novoRecorde;

  const MemoriaEstado({
    required this.listaCarta,
    required this.listaIndiceAberta,
    required this.qtJogada,
    required this.qtJogadaRecorde,
    required this.bloqueado,
    required this.concluido,
    required this.novoRecorde,
  });

  MemoriaEstado copyWith({
    List<CartaMemoria>? listaCarta,
    List<int>? listaIndiceAberta,
    int? qtJogada,
    int? qtJogadaRecorde,
    bool? bloqueado,
    bool? concluido,
    bool? novoRecorde,
  }) {
    return MemoriaEstado(
      listaCarta: listaCarta ?? this.listaCarta,
      listaIndiceAberta: listaIndiceAberta ?? this.listaIndiceAberta,
      qtJogada: qtJogada ?? this.qtJogada,
      qtJogadaRecorde: qtJogadaRecorde ?? this.qtJogadaRecorde,
      bloqueado: bloqueado ?? this.bloqueado,
      concluido: concluido ?? this.concluido,
      novoRecorde: novoRecorde ?? this.novoRecorde,
    );
  }
}
