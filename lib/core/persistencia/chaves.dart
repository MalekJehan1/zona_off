class Chaves {
  const Chaves._();

  static const String versaoDados = 'versao_dados';
  static const String ajustes = 'ajustes';
  static const String sequenciaDia = 'sequencia_dia';
  static const String recordeDeslizaPrefixo = 'recorde.desliza_numeros';
  static const String recorde2048 = 'recorde.2048';
  static const String recordeSudoku = 'recorde.sudoku';
  static const String recordeJogoDaVelha = 'recorde.jogo_da_velha';
  static const String recordeMemoria = 'recorde.memoria';
  static const String recordeTubosDeCor = 'recorde.tubos_de_cor';
  static const String recordeBlocos = 'recorde.blocos';
  static const String recordeLigaCores = 'recorde.liga_cores';
  static const String recordeCobrinha = 'recorde.cobrinha';
  static const String recordeQuebraTijolos = 'recorde.quebra_tijolos';

  static const int versaoAtual = 1;

  static String montarRecordeDesliza(int qtLado) {
    return '$recordeDeslizaPrefixo.$qtLado';
  }

  static Set<String> listarTodasPermitidas() {
    final Set<String> listaChave = <String>{
      versaoDados,
      ajustes,
      sequenciaDia,
      recorde2048,
      recordeSudoku,
      recordeJogoDaVelha,
      recordeMemoria,
      recordeTubosDeCor,
      recordeBlocos,
      recordeLigaCores,
      recordeCobrinha,
      recordeQuebraTijolos,
    };

    for (int qtLado = 3; qtLado <= 8; qtLado++) {
      listaChave.add(montarRecordeDesliza(qtLado));
    }

    return listaChave;
  }
}
