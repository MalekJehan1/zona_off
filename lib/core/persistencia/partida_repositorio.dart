import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/core/persistencia/armazenamento_local.dart';
import 'package:zona_off/core/persistencia/chaves.dart';
import 'package:zona_off/core/persistencia/leitor_json.dart';
import 'package:zona_off/jogos/blocos/blocos_regras.dart';
import 'package:zona_off/jogos/estacionamento/estacionamento_regras.dart';
import 'package:zona_off/jogos/hexagonos/hexagonos_regras.dart';
import 'package:zona_off/jogos/labirinto_veloz/labirinto_veloz_regras.dart';
import 'package:zona_off/jogos/sudoku/sudoku_regras.dart';

class PartidaDesliza {
  final int qtLado;
  final List<int> listaPeca;
  final int qtMovimento;
  final int qtSegundo;

  const PartidaDesliza({
    required this.qtLado,
    required this.listaPeca,
    required this.qtMovimento,
    required this.qtSegundo,
  });
}

class Partida2048 {
  final List<int> listaPeca;
  final int vlPontuacao;
  final int vlMaiorPeca;
  final bool venceu;

  const Partida2048({
    required this.listaPeca,
    required this.vlPontuacao,
    required this.vlMaiorPeca,
    required this.venceu,
  });
}

class PartidaSudoku {
  final DificuldadeSudoku dificuldade;
  final List<int> listaDada;
  final List<int> listaAtual;

  const PartidaSudoku({
    required this.dificuldade,
    required this.listaDada,
    required this.listaAtual,
  });
}

class PartidaBlocos {
  final List<int> listaCelula;
  final List<PecaBloco?> listaPeca;
  final int vlPontuacao;
  final bool novoRecorde;

  const PartidaBlocos({
    required this.listaCelula,
    required this.listaPeca,
    required this.vlPontuacao,
    required this.novoRecorde,
  });
}

class PartidaLigaCores {
  final int nrNivel;
  final int qtLado;
  final Map<int, List<int>> mapaCaminho;

  const PartidaLigaCores({
    required this.nrNivel,
    required this.qtLado,
    required this.mapaCaminho,
  });
}

class PartidaEstacionamento {
  final int nrNivel;
  final int qtMovimento;
  final int qtMeta;
  final List<VeiculoEstacionamento> listaVeiculo;

  const PartidaEstacionamento({
    required this.nrNivel,
    required this.qtMovimento,
    required this.qtMeta,
    required this.listaVeiculo,
  });
}

class PartidaParafusos {
  final int nrNivel;
  final int qtMovimento;
  final List<int> listaParafuso;
  final List<int> listaIdPlacaAtiva;

  const PartidaParafusos({
    required this.nrNivel,
    required this.qtMovimento,
    required this.listaParafuso,
    required this.listaIdPlacaAtiva,
  });
}

class PartidaHexagonos {
  final List<int> listaCelula;
  final List<PecaHexagono?> listaPeca;
  final int vlPontuacao;
  final bool novoRecorde;

  const PartidaHexagonos({
    required this.listaCelula,
    required this.listaPeca,
    required this.vlPontuacao,
    required this.novoRecorde,
  });
}

class PartidaLabirintoVeloz {
  final int nrNivel;
  final int nrLinha;
  final int nrColuna;
  final int qtPasso;
  final int qtSegundoRestante;
  final List<int> listaIndiceVisitado;

  const PartidaLabirintoVeloz({
    required this.nrNivel,
    required this.nrLinha,
    required this.nrColuna,
    required this.qtPasso,
    required this.qtSegundoRestante,
    required this.listaIndiceVisitado,
  });
}

class PartidaRepositorio {
  static const int _nrVersaoEsquema = 1;
  static const int _qtCelula2048 = 16;
  static const int _qtLadoDeslizaMinimo = 3;
  static const int _qtLadoDeslizaMaximo = 8;

  final ArmazenamentoLocal _armazenamento;

  const PartidaRepositorio(this._armazenamento);

  bool _validarVersao(Map<String, dynamic> mapa) {
    return LeitorJson.lerInt(mapa, 'versao') == _nrVersaoEsquema;
  }

  String _formatarDificuldade(DificuldadeSudoku dificuldade) {
    switch (dificuldade) {
      case DificuldadeSudoku.facil:
        return 'facil';
      case DificuldadeSudoku.medio:
        return 'medio';
      case DificuldadeSudoku.dificil:
        return 'dificil';
    }
  }

  DificuldadeSudoku? _identificarDificuldade(String dsDificuldade) {
    switch (dsDificuldade) {
      case 'facil':
        return DificuldadeSudoku.facil;
      case 'medio':
        return DificuldadeSudoku.medio;
      case 'dificil':
        return DificuldadeSudoku.dificil;
      default:
        return null;
    }
  }

  Map<String, dynamic> _montarMapaPecaBloco(PecaBloco peca) {
    final List<Map<String, dynamic>> listaPosicaoMapa = <Map<String, dynamic>>[];

    for (final PosicaoBloco posicao in peca.listaPosicao) {
      listaPosicaoMapa.add(<String, dynamic>{
        'nr_linha': posicao.nrLinha,
        'nr_coluna': posicao.nrColuna,
      });
    }

    return <String, dynamic>{
      'cd_cor': peca.cdCor,
      'qt_altura': peca.qtAltura,
      'qt_largura': peca.qtLargura,
      'lista_posicao': listaPosicaoMapa,
    };
  }

  PecaBloco? _montarPecaBloco(Map<String, dynamic> mapa) {
    final int cdCor = LeitorJson.lerInt(
      mapa,
      'cd_cor',
      vlPadrao: -1,
    );

    final int qtAltura = LeitorJson.lerInt(mapa, 'qt_altura');
    final int qtLargura = LeitorJson.lerInt(mapa, 'qt_largura');
    final List<Map<String, dynamic>?> listaPosicaoMapa = LeitorJson.lerListaMapaOuNulo(mapa, 'lista_posicao');

    if (cdCor < 0 || cdCor >= BlocosRegras.qtCor || qtAltura <= 0 || qtLargura <= 0 || listaPosicaoMapa.isEmpty) {
      return null;
    }

    final List<PosicaoBloco> listaPosicao = <PosicaoBloco>[];

    for (final Map<String, dynamic>? mapaPosicao in listaPosicaoMapa) {
      if (mapaPosicao == null) {
        return null;
      }

      final int nrLinha = LeitorJson.lerInt(
        mapaPosicao,
        'nr_linha',
        vlPadrao: -1,
      );

      final int nrColuna = LeitorJson.lerInt(
        mapaPosicao,
        'nr_coluna',
        vlPadrao: -1,
      );

      if (nrLinha < 0 || nrColuna < 0) {
        return null;
      }

      listaPosicao.add(
        PosicaoBloco(
          nrLinha: nrLinha,
          nrColuna: nrColuna,
        ),
      );
    }

    return PecaBloco(
      listaPosicao: listaPosicao,
      cdCor: cdCor,
      qtAltura: qtAltura,
      qtLargura: qtLargura,
    );
  }

  Map<String, dynamic> _montarMapaVeiculoEstacionamento(VeiculoEstacionamento veiculo) {
    return <String, dynamic>{
      'id_veiculo': veiculo.idVeiculo,
      'nr_linha': veiculo.nrLinha,
      'nr_coluna': veiculo.nrColuna,
      'qt_tamanho': veiculo.qtTamanho,
      'horizontal': veiculo.horizontal,
      'cd_cor': veiculo.cdCor,
    };
  }

  VeiculoEstacionamento? _montarVeiculoEstacionamento(Map<String, dynamic> mapa) {
    final int idVeiculo = LeitorJson.lerInt(
      mapa,
      'id_veiculo',
      vlPadrao: -1,
    );

    final int nrLinha = LeitorJson.lerInt(
      mapa,
      'nr_linha',
      vlPadrao: -1,
    );

    final int nrColuna = LeitorJson.lerInt(
      mapa,
      'nr_coluna',
      vlPadrao: -1,
    );

    final int qtTamanho = LeitorJson.lerInt(mapa, 'qt_tamanho');
    final bool horizontal = LeitorJson.lerBool(mapa, 'horizontal');
    final int cdCor = LeitorJson.lerInt(
      mapa,
      'cd_cor',
      vlPadrao: -1,
    );

    if (idVeiculo < 0 || nrLinha < 0 || nrColuna < 0 || cdCor < 0) {
      return null;
    }

    return VeiculoEstacionamento(
      idVeiculo: idVeiculo,
      nrLinha: nrLinha,
      nrColuna: nrColuna,
      qtTamanho: qtTamanho,
      horizontal: horizontal,
      cdCor: cdCor,
    );
  }

  Map<String, dynamic> _montarMapaPecaHexagono(PecaHexagono peca) {
    final List<Map<String, dynamic>> listaCoordenadaMapa = <Map<String, dynamic>>[];

    for (final CoordenadaHexagono coordenada in peca.listaCoordenada) {
      listaCoordenadaMapa.add(
        <String, dynamic>{
          'nr_q': coordenada.nrQ,
          'nr_r': coordenada.nrR,
        },
      );
    }

    return <String, dynamic>{
      'cd_cor': peca.cdCor,
      'lista_coordenada': listaCoordenadaMapa,
    };
  }

  PecaHexagono? _montarPecaHexagono(Map<String, dynamic> mapa) {
    final int cdCor = LeitorJson.lerInt(
      mapa,
      'cd_cor',
      vlPadrao: -1,
    );

    final List<Map<String, dynamic>?> listaCoordenadaMapa = LeitorJson.lerListaMapaOuNulo(mapa, 'lista_coordenada');

    if (cdCor < 0 || cdCor >= HexagonosRegras.qtCor || listaCoordenadaMapa.isEmpty) {
      return null;
    }

    final List<CoordenadaHexagono> listaCoordenada = <CoordenadaHexagono>[];

    for (final Map<String, dynamic>? mapaCoordenada in listaCoordenadaMapa) {
      if (mapaCoordenada == null) {
        return null;
      }

      final int nrQ = LeitorJson.lerInt(
        mapaCoordenada,
        'nr_q',
        vlPadrao: 99,
      );

      final int nrR = LeitorJson.lerInt(
        mapaCoordenada,
        'nr_r',
        vlPadrao: 99,
      );

      if (nrQ.abs() > HexagonosRegras.nrRaioTabuleiro || nrR.abs() > HexagonosRegras.nrRaioTabuleiro) {
        return null;
      }

      listaCoordenada.add(
        CoordenadaHexagono(
          nrQ: nrQ,
          nrR: nrR,
        ),
      );
    }

    return PecaHexagono(
      listaCoordenada: listaCoordenada,
      cdCor: cdCor,
    );
  }

  bool verificarPartidaSalva(String dsChavePartida) {
    final String? dsBruto = _armazenamento.lerTexto(dsChavePartida);

    return dsBruto != null && dsBruto.isNotEmpty;
  }

  PartidaDesliza? lerPartidaDesliza() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.partidaDesliza);

    if (!_validarVersao(mapa)) {
      return null;
    }

    final int qtLado = LeitorJson.lerInt(mapa, 'qt_lado');
    final List<int> listaPeca = LeitorJson.lerListaInt(mapa, 'lista_peca');
    final int qtMovimento = LeitorJson.lerInt(mapa, 'qt_movimento');
    final int qtSegundo = LeitorJson.lerInt(mapa, 'qt_segundo');

    if (qtLado < _qtLadoDeslizaMinimo || qtLado > _qtLadoDeslizaMaximo) {
      return null;
    }

    if (listaPeca.length != qtLado * qtLado || qtMovimento <= 0 || qtSegundo < 0) {
      return null;
    }

    return PartidaDesliza(
      qtLado: qtLado,
      listaPeca: listaPeca,
      qtMovimento: qtMovimento,
      qtSegundo: qtSegundo,
    );
  }

  Future<void> salvarPartidaDesliza(PartidaDesliza partida) async {
    await _armazenamento.salvarJson(Chaves.partidaDesliza, <String, dynamic>{
      'versao': _nrVersaoEsquema,
      'qt_lado': partida.qtLado,
      'lista_peca': partida.listaPeca,
      'qt_movimento': partida.qtMovimento,
      'qt_segundo': partida.qtSegundo,
    });
  }

  Future<void> apagarPartidaDesliza() async {
    await _armazenamento.apagar(Chaves.partidaDesliza);
  }

  Partida2048? lerPartida2048() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.partida2048);

    if (!_validarVersao(mapa)) {
      return null;
    }

    final List<int> listaPeca = LeitorJson.lerListaInt(mapa, 'lista_peca');
    final int vlPontuacao = LeitorJson.lerInt(mapa, 'vl_pontuacao');
    final int vlMaiorPeca = LeitorJson.lerInt(mapa, 'vl_maior_peca');
    final bool venceu = LeitorJson.lerBool(mapa, 'venceu');

    if (listaPeca.length != _qtCelula2048 || vlPontuacao < 0 || vlMaiorPeca <= 0) {
      return null;
    }

    return Partida2048(
      listaPeca: listaPeca,
      vlPontuacao: vlPontuacao,
      vlMaiorPeca: vlMaiorPeca,
      venceu: venceu,
    );
  }

  Future<void> salvarPartida2048(Partida2048 partida) async {
    await _armazenamento.salvarJson(Chaves.partida2048, <String, dynamic>{
      'versao': _nrVersaoEsquema,
      'lista_peca': partida.listaPeca,
      'vl_pontuacao': partida.vlPontuacao,
      'vl_maior_peca': partida.vlMaiorPeca,
      'venceu': partida.venceu,
    });
  }

  Future<void> apagarPartida2048() async {
    await _armazenamento.apagar(Chaves.partida2048);
  }

  PartidaSudoku? lerPartidaSudoku() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.partidaSudoku);

    if (!_validarVersao(mapa)) {
      return null;
    }

    final DificuldadeSudoku? dificuldade = _identificarDificuldade(LeitorJson.lerString(mapa, 'ds_dificuldade'));
    final List<int> listaDada = LeitorJson.lerListaInt(mapa, 'lista_dada');
    final List<int> listaAtual = LeitorJson.lerListaInt(mapa, 'lista_atual');

    if (dificuldade == null || listaDada.length != SudokuRegras.qtTotalCasa || listaAtual.length != SudokuRegras.qtTotalCasa) {
      return null;
    }

    for (int indice = 0; indice < SudokuRegras.qtTotalCasa; indice++) {
      final int vlDada = listaDada[indice];
      final int vlAtual = listaAtual[indice];

      if (vlDada < 0 || vlDada > 9 || vlAtual < 0 || vlAtual > 9) {
        return null;
      }
    }

    return PartidaSudoku(
      dificuldade: dificuldade,
      listaDada: listaDada,
      listaAtual: listaAtual,
    );
  }

  Future<void> salvarPartidaSudoku(PartidaSudoku partida) async {
    await _armazenamento.salvarJson(Chaves.partidaSudoku, <String, dynamic>{
      'versao': _nrVersaoEsquema,
      'ds_dificuldade': _formatarDificuldade(partida.dificuldade),
      'lista_dada': partida.listaDada,
      'lista_atual': partida.listaAtual,
    });
  }

  Future<void> apagarPartidaSudoku() async {
    await _armazenamento.apagar(Chaves.partidaSudoku);
  }

  PartidaBlocos? lerPartidaBlocos() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.partidaBlocos);

    if (!_validarVersao(mapa)) {
      return null;
    }

    final List<int> listaCelula = LeitorJson.lerListaInt(mapa, 'lista_celula');
    final List<Map<String, dynamic>?> listaPecaMapa = LeitorJson.lerListaMapaOuNulo(mapa, 'lista_peca');
    final int vlPontuacao = LeitorJson.lerInt(mapa, 'vl_pontuacao');
    final bool novoRecorde = LeitorJson.lerBool(mapa, 'novo_recorde');

    if (listaCelula.length != BlocosRegras.qtTotalCelula || listaPecaMapa.length != BlocosRegras.qtPecaBandeja || vlPontuacao < 0) {
      return null;
    }

    final List<PecaBloco?> listaPeca = <PecaBloco?>[];

    for (final Map<String, dynamic>? mapaPeca in listaPecaMapa) {
      if (mapaPeca == null) {
        listaPeca.add(null);
        continue;
      }

      final PecaBloco? peca = _montarPecaBloco(mapaPeca);

      if (peca == null) {
        return null;
      }

      listaPeca.add(peca);
    }

    return PartidaBlocos(
      listaCelula: listaCelula,
      listaPeca: listaPeca,
      vlPontuacao: vlPontuacao,
      novoRecorde: novoRecorde,
    );
  }

  Future<void> salvarPartidaBlocos(PartidaBlocos partida) async {
    final List<Map<String, dynamic>?> listaPecaMapa = <Map<String, dynamic>?>[];

    for (final PecaBloco? peca in partida.listaPeca) {
      listaPecaMapa.add(peca == null ? null : _montarMapaPecaBloco(peca));
    }

    await _armazenamento.salvarJson(Chaves.partidaBlocos, <String, dynamic>{
      'versao': _nrVersaoEsquema,
      'lista_celula': partida.listaCelula,
      'lista_peca': listaPecaMapa,
      'vl_pontuacao': partida.vlPontuacao,
      'novo_recorde': partida.novoRecorde,
    });
  }

  Future<void> apagarPartidaBlocos() async {
    await _armazenamento.apagar(Chaves.partidaBlocos);
  }

  PartidaLigaCores? lerPartidaLigaCores() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.partidaLigaCores);

    if (!_validarVersao(mapa)) {
      return null;
    }

    final int nrNivel = LeitorJson.lerInt(mapa, 'nr_nivel');
    final int qtLado = LeitorJson.lerInt(mapa, 'qt_lado');
    final Map<int, List<int>> mapaCaminho = LeitorJson.lerMapaListaInt(mapa, 'mapa_caminho');

    if (nrNivel <= 0 || qtLado <= 0) {
      return null;
    }

    return PartidaLigaCores(
      nrNivel: nrNivel,
      qtLado: qtLado,
      mapaCaminho: mapaCaminho,
    );
  }

  Future<void> salvarPartidaLigaCores(PartidaLigaCores partida) async {
    final Map<String, dynamic> mapaCaminhoSerializado = <String, dynamic>{};

    for (final MapEntry<int, List<int>> entrada in partida.mapaCaminho.entries) {
      mapaCaminhoSerializado['${entrada.key}'] = entrada.value;
    }

    await _armazenamento.salvarJson(Chaves.partidaLigaCores, <String, dynamic>{
      'versao': _nrVersaoEsquema,
      'nr_nivel': partida.nrNivel,
      'qt_lado': partida.qtLado,
      'mapa_caminho': mapaCaminhoSerializado,
    });
  }

  Future<void> apagarPartidaLigaCores() async {
    await _armazenamento.apagar(Chaves.partidaLigaCores);
  }

  PartidaEstacionamento? lerPartidaEstacionamento() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.partidaEstacionamento);

    if (!_validarVersao(mapa)) {
      return null;
    }

    final int nrNivel = LeitorJson.lerInt(mapa, 'nr_nivel');
    final int qtMovimento = LeitorJson.lerInt(
      mapa,
      'qt_movimento',
      vlPadrao: -1,
    );

    final int qtMeta = LeitorJson.lerInt(
      mapa,
      'qt_meta',
      vlPadrao: -1,
    );

    final List<Map<String, dynamic>?> listaVeiculoMapa = LeitorJson.lerListaMapaOuNulo(mapa, 'lista_veiculo');

    if (nrNivel <= 0 || qtMovimento < 0 || qtMeta < 0 || listaVeiculoMapa.isEmpty) {
      return null;
    }

    final List<VeiculoEstacionamento> listaVeiculo = <VeiculoEstacionamento>[];

    for (final Map<String, dynamic>? mapaVeiculo in listaVeiculoMapa) {
      if (mapaVeiculo == null) {
        return null;
      }

      final VeiculoEstacionamento? veiculo = _montarVeiculoEstacionamento(mapaVeiculo);

      if (veiculo == null) {
        return null;
      }

      listaVeiculo.add(veiculo);
    }

    if (!EstacionamentoRegras.validarConfiguracao(listaVeiculo)) {
      return null;
    }

    return PartidaEstacionamento(
      nrNivel: nrNivel,
      qtMovimento: qtMovimento,
      qtMeta: qtMeta,
      listaVeiculo: listaVeiculo,
    );
  }

  Future<void> salvarPartidaEstacionamento(PartidaEstacionamento partida) async {
    final List<Map<String, dynamic>> listaVeiculoMapa = <Map<String, dynamic>>[];

    for (final VeiculoEstacionamento veiculo in partida.listaVeiculo) {
      listaVeiculoMapa.add(_montarMapaVeiculoEstacionamento(veiculo));
    }

    await _armazenamento.salvarJson(
      Chaves.partidaEstacionamento,
      <String, dynamic>{
        'versao': _nrVersaoEsquema,
        'nr_nivel': partida.nrNivel,
        'qt_movimento': partida.qtMovimento,
        'qt_meta': partida.qtMeta,
        'lista_veiculo': listaVeiculoMapa,
      },
    );
  }

  Future<void> apagarPartidaEstacionamento() async {
    await _armazenamento.apagar(Chaves.partidaEstacionamento);
  }

  PartidaParafusos? lerPartidaParafusos() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.partidaParafusos);

    if (!_validarVersao(mapa)) {
      return null;
    }

    final int nrNivel = LeitorJson.lerInt(mapa, 'nr_nivel');
    final int qtMovimento = LeitorJson.lerInt(
      mapa,
      'qt_movimento',
      vlPadrao: -1,
    );

    final List<int> listaParafuso = LeitorJson.lerListaInt(mapa, 'lista_parafuso');
    final List<int> listaIdPlacaAtiva = LeitorJson.lerListaInt(mapa, 'lista_id_placa_ativa');

    if (nrNivel <= 0 || qtMovimento < 0 || listaParafuso.isEmpty || listaIdPlacaAtiva.isEmpty) {
      return null;
    }

    return PartidaParafusos(
      nrNivel: nrNivel,
      qtMovimento: qtMovimento,
      listaParafuso: listaParafuso,
      listaIdPlacaAtiva: listaIdPlacaAtiva,
    );
  }

  Future<void> salvarPartidaParafusos(PartidaParafusos partida) async {
    await _armazenamento.salvarJson(
      Chaves.partidaParafusos,
      <String, dynamic>{
        'versao': _nrVersaoEsquema,
        'nr_nivel': partida.nrNivel,
        'qt_movimento': partida.qtMovimento,
        'lista_parafuso': partida.listaParafuso,
        'lista_id_placa_ativa': partida.listaIdPlacaAtiva,
      },
    );
  }

  Future<void> apagarPartidaParafusos() async {
    await _armazenamento.apagar(Chaves.partidaParafusos);
  }

  PartidaHexagonos? lerPartidaHexagonos() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.partidaHexagonos);

    if (!_validarVersao(mapa)) {
      return null;
    }

    final List<int> listaCelula = LeitorJson.lerListaInt(mapa, 'lista_celula');
    final List<Map<String, dynamic>?> listaPecaMapa = LeitorJson.lerListaMapaOuNulo(mapa, 'lista_peca');
    final int vlPontuacao = LeitorJson.lerInt(
      mapa,
      'vl_pontuacao',
      vlPadrao: -1,
    );

    final bool novoRecorde = LeitorJson.lerBool(mapa, 'novo_recorde');

    if (listaCelula.length != HexagonosRegras.qtTotalCelula || listaPecaMapa.length != HexagonosRegras.qtPecaBandeja || vlPontuacao < 0) {
      return null;
    }

    final List<PecaHexagono?> listaPeca = <PecaHexagono?>[];

    for (final Map<String, dynamic>? mapaPeca in listaPecaMapa) {
      if (mapaPeca == null) {
        listaPeca.add(null);
        continue;
      }

      final PecaHexagono? peca = _montarPecaHexagono(mapaPeca);

      if (peca == null) {
        return null;
      }

      listaPeca.add(peca);
    }

    return PartidaHexagonos(
      listaCelula: listaCelula,
      listaPeca: listaPeca,
      vlPontuacao: vlPontuacao,
      novoRecorde: novoRecorde,
    );
  }

  Future<void> salvarPartidaHexagonos(PartidaHexagonos partida) async {
    final List<Map<String, dynamic>?> listaPecaMapa = <Map<String, dynamic>?>[];

    for (final PecaHexagono? peca in partida.listaPeca) {
      listaPecaMapa.add(peca == null ? null : _montarMapaPecaHexagono(peca));
    }

    await _armazenamento.salvarJson(
      Chaves.partidaHexagonos,
      <String, dynamic>{
        'versao': _nrVersaoEsquema,
        'lista_celula': partida.listaCelula,
        'lista_peca': listaPecaMapa,
        'vl_pontuacao': partida.vlPontuacao,
        'novo_recorde': partida.novoRecorde,
      },
    );
  }

  Future<void> apagarPartidaHexagonos() async {
    await _armazenamento.apagar(Chaves.partidaHexagonos);
  }

  PartidaLabirintoVeloz? lerPartidaLabirintoVeloz() {
    final Map<String, dynamic> mapa = _armazenamento.lerJson(Chaves.partidaLabirintoVeloz);

    if (!_validarVersao(mapa)) {
      return null;
    }

    final int nrNivel = LeitorJson.lerInt(mapa, 'nr_nivel');
    final int nrLinha = LeitorJson.lerInt(
      mapa,
      'nr_linha',
      vlPadrao: -1,
    );

    final int nrColuna = LeitorJson.lerInt(
      mapa,
      'nr_coluna',
      vlPadrao: -1,
    );

    final int qtPasso = LeitorJson.lerInt(
      mapa,
      'qt_passo',
      vlPadrao: -1,
    );

    final int qtSegundoRestante = LeitorJson.lerInt(mapa, 'qt_segundo_restante');
    final List<int> listaIndiceVisitado = LeitorJson.lerListaInt(mapa, 'lista_indice_visitado');

    if (nrNivel <= 0 || nrLinha < 0 || nrColuna < 0 || qtPasso < 0 || qtSegundoRestante <= 0) {
      return null;
    }

    final NivelLabirinto nivel = LabirintoVelozRegras.gerarNivel(nrNivel);

    if (!LabirintoVelozRegras.verificarPartidaValida(
      nivel,
      PosicaoLabirinto(
        nrLinha: nrLinha,
        nrColuna: nrColuna,
      ),
      qtPasso,
      qtSegundoRestante,
      listaIndiceVisitado,
    )) {
      return null;
    }

    return PartidaLabirintoVeloz(
      nrNivel: nrNivel,
      nrLinha: nrLinha,
      nrColuna: nrColuna,
      qtPasso: qtPasso,
      qtSegundoRestante: qtSegundoRestante,
      listaIndiceVisitado: listaIndiceVisitado,
    );
  }

  Future<void> salvarPartidaLabirintoVeloz(PartidaLabirintoVeloz partida) async {
    await _armazenamento.salvarJson(
      Chaves.partidaLabirintoVeloz,
      <String, dynamic>{
        'versao': _nrVersaoEsquema,
        'nr_nivel': partida.nrNivel,
        'nr_linha': partida.nrLinha,
        'nr_coluna': partida.nrColuna,
        'qt_passo': partida.qtPasso,
        'qt_segundo_restante': partida.qtSegundoRestante,
        'lista_indice_visitado': partida.listaIndiceVisitado,
      },
    );
  }

  Future<void> apagarPartidaLabirintoVeloz() async {
    await _armazenamento.apagar(Chaves.partidaLabirintoVeloz);
  }
}

final Provider<PartidaRepositorio> partidaRepositorioProvider = Provider<PartidaRepositorio>((Ref ref) {
  return PartidaRepositorio(ref.watch(armazenamentoLocalProvider));
});
