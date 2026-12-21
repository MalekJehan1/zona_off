import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/persistencia/armazenamento_local.dart';
import 'package:zona_off/core/persistencia/chaves.dart';
import 'package:zona_off/core/persistencia/leitor_json.dart';

class SequenciaDiaDados {
  final int qtDia;
  final String dtUltimoJogo;

  const SequenciaDiaDados({required this.qtDia, required this.dtUltimoJogo});

  static const SequenciaDiaDados vazio = SequenciaDiaDados(qtDia: 0, dtUltimoJogo: '');
}

class RecordeDesliza {
  final int qtMovimento;
  final int qtSegundo;

  const RecordeDesliza({required this.qtMovimento, required this.qtSegundo});
}

class Recorde2048 {
  final int vlPontuacao;
  final int vlMaiorPeca;

  const Recorde2048({required this.vlPontuacao, required this.vlMaiorPeca});
}

class RecordeSudoku {
  final int qtResolvidoFacil;
  final int qtResolvidoMedio;
  final int qtResolvidoDificil;

  const RecordeSudoku({required this.qtResolvidoFacil, required this.qtResolvidoMedio, required this.qtResolvidoDificil});
}

class RecordeJogoDaVelha {
  final int qtVitoria;
  final int qtDerrota;
  final int qtEmpate;

  const RecordeJogoDaVelha({required this.qtVitoria, required this.qtDerrota, required this.qtEmpate});
}

class RecordeMemoria {
  final int qtJogadaMinima;

  const RecordeMemoria({required this.qtJogadaMinima});
}

class RecordeTubosDeCor {
  final int qtNivelConcluido;

  const RecordeTubosDeCor({required this.qtNivelConcluido});
}

class RecordeBlocos {
  final int vlPontuacao;

  const RecordeBlocos({required this.vlPontuacao});
}

class RecordeLigaCores {
  final int qtNivelConcluido;

  const RecordeLigaCores({required this.qtNivelConcluido});
}

class RecordeCobrinha {
  final int vlPontuacao;

  const RecordeCobrinha({required this.vlPontuacao});
}

class RecordeQuebraTijolos {
  final int vlPontuacao;

  const RecordeQuebraTijolos({required this.vlPontuacao});
}

class RecordeEstacionamento {
  final int qtNivelConcluido;

  const RecordeEstacionamento({
    required this.qtNivelConcluido,
  });
}

class RecordeParafusos {
  final int qtNivelConcluido;

  const RecordeParafusos({
    required this.qtNivelConcluido,
  });
}

class RecordeHexagonos {
  final int vlPontuacao;

  const RecordeHexagonos({
    required this.vlPontuacao,
  });
}

class RecordeLabirintoVeloz {
  final int qtNivelConcluido;

  const RecordeLabirintoVeloz({
    required this.qtNivelConcluido,
  });
}

class RecordePulaDegraus {
  final int vlPontuacao;

  const RecordePulaDegraus({
    required this.vlPontuacao,
  });
}

class RecordeRepositorio {
  final ArmazenamentoLocal _armazenamento;

  const RecordeRepositorio(this._armazenamento);

  SequenciaDiaDados lerSequenciaDia() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.sequenciaDia);

    return SequenciaDiaDados(qtDia: LeitorJson.lerInt(mapa, 'qt_dia'), dtUltimoJogo: LeitorJson.lerString(mapa, 'dt_ultimo_jogo'));
  }

  Future<void> salvarSequenciaDia(SequenciaDiaDados dados) async {
    await _armazenamento.salvarJson(Chaves.sequenciaDia, <String, dynamic>{'qt_dia': dados.qtDia, 'dt_ultimo_jogo': dados.dtUltimoJogo});
  }

  RecordeDesliza? lerRecordeDesliza(int qtLado) {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.montarRecordeDesliza(qtLado));
    final int qtMovimento = LeitorJson.lerInt(mapa, 'qt_movimento');

    if (qtMovimento <= 0) {
      return null;
    }

    return RecordeDesliza(qtMovimento: qtMovimento, qtSegundo: LeitorJson.lerInt(mapa, 'qt_segundo'));
  }

  Future<void> salvarRecordeDesliza(int qtLado, RecordeDesliza recorde) async {
    final RecordeDesliza? atual = lerRecordeDesliza(qtLado);

    if (atual != null) {
      final bool piorMovimento = recorde.qtMovimento > atual.qtMovimento;
      final bool empatePiorTempo = recorde.qtMovimento == atual.qtMovimento && recorde.qtSegundo >= atual.qtSegundo;

      if (piorMovimento || empatePiorTempo) {
        return;
      }
    }

    await _armazenamento.salvarJson(Chaves.montarRecordeDesliza(qtLado), <String, dynamic>{
      'qt_movimento': recorde.qtMovimento,
      'qt_segundo': recorde.qtSegundo,
    });
  }

  Recorde2048 lerRecorde2048() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recorde2048);

    return Recorde2048(vlPontuacao: LeitorJson.lerInt(mapa, 'vl_pontuacao'), vlMaiorPeca: LeitorJson.lerInt(mapa, 'vl_maior_peca'));
  }

  Future<void> salvarRecorde2048(Recorde2048 recorde) async {
    final Recorde2048 atual = lerRecorde2048();
    final int vlPontuacao = recorde.vlPontuacao > atual.vlPontuacao ? recorde.vlPontuacao : atual.vlPontuacao;
    final int vlMaiorPeca = recorde.vlMaiorPeca > atual.vlMaiorPeca ? recorde.vlMaiorPeca : atual.vlMaiorPeca;

    await _armazenamento.salvarJson(Chaves.recorde2048, <String, dynamic>{'vl_pontuacao': vlPontuacao, 'vl_maior_peca': vlMaiorPeca});
  }

  RecordeSudoku lerRecordeSudoku() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeSudoku);

    return RecordeSudoku(
      qtResolvidoFacil: LeitorJson.lerInt(mapa, 'qt_resolvido_facil'),
      qtResolvidoMedio: LeitorJson.lerInt(mapa, 'qt_resolvido_medio'),
      qtResolvidoDificil: LeitorJson.lerInt(mapa, 'qt_resolvido_dificil'),
    );
  }

  Future<void> salvarRecordeSudoku(RecordeSudoku recorde) async {
    await _armazenamento.salvarJson(Chaves.recordeSudoku, <String, dynamic>{
      'qt_resolvido_facil': recorde.qtResolvidoFacil,
      'qt_resolvido_medio': recorde.qtResolvidoMedio,
      'qt_resolvido_dificil': recorde.qtResolvidoDificil,
    });
  }

  RecordeJogoDaVelha lerRecordeJogoDaVelha() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeJogoDaVelha);

    return RecordeJogoDaVelha(
      qtVitoria: LeitorJson.lerInt(mapa, 'qt_vitoria'),
      qtDerrota: LeitorJson.lerInt(mapa, 'qt_derrota'),
      qtEmpate: LeitorJson.lerInt(mapa, 'qt_empate'),
    );
  }

  Future<void> salvarRecordeJogoDaVelha(RecordeJogoDaVelha recorde) async {
    await _armazenamento.salvarJson(Chaves.recordeJogoDaVelha, <String, dynamic>{
      'qt_vitoria': recorde.qtVitoria,
      'qt_derrota': recorde.qtDerrota,
      'qt_empate': recorde.qtEmpate,
    });
  }

  RecordeMemoria? lerRecordeMemoria() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeMemoria);
    final int qtJogada = LeitorJson.lerInt(mapa, 'qt_jogada_minima');

    if (qtJogada <= 0) {
      return null;
    }

    return RecordeMemoria(
      qtJogadaMinima: qtJogada,
    );
  }

  Future<void> salvarRecordeMemoria(RecordeMemoria recorde) async {
    final RecordeMemoria? atual = lerRecordeMemoria();

    if (atual != null && recorde.qtJogadaMinima >= atual.qtJogadaMinima) {
      return;
    }

    await _armazenamento.salvarJson(Chaves.recordeMemoria, <String, dynamic>{'qt_jogada_minima': recorde.qtJogadaMinima});
  }

  RecordeTubosDeCor lerRecordeTubosDeCor() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeTubosDeCor);
    final int qtNivelConcluido = LeitorJson.lerInt(mapa, 'qt_nivel_concluido');

    return RecordeTubosDeCor(
      qtNivelConcluido: qtNivelConcluido < 0 ? 0 : qtNivelConcluido,
    );
  }

  Future<void> salvarRecordeTubosDeCor(RecordeTubosDeCor recorde) async {
    final RecordeTubosDeCor atual = lerRecordeTubosDeCor();

    if (recorde.qtNivelConcluido <= atual.qtNivelConcluido) {
      return;
    }

    await _armazenamento.salvarJson(Chaves.recordeTubosDeCor, <String, dynamic>{'qt_nivel_concluido': recorde.qtNivelConcluido});
  }

  RecordeBlocos lerRecordeBlocos() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeBlocos);
    final int vlPontuacao = LeitorJson.lerInt(mapa, 'vl_pontuacao');

    return RecordeBlocos(
      vlPontuacao: vlPontuacao < 0 ? 0 : vlPontuacao,
    );
  }

  Future<void> salvarRecordeBlocos(RecordeBlocos recorde) async {
    final RecordeBlocos atual = lerRecordeBlocos();

    if (recorde.vlPontuacao <= atual.vlPontuacao) {
      return;
    }

    await _armazenamento.salvarJson(Chaves.recordeBlocos, <String, dynamic>{'vl_pontuacao': recorde.vlPontuacao});
  }

  RecordeLigaCores lerRecordeLigaCores() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeLigaCores);
    final int qtNivelConcluido = LeitorJson.lerInt(mapa, 'qt_nivel_concluido');

    return RecordeLigaCores(
      qtNivelConcluido: qtNivelConcluido < 0 ? 0 : qtNivelConcluido,
    );
  }

  Future<void> salvarRecordeLigaCores(RecordeLigaCores recorde) async {
    final RecordeLigaCores atual = lerRecordeLigaCores();

    if (recorde.qtNivelConcluido <= atual.qtNivelConcluido) {
      return;
    }

    await _armazenamento.salvarJson(Chaves.recordeLigaCores, <String, dynamic>{'qt_nivel_concluido': recorde.qtNivelConcluido});
  }

  RecordeCobrinha lerRecordeCobrinha() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeCobrinha);
    final int vlPontuacao = LeitorJson.lerInt(mapa, 'vl_pontuacao');

    return RecordeCobrinha(
      vlPontuacao: vlPontuacao < 0 ? 0 : vlPontuacao,
    );
  }

  Future<void> salvarRecordeCobrinha(RecordeCobrinha recorde) async {
    final RecordeCobrinha atual = lerRecordeCobrinha();

    if (recorde.vlPontuacao <= atual.vlPontuacao) {
      return;
    }

    await _armazenamento.salvarJson(Chaves.recordeCobrinha, <String, dynamic>{'vl_pontuacao': recorde.vlPontuacao});
  }

  RecordeQuebraTijolos lerRecordeQuebraTijolos() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeQuebraTijolos);
    final int vlPontuacao = LeitorJson.lerInt(mapa, 'vl_pontuacao');

    return RecordeQuebraTijolos(
      vlPontuacao: vlPontuacao < 0 ? 0 : vlPontuacao,
    );
  }

  Future<void> salvarRecordeQuebraTijolos(RecordeQuebraTijolos recorde) async {
    final RecordeQuebraTijolos atual = lerRecordeQuebraTijolos();

    if (recorde.vlPontuacao <= atual.vlPontuacao) {
      return;
    }

    await _armazenamento.salvarJson(Chaves.recordeQuebraTijolos, <String, dynamic>{'vl_pontuacao': recorde.vlPontuacao});
  }

  RecordeEstacionamento lerRecordeEstacionamento() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeEstacionamento);
    final int qtNivelConcluido = LeitorJson.lerInt(mapa, 'qt_nivel_concluido');

    return RecordeEstacionamento(
      qtNivelConcluido: qtNivelConcluido < 0 ? 0 : qtNivelConcluido,
    );
  }

  Future<void> salvarRecordeEstacionamento(RecordeEstacionamento recorde) async {
    final RecordeEstacionamento atual = lerRecordeEstacionamento();

    if (recorde.qtNivelConcluido <= atual.qtNivelConcluido) {
      return;
    }

    await _armazenamento.salvarJson(
      Chaves.recordeEstacionamento,
      <String, dynamic>{
        'qt_nivel_concluido': recorde.qtNivelConcluido,
      },
    );
  }

  RecordeParafusos lerRecordeParafusos() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeParafusos);
    final int qtNivelConcluido = LeitorJson.lerInt(mapa, 'qt_nivel_concluido');

    return RecordeParafusos(
      qtNivelConcluido: qtNivelConcluido < 0 ? 0 : qtNivelConcluido,
    );
  }

  Future<void> salvarRecordeParafusos(RecordeParafusos recorde) async {
    final RecordeParafusos atual = lerRecordeParafusos();

    if (recorde.qtNivelConcluido <= atual.qtNivelConcluido) {
      return;
    }

    await _armazenamento.salvarJson(
      Chaves.recordeParafusos,
      <String, dynamic>{
        'qt_nivel_concluido': recorde.qtNivelConcluido,
      },
    );
  }

  RecordeHexagonos lerRecordeHexagonos() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeHexagonos);
    final int vlPontuacao = LeitorJson.lerInt(mapa, 'vl_pontuacao');

    return RecordeHexagonos(
      vlPontuacao: vlPontuacao < 0 ? 0 : vlPontuacao,
    );
  }

  Future<void> salvarRecordeHexagonos(RecordeHexagonos recorde) async {
    final RecordeHexagonos atual = lerRecordeHexagonos();

    if (recorde.vlPontuacao <= atual.vlPontuacao) {
      return;
    }

    await _armazenamento.salvarJson(
      Chaves.recordeHexagonos,
      <String, dynamic>{
        'vl_pontuacao': recorde.vlPontuacao,
      },
    );
  }

  RecordeLabirintoVeloz lerRecordeLabirintoVeloz() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordeLabirintoVeloz);
    final int qtNivelConcluido = LeitorJson.lerInt(mapa, 'qt_nivel_concluido');

    return RecordeLabirintoVeloz(
      qtNivelConcluido: qtNivelConcluido < 0 ? 0 : qtNivelConcluido,
    );
  }

  Future<void> salvarRecordeLabirintoVeloz(RecordeLabirintoVeloz recorde) async {
    final RecordeLabirintoVeloz atual = lerRecordeLabirintoVeloz();

    if (recorde.qtNivelConcluido <= atual.qtNivelConcluido) {
      return;
    }

    await _armazenamento.salvarJson(
      Chaves.recordeLabirintoVeloz,
      <String, dynamic>{
        'qt_nivel_concluido': recorde.qtNivelConcluido,
      },
    );
  }

  RecordePulaDegraus lerRecordePulaDegraus() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.recordePulaDegraus);
    final int vlPontuacao = LeitorJson.lerInt(mapa, 'vl_pontuacao');

    return RecordePulaDegraus(
      vlPontuacao: vlPontuacao < 0 ? 0 : vlPontuacao,
    );
  }

  Future<void> salvarRecordePulaDegraus(RecordePulaDegraus recorde) async {
    final RecordePulaDegraus atual = lerRecordePulaDegraus();

    if (recorde.vlPontuacao <= atual.vlPontuacao) {
      return;
    }

    await _armazenamento.salvarJson(
      Chaves.recordePulaDegraus,
      <String, dynamic>{
        'vl_pontuacao': recorde.vlPontuacao,
      },
    );
  }
}

final Provider<RecordeRepositorio> recordeRepositorioProvider = Provider<RecordeRepositorio>((Ref ref) {
  return RecordeRepositorio(ref.watch(armazenamentoLocalProvider));
});
