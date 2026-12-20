import 'package:zona_off/core/persistencia/recorde_repositorio.dart';
import 'package:zona_off/jogos/sudoku/sudoku_regras.dart';

class SudokuEstado {
  final DificuldadeSudoku dificuldade;
  final List<int> listaDada;
  final List<int> listaAtual;
  final Set<int> listaConflito;
  final int? indiceSelecionado;
  final bool gerando;
  final bool resolvido;
  final RecordeSudoku recorde;

  const SudokuEstado({
    required this.dificuldade,
    required this.listaDada,
    required this.listaAtual,
    required this.listaConflito,
    required this.indiceSelecionado,
    required this.gerando,
    required this.resolvido,
    required this.recorde,
  });

  SudokuEstado copyWith({
    DificuldadeSudoku? dificuldade,
    List<int>? listaDada,
    List<int>? listaAtual,
    Set<int>? listaConflito,
    int? indiceSelecionado,
    bool limparSelecao = false,
    bool? gerando,
    bool? resolvido,
    RecordeSudoku? recorde,
  }) {
    return SudokuEstado(
      dificuldade: dificuldade ?? this.dificuldade,
      listaDada: listaDada ?? this.listaDada,
      listaAtual: listaAtual ?? this.listaAtual,
      listaConflito: listaConflito ?? this.listaConflito,
      indiceSelecionado: limparSelecao ? null : (indiceSelecionado ?? this.indiceSelecionado),
      gerando: gerando ?? this.gerando,
      resolvido: resolvido ?? this.resolvido,
      recorde: recorde ?? this.recorde,
    );
  }
}
