import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/jogo_2048/jogo_2048_regras.dart';

void main() {
  group('Jogo2048Regras', () {
    test('cria tabuleiro inicial com exatamente 2 peças (2 ou 4)', () {
      final List<int> listaPeca = Jogo2048Regras.criarTabuleiroInicial(aleatorio: Random(7));
      final List<int> listaNaoZero = listaPeca.where((int vlPeca) => vlPeca != 0).toList();

      expect(listaPeca.length, 16);
      expect(listaNaoZero.length, 2);
      expect(listaNaoZero.every((int vlPeca) => vlPeca == 2 || vlPeca == 4), isTrue);
    });

    test('faz mescla única por movimento na linha', () {
      final List<int> listaInicial = <int>[2, 2, 2, 2, 4, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0];
      final ResultadoMovimento2048 resultado = Jogo2048Regras.deslizarTabuleiro(listaInicial, Direcao2048.esquerda);

      expect(resultado.alterou, isTrue);
      expect(resultado.listaPeca.sublist(0, 4), <int>[4, 4, 0, 0]);
      expect(resultado.listaPeca.sublist(4, 8), <int>[8, 0, 0, 0]);
      expect(resultado.vlPontosGanhos, 16);
    });

    test('detecta vitória ao atingir 2048 e fim de jogo sem movimentos', () {
      final List<int> listaVitoria = <int>[2048, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
      final List<int> listaTravada = <int>[2, 4, 2, 4, 4, 2, 4, 2, 2, 4, 2, 4, 4, 2, 4, 2];
      final List<int> listaComMescla = <int>[2, 4, 2, 4, 4, 2, 4, 2, 2, 4, 2, 4, 4, 2, 2, 2];

      expect(Jogo2048Regras.verificarVitoria(listaVitoria), isTrue);
      expect(Jogo2048Regras.verificarFimDeJogo(listaTravada), isTrue);
      expect(Jogo2048Regras.verificarFimDeJogo(listaComMescla), isFalse);
      expect(Jogo2048Regras.deslizarTabuleiro(listaTravada, Direcao2048.cima).alterou, isFalse);
    });
  });
}
