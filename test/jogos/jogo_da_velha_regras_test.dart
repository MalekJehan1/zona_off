import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/jogo_da_velha/jogo_da_velha_regras.dart';

bool _verificarJogadorXConsegueVencer(List<String> listaCasa) {
  final String? dsVencedor = JogoDaVelhaRegras.verificarVencedor(listaCasa);

  if (dsVencedor == JogoDaVelhaRegras.simboloX) {
    return true;
  }

  if (dsVencedor != null) {
    return false;
  }

  for (final int indiceX in JogoDaVelhaRegras.listarCasasLivres(listaCasa)) {
    final List<String> listaAposX = List<String>.from(listaCasa);
    listaAposX[indiceX] = JogoDaVelhaRegras.simboloX;

    final String? dsFimX = JogoDaVelhaRegras.verificarVencedor(listaAposX);

    if (dsFimX == JogoDaVelhaRegras.simboloX) {
      return true;
    }

    if (dsFimX != null) {
      continue;
    }

    final int indiceO = JogoDaVelhaRegras.escolherJogadaMinimax(listaAposX);
    final List<String> listaAposO = List<String>.from(listaAposX);
    listaAposO[indiceO] = JogoDaVelhaRegras.simboloO;

    if (_verificarJogadorXConsegueVencer(listaAposO)) {
      return true;
    }
  }

  return false;
}

void main() {
  group('JogoDaVelhaRegras', () {
    test('detecta vitória em linha, coluna, diagonal e empate', () {
      expect(JogoDaVelhaRegras.verificarVencedor(<String>['X', 'X', 'X', '', '', '', '', '', '']), 'X');
      expect(JogoDaVelhaRegras.verificarVencedor(<String>['O', '', '', 'O', '', '', 'O', '', '']), 'O');
      expect(JogoDaVelhaRegras.verificarVencedor(<String>['X', '', '', '', 'X', '', '', '', 'X']), 'X');
      expect(JogoDaVelhaRegras.verificarVencedor(<String>['X', 'O', 'X', 'X', 'O', 'O', 'O', 'X', 'X']), JogoDaVelhaRegras.resultadoEmpate);
      expect(JogoDaVelhaRegras.verificarVencedor(List<String>.filled(9, '')), isNull);
    });

    test('CPU normal ganha quando possível e bloqueia o jogador', () {
      final int ganhar = JogoDaVelhaRegras.escolherJogadaNormal(<String>['O', 'O', '', 'X', 'X', '', '', '', '']);
      final int bloquear = JogoDaVelhaRegras.escolherJogadaNormal(<String>['X', 'X', '', '', 'O', '', '', '', '']);

      expect(ganhar, 2);
      expect(bloquear, 2);
    });

    test('minimax nunca perde contra nenhuma sequência possível de X', () {
      final bool xVenceu = _verificarJogadorXConsegueVencer(List<String>.filled(9, ''));

      expect(xVenceu, isFalse);
    });
  });
}
