import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/core/persistencia/leitor_json.dart';

void main() {
  group('LeitorJson', () {
    test('lerMapa retorna vazio para nulo, vazio ou JSON inválido', () {
      expect(LeitorJson.lerMapa(null), isEmpty);
      expect(LeitorJson.lerMapa(''), isEmpty);
      expect(LeitorJson.lerMapa('{invalido'), isEmpty);
      expect(LeitorJson.lerMapa('[1, 2, 3]'), isEmpty);
    });

    test('lerMapa converte JSON válido em mapa', () {
      final Map<String, dynamic> mapa = LeitorJson.lerMapa('{"qt_dia": 3, "vibrar": true}');

      expect(mapa['qt_dia'], 3);
      expect(mapa['vibrar'], isTrue);
    });

    test('lerInt trata int, double, string e valor ausente', () {
      final Map<String, dynamic> mapa = <String, dynamic>{'inteiro': 42, 'decimal': 7.9, 'texto': '15', 'invalido': 'abc'};

      expect(LeitorJson.lerInt(mapa, 'inteiro'), 42);
      expect(LeitorJson.lerInt(mapa, 'decimal'), 7);
      expect(LeitorJson.lerInt(mapa, 'texto'), 15);
      expect(
        LeitorJson.lerInt(
          mapa,
          'invalido',
          vlPadrao: 9,
        ),
        9,
      );
      expect(
        LeitorJson.lerInt(
          mapa,
          'ausente',
          vlPadrao: 5,
        ),
        5,
      );
    });

    test('lerBool trata bool, string e valor ausente', () {
      final Map<String, dynamic> mapa = <String, dynamic>{'ativo': true, 'inativo': false, 'textoSim': 'true', 'textoNao': 'false', 'invalido': 123};

      expect(LeitorJson.lerBool(mapa, 'ativo'), isTrue);
      expect(
        LeitorJson.lerBool(
          mapa,
          'inativo',
          padrao: true,
        ),
        isFalse,
      );
      expect(LeitorJson.lerBool(mapa, 'textoSim'), isTrue);
      expect(
        LeitorJson.lerBool(
          mapa,
          'textoNao',
          padrao: true,
        ),
        isFalse,
      );
      expect(
        LeitorJson.lerBool(
          mapa,
          'invalido',
          padrao: true,
        ),
        isTrue,
      );
      expect(
        LeitorJson.lerBool(
          mapa,
          'ausente',
          padrao: true,
        ),
        isTrue,
      );
    });

    test('lerString retorna string ou padrão quando tipo diverge', () {
      final Map<String, dynamic> mapa = <String, dynamic>{'nome': 'claro', 'numero': 10};

      expect(
        LeitorJson.lerString(
          mapa,
          'nome',
          dsPadrao: 'sistema',
        ),
        'claro',
      );
      expect(
        LeitorJson.lerString(
          mapa,
          'numero',
          dsPadrao: 'sistema',
        ),
        'sistema',
      );
      expect(
        LeitorJson.lerString(
          mapa,
          'ausente',
          dsPadrao: 'sistema',
        ),
        'sistema',
      );
    });
  });
}
