import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/jogos/memoria/memoria_regras.dart';

void main() {
  group('MemoriaRegras', () {
    test('cria baralho com 16 cartas formando exatamente 8 pares', () {
      final List<CartaMemoria> listaCarta = MemoriaRegras.criarBaralho(aleatorio: Random(12));
      final Map<String, int> contagem = <String, int>{};

      for (final CartaMemoria carta in listaCarta) {
        contagem[carta.dsSimbolo] = (contagem[carta.dsSimbolo] ?? 0) + 1;
      }

      expect(listaCarta.length, 16);
      expect(contagem.length, 8);
      expect(contagem.values.every((int qt) => qt == 2), isTrue);
      expect(MemoriaRegras.verificarConcluido(listaCarta), isFalse);
    });

    test('bloqueia virada quando travado, aberta ou combinada', () {
      final List<CartaMemoria> listaCarta = MemoriaRegras.criarBaralho(aleatorio: Random(3));

      expect(MemoriaRegras.verificarPodeVirar(listaCarta, 0, true), isFalse);
      expect(MemoriaRegras.verificarPodeVirar(listaCarta, 0, false), isTrue);

      final List<CartaMemoria> listaAberta = List<CartaMemoria>.from(listaCarta);
      listaAberta[0] = listaAberta[0].copyWith(aberta: true);
      expect(MemoriaRegras.verificarPodeVirar(listaAberta, 0, false), isFalse);

      final List<CartaMemoria> listaCombinada = List<CartaMemoria>.from(listaCarta);
      listaCombinada[1] = listaCombinada[1].copyWith(combinada: true);
      expect(MemoriaRegras.verificarPodeVirar(listaCombinada, 1, false), isFalse);
    });

    test('identifica conclusão somente quando todas estão combinadas', () {
      final List<CartaMemoria> listaCarta = MemoriaRegras.criarBaralho(aleatorio: Random(5));
      final List<CartaMemoria> listaCompleta = listaCarta.map((CartaMemoria carta) => carta.copyWith(combinada: true)).toList();

      expect(MemoriaRegras.verificarConcluido(listaCompleta), isTrue);
    });
  });
}
