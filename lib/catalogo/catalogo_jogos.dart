import 'package:flutter/material.dart';
import 'package:zona_off/catalogo/jogo_info.dart';
import 'package:zona_off/core/persistencia/chaves.dart';
import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/hub/miniaturas/miniatura_2048_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_blocos_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_cobrinha_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_desliza_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_estacionamento_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_hexagonos_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_labirinto_veloz_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_liga_cores_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_memoria_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_parafusos_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_pula_degraus_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_quebra_tijolos_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_sudoku_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_tubos_widget.dart';
import 'package:zona_off/hub/miniaturas/miniatura_velha_widget.dart';
import 'package:zona_off/jogos/blocos/blocos_page.dart';
import 'package:zona_off/jogos/cobrinha/cobrinha_page.dart';
import 'package:zona_off/jogos/desliza_numeros/desliza_numeros_page.dart';
import 'package:zona_off/jogos/desliza_numeros/desliza_numeros_regras.dart';
import 'package:zona_off/jogos/estacionamento/estacionamento_page.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_page.dart';
import 'package:zona_off/jogos/jogo_2048/jogo_2048_page.dart';
import 'package:zona_off/jogos/jogo_da_velha/jogo_da_velha_page.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_page.dart';
import 'package:zona_off/jogos/liga_cores/liga_cores_page.dart';
import 'package:zona_off/jogos/memoria/memoria_page.dart';
import 'package:zona_off/jogos/parafusos/parafusos_page.dart';
import 'package:zona_off/jogos/pula_degraus/pula_degraus_page.dart';
import 'package:zona_off/jogos/quebra_tijolos/quebra_tijolos_page.dart';
import 'package:zona_off/jogos/sudoku/sudoku_page.dart';
import 'package:zona_off/jogos/tubos_de_cor/tubos_de_cor_page.dart';

String _formatarRecordeDesliza(RecordeRepositorio repositorio) {
  final RecordeDesliza? recorde = repositorio.lerRecordeDesliza(4);

  if (recorde == null) {
    return 'Sem recorde (4×4)';
  }

  return '4×4: ${recorde.qtMovimento} mov · ${DeslizaNumerosRegras.formatarTempo(recorde.qtSegundo)}';
}

String _formatarRecorde2048(RecordeRepositorio repositorio) {
  final Recorde2048 recorde = repositorio.lerRecorde2048();

  return 'Recorde: ${recorde.vlPontuacao} pts';
}

String _formatarRecordeSudoku(RecordeRepositorio repositorio) {
  final RecordeSudoku recorde = repositorio.lerRecordeSudoku();
  final int qtTotal = recorde.qtResolvidoFacil + recorde.qtResolvidoMedio + recorde.qtResolvidoDificil;

  return '$qtTotal resolvidos';
}

String _formatarRecordeVelha(RecordeRepositorio repositorio) {
  final RecordeJogoDaVelha recorde = repositorio.lerRecordeJogoDaVelha();

  return '${recorde.qtVitoria} vitórias';
}

String _formatarRecordeMemoria(RecordeRepositorio repositorio) {
  final RecordeMemoria? recorde = repositorio.lerRecordeMemoria();

  if (recorde == null) {
    return 'Sem recorde';
  }

  return 'Melhor: ${recorde.qtJogadaMinima} jogadas';
}

String _formatarRecordeTubosDeCor(RecordeRepositorio repositorio) {
  final RecordeTubosDeCor recorde = repositorio.lerRecordeTubosDeCor();
  final int nrNivelAtual = recorde.qtNivelConcluido + 1;

  return 'Nível $nrNivelAtual';
}

String _formatarRecordeBlocos(RecordeRepositorio repositorio) {
  final RecordeBlocos recorde = repositorio.lerRecordeBlocos();

  return 'Recorde: ${recorde.vlPontuacao} pts';
}

String _formatarRecordeLigaCores(RecordeRepositorio repositorio) {
  final RecordeLigaCores recorde = repositorio.lerRecordeLigaCores();
  final int nrNivelAtual = recorde.qtNivelConcluido + 1;

  return 'Nível $nrNivelAtual';
}

String _formatarRecordeCobrinha(RecordeRepositorio repositorio) {
  final RecordeCobrinha recorde = repositorio.lerRecordeCobrinha();

  return 'Recorde: ${recorde.vlPontuacao} pts';
}

String _formatarRecordeQuebraTijolos(RecordeRepositorio repositorio) {
  final RecordeQuebraTijolos recorde = repositorio.lerRecordeQuebraTijolos();

  return 'Recorde: ${recorde.vlPontuacao} pts';
}

String _formatarRecordeEstacionamento(RecordeRepositorio repositorio) {
  final RecordeEstacionamento recorde = repositorio.lerRecordeEstacionamento();
  final int nrNivelAtual = recorde.qtNivelConcluido + 1;

  return 'Nível $nrNivelAtual';
}

String _formatarRecordeParafusos(RecordeRepositorio repositorio) {
  final RecordeParafusos recorde = repositorio.lerRecordeParafusos();
  final int nrNivelAtual = recorde.qtNivelConcluido + 1;

  return 'Nível $nrNivelAtual';
}

String _formatarRecordeHexagonos(RecordeRepositorio repositorio) {
  final RecordeHexagonos recorde = repositorio.lerRecordeHexagonos();

  return 'Recorde: ${recorde.vlPontuacao} pts';
}

String _formatarRecordeLabirintoVeloz(RecordeRepositorio repositorio) {
  final RecordeLabirintoVeloz recorde = repositorio.lerRecordeLabirintoVeloz();
  final int nrNivelAtual = recorde.qtNivelConcluido + 1;

  return 'Nível $nrNivelAtual';
}

String _formatarRecordePulaDegraus(RecordeRepositorio repositorio) {
  final RecordePulaDegraus recorde = repositorio.lerRecordePulaDegraus();

  return 'Recorde: ${recorde.vlPontuacao} pts';
}

final List<JogoInfo> listaJogo = <JogoInfo>[
  JogoInfo(
    idJogo: 'desliza_numeros',
    nmJogo: 'Desliza Números',
    dsResumo: 'Resolva o 4×4 no menor número de movimentos',
    dsEmoji: '🔢',
    categoria: CategoriaJogo.numeros,
    disponivel: true,
    construtorPagina: (BuildContext context) => const DeslizaNumerosPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaDeslizaWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoDeslizaInicio, cores.corCartaoDeslizaFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeDesliza(repositorio),
    dsChavePartida: Chaves.partidaDesliza,
  ),
  JogoInfo(
    idJogo: 'jogo_2048',
    nmJogo: '2048',
    dsResumo: 'Combine peças até chegar em 2048',
    dsEmoji: '🧩',
    categoria: CategoriaJogo.numeros,
    disponivel: true,
    construtorPagina: (BuildContext context) => const Jogo2048Page(),
    construtorMiniatura: (BuildContext context) => const Miniatura2048Widget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartao2048Inicio, cores.corCartao2048Fim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecorde2048(repositorio),
    dsChavePartida: Chaves.partida2048,
  ),
  JogoInfo(
    idJogo: 'sudoku',
    nmJogo: 'Sudoku',
    dsResumo: 'Três dificuldades com solução única',
    dsEmoji: '📐',
    categoria: CategoriaJogo.logica,
    disponivel: true,
    construtorPagina: (BuildContext context) => const SudokuPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaSudokuWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoSudokuInicio, cores.corCartaoSudokuFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeSudoku(repositorio),
    dsChavePartida: Chaves.partidaSudoku,
  ),
  JogoInfo(
    idJogo: 'jogo_da_velha',
    nmJogo: 'Jogo da Velha',
    dsResumo: 'Desafie a CPU ou jogue em 2 pessoas',
    dsEmoji: '❌',
    categoria: CategoriaJogo.classicos,
    disponivel: true,
    construtorPagina: (BuildContext context) => const JogoDaVelhaPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaVelhaWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoVelhaInicio, cores.corCartaoVelhaFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeVelha(repositorio),
  ),
  JogoInfo(
    idJogo: 'memoria',
    nmJogo: 'Memória',
    dsResumo: 'Encontre os 8 pares com menos jogadas',
    dsEmoji: '🧠',
    categoria: CategoriaJogo.classicos,
    disponivel: true,
    construtorPagina: (BuildContext context) => const MemoriaPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaMemoriaWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoMemoriaInicio, cores.corCartaoMemoriaFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeMemoria(repositorio),
  ),
  JogoInfo(
    idJogo: 'tubos_de_cor',
    nmJogo: 'Tubos de Cor',
    dsResumo: 'Separe as cores em cada tubo',
    dsEmoji: '🧪',
    categoria: CategoriaJogo.logica,
    disponivel: true,
    construtorPagina: (BuildContext context) => const TubosDeCorPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaTubosWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoTubosInicio, cores.corCartaoTubosFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeTubosDeCor(repositorio),
  ),
  JogoInfo(
    idJogo: 'blocos',
    nmJogo: 'Blocos',
    dsResumo: 'Encaixe peças para limpar linhas',
    dsEmoji: '🧱',
    categoria: CategoriaJogo.logica,
    disponivel: true,
    construtorPagina: (BuildContext context) => const BlocosPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaBlocosWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoBlocosInicio, cores.corCartaoBlocosFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeBlocos(repositorio),
    dsChavePartida: Chaves.partidaBlocos,
  ),
  JogoInfo(
    idJogo: 'liga_cores',
    nmJogo: 'Liga Cores',
    dsResumo: 'Ligue pontos iguais sem cruzar',
    dsEmoji: '🌈',
    categoria: CategoriaJogo.logica,
    disponivel: true,
    construtorPagina: (BuildContext context) => const LigaCoresPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaLigaCoresWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoLigaCoresInicio, cores.corCartaoLigaCoresFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeLigaCores(repositorio),
    dsChavePartida: Chaves.partidaLigaCores,
  ),
  JogoInfo(
    idJogo: 'cobrinha',
    nmJogo: 'Cobrinha',
    dsResumo: 'Cresça sem bater nas paredes',
    dsEmoji: '🐍',
    categoria: CategoriaJogo.acao,
    disponivel: true,
    construtorPagina: (BuildContext context) => const CobrinhaPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaCobrinhaWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoCobrinhaInicio, cores.corCartaoCobrinhaFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeCobrinha(repositorio),
  ),
  JogoInfo(
    idJogo: 'estacionamento',
    nmJogo: 'Estacionamento',
    dsResumo: 'Libere a saída no trânsito',
    dsEmoji: '🚗',
    categoria: CategoriaJogo.logica,
    disponivel: true,
    construtorPagina: (BuildContext context) => const EstacionamentoPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaEstacionamentoWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoEstacionamentoInicio, cores.corCartaoEstacionamentoFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeEstacionamento(repositorio),
    dsChavePartida: Chaves.partidaEstacionamento,
  ),
  JogoInfo(
    idJogo: 'parafusos',
    nmJogo: 'Parafusos',
    dsResumo: 'Solte as peças na ordem certa',
    dsEmoji: '🔩',
    categoria: CategoriaJogo.logica,
    disponivel: true,
    construtorPagina: (BuildContext context) => const ParafusosPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaParafusosWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoParafusosInicio, cores.corCartaoParafusosFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeParafusos(repositorio),
    dsChavePartida: Chaves.partidaParafusos,
  ),
  JogoInfo(
    idJogo: 'labirinto_veloz',
    nmJogo: 'Labirinto Veloz',
    dsResumo: 'Encontre a saída antes do tempo',
    dsEmoji: '🌀',
    categoria: CategoriaJogo.acao,
    disponivel: true,
    construtorPagina: (BuildContext context) => const LabirintoVelozPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaLabirintoVelozWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoLabirintoVelozInicio, cores.corCartaoLabirintoVelozFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeLabirintoVeloz(repositorio),
    dsChavePartida: Chaves.partidaLabirintoVeloz,
  ),
  JogoInfo(
    idJogo: 'hexagonos',
    nmJogo: 'Hexágonos',
    dsResumo: 'Combine peças em grade hexagonal',
    dsEmoji: '🔷',
    categoria: CategoriaJogo.logica,
    disponivel: true,
    construtorPagina: (BuildContext context) => const HexagonosPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaHexagonosWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoHexagonosInicio, cores.corCartaoHexagonosFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeHexagonos(repositorio),
    dsChavePartida: Chaves.partidaHexagonos,
  ),
  JogoInfo(
    idJogo: 'quebra_tijolos',
    nmJogo: 'Quebra-Tijolos',
    dsResumo: 'Rebata a bola e limpe a parede',
    dsEmoji: '🏓',
    categoria: CategoriaJogo.acao,
    disponivel: true,
    construtorPagina: (BuildContext context) => const QuebraTijolosPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaQuebraTijolosWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoQuebraTijolosInicio, cores.corCartaoQuebraTijolosFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordeQuebraTijolos(repositorio),
  ),
  JogoInfo(
    idJogo: 'pula_degraus',
    nmJogo: 'Pula-Degraus',
    dsResumo: 'Suba o máximo sem cair',
    dsEmoji: '🦊',
    categoria: CategoriaJogo.acao,
    disponivel: true,
    construtorPagina: (BuildContext context) => const PulaDegrausPage(),
    construtorMiniatura: (BuildContext context) => const MiniaturaPulaDegrausWidget(),
    buscarCoresCartao: (CoresJogo cores) => <Color>[cores.corCartaoPulaDegrausInicio, cores.corCartaoPulaDegrausFim],
    formatarRecorde: (RecordeRepositorio repositorio) => _formatarRecordePulaDegraus(repositorio),
  ),
];

JogoInfo? buscarJogoPorId(String idJogo) {
  for (final JogoInfo jogo in listaJogo) {
    if (jogo.idJogo == idJogo) {
      return jogo;
    }
  }

  return null;
}

List<JogoInfo> listarJogosDisponiveis() {
  final List<JogoInfo> listaDisponivel = <JogoInfo>[];

  for (final JogoInfo jogo in listaJogo) {
    if (jogo.disponivel) {
      listaDisponivel.add(jogo);
    }
  }

  return listaDisponivel;
}
