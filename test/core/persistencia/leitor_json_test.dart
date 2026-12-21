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

    test('lerListaInt converte inteiros e retorna vazio para lista inválida', () {
      final Map<String, dynamic> mapaValido = <String, dynamic>{
        'lista': <Object?>[1, 2.0, 3],
        'invalida': <Object?>[1, 'dois'],
        'naoLista': 123,
      };

      expect(LeitorJson.lerListaInt(mapaValido, 'lista'), <int>[1, 2, 3]);
      expect(LeitorJson.lerListaInt(mapaValido, 'invalida'), isEmpty);
      expect(LeitorJson.lerListaInt(mapaValido, 'naoLista'), isEmpty);
      expect(LeitorJson.lerListaInt(mapaValido, 'ausente'), isEmpty);
    });

    test('lerListaMapaOuNulo preserva nulos e rejeita tipos inválidos', () {
      final Map<String, dynamic> mapa = <String, dynamic>{
        'lista': <Object?>[
          <String, dynamic>{'cd_cor': 1},
          null,
        ],
        'invalida': <Object?>['texto'],
      };

      final List<Map<String, dynamic>?> lida = LeitorJson.lerListaMapaOuNulo(mapa, 'lista');

      expect(lida.length, 2);
      expect(lida[0]?['cd_cor'], 1);
      expect(lida[1], isNull);
      expect(LeitorJson.lerListaMapaOuNulo(mapa, 'invalida'), isEmpty);
    });

    test('lerMapaListaInt converte chaves numéricas e rejeita mapa inválido', () {
      final Map<String, dynamic> mapa = <String, dynamic>{
        'caminhos': <String, dynamic>{
          '0': <int>[0, 1, 2],
          '2': <int>[5, 6],
        },
        'chaveInvalida': <String, dynamic>{
          'abc': <int>[0],
        },
        'valorInvalido': <String, dynamic>{
          '0': <Object?>[0, 'x'],
        },
      };

      final Map<int, List<int>> lido = LeitorJson.lerMapaListaInt(mapa, 'caminhos');

      expect(lido[0], <int>[0, 1, 2]);
      expect(lido[2], <int>[5, 6]);
      expect(LeitorJson.lerMapaListaInt(mapa, 'chaveInvalida'), isEmpty);
      expect(LeitorJson.lerMapaListaInt(mapa, 'valorInvalido'), isEmpty);
    });
  });
}
