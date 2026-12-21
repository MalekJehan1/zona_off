import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/core/persistencia/ajustes_repositorio.dart';
import 'package:zona_off/core/persistencia/armazenamento_local.dart';
import 'package:zona_off/core/persistencia/chaves.dart';

void main() {
  group('AjustesRepositorio', () {
    test('retorna valores padrão quando nada foi salvo', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final AjustesRepositorio repositorio = AjustesRepositorio(armazenamento);

      final AjustesDados ajustes = repositorio.lerAjustes();

      expect(ajustes.dsModoTema, 'sistema');
      expect(ajustes.vibrar, isTrue);
      expect(ajustes.som, isTrue);
      expect(ajustes.buscarModoTema(), ThemeMode.system);
      expect(armazenamento.lerTexto(Chaves.versaoDados), '1');
    });

    test('salva e recupera modo de tema, vibração e som', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final AjustesRepositorio repositorio = AjustesRepositorio(armazenamento);

      await repositorio.salvarAjustes(
        const AjustesDados(
          dsModoTema: 'escuro',
          vibrar: false,
          som: false,
        ),
      );

      final AjustesDados lido = repositorio.lerAjustes();

      expect(lido.dsModoTema, 'escuro');
      expect(lido.vibrar, isFalse);
      expect(lido.som, isFalse);
      expect(lido.buscarModoTema(), ThemeMode.dark);
    });

    test('mantém som ligado quando json antigo não tem o campo som', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria(<String, String>{
        Chaves.ajustes: '{"ds_modo_tema":"claro","vibrar":false}',
      });

      final AjustesRepositorio repositorio = AjustesRepositorio(armazenamento);
      final AjustesDados lido = repositorio.lerAjustes();

      expect(lido.dsModoTema, 'claro');
      expect(lido.vibrar, isFalse);
      expect(lido.som, isTrue);
    });

    test('volta para sistema quando modo salvo é inválido', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria(<String, String>{
        Chaves.ajustes: '{"ds_modo_tema":"invalido","vibrar":false,"som":false}',
      });

      final AjustesRepositorio repositorio = AjustesRepositorio(armazenamento);
      final AjustesDados lido = repositorio.lerAjustes();

      expect(lido.dsModoTema, 'sistema');
      expect(lido.vibrar, isFalse);
      expect(lido.som, isFalse);
    });
  });
}
