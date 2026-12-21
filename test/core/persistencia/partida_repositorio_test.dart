import 'package:flutter_test/flutter_test.dart';
import 'package:zona_off/core/persistencia/armazenamento_local.dart';
import 'package:zona_off/core/persistencia/chaves.dart';
import 'package:zona_off/core/persistencia/partida_repositorio.dart';
import 'package:zona_off/jogos/blocos/blocos_regras.dart';
import 'package:zona_off/jogos/estacionamento/estacionamento_regras.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_regras.dart';
import 'package:zona_off/jogos/sudoku/sudoku_regras.dart';

void main() {
  group('PartidaRepositorio', () {
    test('salva, recupera e remove partida do Desliza Números', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);
      final List<int> listaPeca = <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 0, 15];

      expect(repositorio.lerPartidaDesliza(), isNull);
      expect(repositorio.verificarPartidaSalva(Chaves.partidaDesliza), isFalse);

      await repositorio.salvarPartidaDesliza(
        PartidaDesliza(
          qtLado: 4,
          listaPeca: listaPeca,
          qtMovimento: 12,
          qtSegundo: 34,
        ),
      );

      final PartidaDesliza? lida = repositorio.lerPartidaDesliza();

      expect(repositorio.verificarPartidaSalva(Chaves.partidaDesliza), isTrue);
      expect(lida, isNotNull);
      expect(lida?.qtLado, 4);
      expect(lida?.listaPeca, listaPeca);
      expect(lida?.qtMovimento, 12);
      expect(lida?.qtSegundo, 34);

      await repositorio.apagarPartidaDesliza();

      expect(repositorio.lerPartidaDesliza(), isNull);
      expect(repositorio.verificarPartidaSalva(Chaves.partidaDesliza), isFalse);
    });

    test('salva, recupera e remove partida do 2048', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);
      final List<int> listaPeca = List<int>.filled(16, 0);
      listaPeca[0] = 2048;
      listaPeca[5] = 4;

      await repositorio.salvarPartida2048(
        Partida2048(
          listaPeca: listaPeca,
          vlPontuacao: 4520,
          vlMaiorPeca: 2048,
          venceu: true,
        ),
      );

      final Partida2048? lida = repositorio.lerPartida2048();

      expect(lida, isNotNull);
      expect(lida?.listaPeca, listaPeca);
      expect(lida?.vlPontuacao, 4520);
      expect(lida?.vlMaiorPeca, 2048);
      expect(lida?.venceu, isTrue);

      await repositorio.apagarPartida2048();

      expect(repositorio.lerPartida2048(), isNull);
    });

    test('salva, recupera e remove partida do Sudoku', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);
      final List<int> listaDada = List<int>.filled(SudokuRegras.qtTotalCasa, 0);
      final List<int> listaAtual = List<int>.filled(SudokuRegras.qtTotalCasa, 0);
      listaDada[0] = 5;
      listaAtual[0] = 5;
      listaAtual[1] = 3;

      await repositorio.salvarPartidaSudoku(
        PartidaSudoku(
          dificuldade: DificuldadeSudoku.medio,
          listaDada: listaDada,
          listaAtual: listaAtual,
        ),
      );

      final PartidaSudoku? lida = repositorio.lerPartidaSudoku();

      expect(lida, isNotNull);
      expect(lida?.dificuldade, DificuldadeSudoku.medio);
      expect(lida?.listaDada[0], 5);
      expect(lida?.listaAtual[1], 3);

      await repositorio.apagarPartidaSudoku();

      expect(repositorio.lerPartidaSudoku(), isNull);
    });

    test('salva, recupera e remove partida do Blocos com peças e nulos', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);
      final List<int> listaCelula = List<int>.filled(BlocosRegras.qtTotalCelula, 0);
      listaCelula[3] = 2;
      const PecaBloco peca = PecaBloco(
        listaPosicao: <PosicaoBloco>[
          PosicaoBloco(
            nrLinha: 0,
            nrColuna: 0,
          ),
          PosicaoBloco(
            nrLinha: 0,
            nrColuna: 1,
          ),
        ],
        cdCor: 3,
        qtAltura: 1,
        qtLargura: 2,
      );

      await repositorio.salvarPartidaBlocos(
        PartidaBlocos(
          listaCelula: listaCelula,
          listaPeca: const <PecaBloco?>[peca, null, null],
          vlPontuacao: 95,
          novoRecorde: true,
        ),
      );

      final PartidaBlocos? lida = repositorio.lerPartidaBlocos();

      expect(lida, isNotNull);
      expect(lida?.listaCelula[3], 2);
      expect(lida?.listaPeca.length, 3);
      expect(lida?.listaPeca[0]?.cdCor, 3);
      expect(lida?.listaPeca[0]?.listaPosicao.length, 2);
      expect(lida?.listaPeca[1], isNull);
      expect(lida?.listaPeca[2], isNull);
      expect(lida?.vlPontuacao, 95);
      expect(lida?.novoRecorde, isTrue);

      await repositorio.apagarPartidaBlocos();

      expect(repositorio.lerPartidaBlocos(), isNull);
    });

    test('salva, recupera e remove partida do Liga Cores', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);

      await repositorio.salvarPartidaLigaCores(
        const PartidaLigaCores(
          nrNivel: 4,
          qtLado: 5,
          mapaCaminho: <int, List<int>>{
            0: <int>[0, 1, 6],
            1: <int>[4, 9],
          },
        ),
      );

      final PartidaLigaCores? lida = repositorio.lerPartidaLigaCores();

      expect(lida, isNotNull);
      expect(lida?.nrNivel, 4);
      expect(lida?.qtLado, 5);
      expect(lida?.mapaCaminho[0], <int>[0, 1, 6]);
      expect(lida?.mapaCaminho[1], <int>[4, 9]);

      await repositorio.apagarPartidaLigaCores();

      expect(repositorio.lerPartidaLigaCores(), isNull);
    });

    test('salva, recupera e remove partida do Estacionamento', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);
      const List<VeiculoEstacionamento> listaVeiculo = <VeiculoEstacionamento>[
        VeiculoEstacionamento(
          idVeiculo: 0,
          nrLinha: 2,
          nrColuna: 1,
          qtTamanho: 2,
          horizontal: true,
          cdCor: 0,
        ),
        VeiculoEstacionamento(
          idVeiculo: 1,
          nrLinha: 0,
          nrColuna: 3,
          qtTamanho: 3,
          horizontal: false,
          cdCor: 1,
        ),
      ];

      await repositorio.salvarPartidaEstacionamento(
        const PartidaEstacionamento(
          nrNivel: 3,
          qtMovimento: 5,
          qtMeta: 8,
          listaVeiculo: listaVeiculo,
        ),
      );

      final PartidaEstacionamento? lida = repositorio.lerPartidaEstacionamento();

      expect(repositorio.verificarPartidaSalva(Chaves.partidaEstacionamento), isTrue);
      expect(lida, isNotNull);
      expect(lida?.nrNivel, 3);
      expect(lida?.qtMovimento, 5);
      expect(lida?.qtMeta, 8);
      expect(lida?.listaVeiculo.length, 2);
      expect(lida?.listaVeiculo[0].nrColuna, 1);
      expect(lida?.listaVeiculo[1].horizontal, isFalse);

      await repositorio.apagarPartidaEstacionamento();

      expect(repositorio.lerPartidaEstacionamento(), isNull);
      expect(repositorio.verificarPartidaSalva(Chaves.partidaEstacionamento), isFalse);
    });

    test('salva, recupera e remove partida do Parafusos', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);

      await repositorio.salvarPartidaParafusos(
        const PartidaParafusos(
          nrNivel: 2,
          qtMovimento: 4,
          listaParafuso: <int>[0, 2, 5, 7],
          listaIdPlacaAtiva: <int>[0, 1, 2],
        ),
      );

      final PartidaParafusos? lida = repositorio.lerPartidaParafusos();

      expect(repositorio.verificarPartidaSalva(Chaves.partidaParafusos), isTrue);
      expect(lida, isNotNull);
      expect(lida?.nrNivel, 2);
      expect(lida?.qtMovimento, 4);
      expect(lida?.listaParafuso, <int>[0, 2, 5, 7]);
      expect(lida?.listaIdPlacaAtiva, <int>[0, 1, 2]);

      await repositorio.apagarPartidaParafusos();

      expect(repositorio.lerPartidaParafusos(), isNull);
      expect(repositorio.verificarPartidaSalva(Chaves.partidaParafusos), isFalse);
    });

    test('salva, recupera e remove partida do Hexágonos com coordenadas negativas', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);
      final List<int> listaCelula = List<int>.filled(HexagonosRegras.qtTotalCelula, -1);
      listaCelula[10] = 4;
      const PecaHexagono peca = PecaHexagono(
        listaCoordenada: <CoordenadaHexagono>[
          CoordenadaHexagono(
            nrQ: -1,
            nrR: 0,
          ),
          CoordenadaHexagono(
            nrQ: 0,
            nrR: 0,
          ),
        ],
        cdCor: 2,
      );

      await repositorio.salvarPartidaHexagonos(
        PartidaHexagonos(
          listaCelula: listaCelula,
          listaPeca: const <PecaHexagono?>[peca, null, null],
          vlPontuacao: 75,
          novoRecorde: true,
        ),
      );

      final PartidaHexagonos? lida = repositorio.lerPartidaHexagonos();

      expect(repositorio.verificarPartidaSalva(Chaves.partidaHexagonos), isTrue);
      expect(lida, isNotNull);
      expect(lida?.listaCelula[10], 4);
      expect(lida?.listaPeca.length, 3);
      expect(lida?.listaPeca[0]?.cdCor, 2);
      expect(
        lida?.listaPeca[0]?.listaCoordenada.first,
        const CoordenadaHexagono(
          nrQ: -1,
          nrR: 0,
        ),
      );
      expect(lida?.listaPeca[1], isNull);
      expect(lida?.vlPontuacao, 75);
      expect(lida?.novoRecorde, isTrue);

      await repositorio.apagarPartidaHexagonos();

      expect(repositorio.lerPartidaHexagonos(), isNull);
      expect(repositorio.verificarPartidaSalva(Chaves.partidaHexagonos), isFalse);
    });

    test('salva, recupera e remove partida do Labirinto Veloz', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria();
      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);

      await repositorio.salvarPartidaLabirintoVeloz(
        const PartidaLabirintoVeloz(
          nrNivel: 2,
          nrLinha: 1,
          nrColuna: 2,
          qtPasso: 3,
          qtSegundoRestante: 19,
          listaIndiceVisitado: <int>[0, 1, 8, 9],
        ),
      );

      final PartidaLabirintoVeloz? lida = repositorio.lerPartidaLabirintoVeloz();

      expect(repositorio.verificarPartidaSalva(Chaves.partidaLabirintoVeloz), isTrue);
      expect(lida, isNotNull);
      expect(lida?.nrNivel, 2);
      expect(lida?.nrLinha, 1);
      expect(lida?.nrColuna, 2);
      expect(lida?.qtPasso, 3);
      expect(lida?.qtSegundoRestante, 19);
      expect(lida?.listaIndiceVisitado, <int>[0, 1, 8, 9]);

      await repositorio.apagarPartidaLabirintoVeloz();

      expect(repositorio.lerPartidaLabirintoVeloz(), isNull);
      expect(repositorio.verificarPartidaSalva(Chaves.partidaLabirintoVeloz), isFalse);
    });

    test('descarta JSON corrompido, versão antiga ou dimensões inválidas', () async {
      final ArmazenamentoLocal armazenamento = await ArmazenamentoLocal.criarEmMemoria(
        <String, String>{
          Chaves.partidaDesliza: '{"versao": 99, "qt_lado": 4, "lista_peca": []}',
          Chaves.partida2048: '{json_invalido',
          Chaves.partidaSudoku: '{"versao": 1, "ds_dificuldade": "impossivel", "lista_dada": [], "lista_atual": []}',
          Chaves.partidaBlocos: '{"versao": 1, "lista_celula": [0], "lista_peca": [], "vl_pontuacao": 10}',
          Chaves.partidaLigaCores: '{"versao": 1, "nr_nivel": 0, "qt_lado": 5, "mapa_caminho": {}}',
          Chaves.partidaEstacionamento: '{"versao": 1, "nr_nivel": 1, "qt_movimento": 0, "qt_meta": 4, "lista_veiculo": []}',
          Chaves.partidaParafusos: '{"versao": 1, "nr_nivel": 1, "qt_movimento": 0, "lista_parafuso": [], "lista_id_placa_ativa": []}',
          Chaves.partidaHexagonos: '{"versao": 1, "lista_celula": [-1], "lista_peca": [], "vl_pontuacao": 0}',
          Chaves.partidaLabirintoVeloz: '{"versao": 1, "nr_nivel": 1, "nr_linha": 0, "nr_coluna": 0, "qt_passo": 0, "qt_segundo_restante": 0}',
        },
      );

      final PartidaRepositorio repositorio = PartidaRepositorio(armazenamento);

      expect(repositorio.lerPartidaDesliza(), isNull);
      expect(repositorio.lerPartida2048(), isNull);
      expect(repositorio.lerPartidaSudoku(), isNull);
      expect(repositorio.lerPartidaBlocos(), isNull);
      expect(repositorio.lerPartidaLigaCores(), isNull);
      expect(repositorio.lerPartidaEstacionamento(), isNull);
      expect(repositorio.lerPartidaParafusos(), isNull);
      expect(repositorio.lerPartidaHexagonos(), isNull);
      expect(repositorio.lerPartidaLabirintoVeloz(), isNull);
    });
  });
}
