import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';
import 'package:zona_off/jogos/quebra_tijolos/quebra_tijolos_regras.dart';

class QuebraTijolosJogo extends FlameGame with DragCallbacks, TapCallbacks {
  final VoidCallback onLancarBola;
  final void Function(int vlPontuacaoGanha, int qtTijoloRestante) onPontuar;
  final ValueChanged<int> onPerderVida;
  final void Function(int nrNovaFase, int qtTijoloNovaFase) onConcluirFase;

  CoresJogo _cores;
  int _nrFase = 1;
  int _qtVida = QuebraTijolosRegras.qtVidaInicial;
  List<TijoloQuebra> _listaTijolo = <TijoloQuebra>[];
  double _vlRaqueteX = QuebraTijolosRegras.vlLarguraArea * 0.5;
  double _vlBolaX = QuebraTijolosRegras.vlLarguraArea * 0.5;
  double _vlBolaY = QuebraTijolosRegras.calcularBolaPresaY();
  double _vlVelocidadeX = 0.0;
  double _vlVelocidadeY = 0.0;
  bool _bolaPresa = true;
  bool _pausado = false;
  bool _fimDeJogo = false;

  QuebraTijolosJogo({required this.onLancarBola, required this.onPontuar, required this.onPerderVida, required this.onConcluirFase, required CoresJogo cores})
    : _cores = cores {
    _carregarFase(1);
  }

  void _carregarFase(int nrFase) {
    final VelocidadeBolaQuebra lancamento = QuebraTijolosRegras.calcularVelocidadeLancamento(nrFase, paraDireita: nrFase.isOdd);

    _nrFase = nrFase;
    _listaTijolo = QuebraTijolosRegras.gerarFase(nrFase);
    _vlRaqueteX = QuebraTijolosRegras.vlLarguraArea * 0.5;
    _vlBolaX = _vlRaqueteX;
    _vlBolaY = QuebraTijolosRegras.calcularBolaPresaY();
    _vlVelocidadeX = lancamento.vlVelocidadeX;
    _vlVelocidadeY = lancamento.vlVelocidadeY;
    _bolaPresa = true;
  }

  void atualizarCores(CoresJogo novasCores) {
    _cores = novasCores;
  }

  void atualizarPausa(bool pausado) {
    _pausado = pausado;
  }

  void lancarBola() {
    if (_fimDeJogo || _pausado || !_bolaPresa) {
      return;
    }

    final VelocidadeBolaQuebra lancamento = QuebraTijolosRegras.calcularLancamentoPorRaquete(_nrFase, _vlRaqueteX);

    _vlVelocidadeX = lancamento.vlVelocidadeX;
    _vlVelocidadeY = lancamento.vlVelocidadeY;
    _bolaPresa = false;
    onLancarBola();
  }

  void moverRaquetePorDelta(double vlDeltaX) {
    if (_fimDeJogo || _pausado) {
      return;
    }

    _vlRaqueteX = QuebraTijolosRegras.limitarRaqueteX(_vlRaqueteX + vlDeltaX);

    if (_bolaPresa) {
      _vlBolaX = _vlRaqueteX;
    }
  }

  void reiniciarPartida() {
    _qtVida = QuebraTijolosRegras.qtVidaInicial;
    _pausado = false;
    _fimDeJogo = false;
    _carregarFase(1);
  }

  void _desenharFundo(Canvas canvas, Size tamanho) {
    final Paint tintaFundo = Paint()..color = _cores.usaNeon ? _cores.corFundo : _cores.corSuperficie;

    canvas.drawRect(Offset.zero & tamanho, tintaFundo);
  }

  void _desenharTijolos(Canvas canvas, double vlEscalaX, double vlEscalaY) {
    final Paint tintaTijolo = Paint();
    final Paint tintaSombra = Paint();
    final Paint tintaBorda = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (final TijoloQuebra tijolo in _listaTijolo) {
      final Color corBase = _cores.buscarCorTijolo(tijolo.cdCor);
      final Rect retangulo = Rect.fromLTWH(tijolo.vlX * vlEscalaX, tijolo.vlY * vlEscalaY, tijolo.vlLargura * vlEscalaX, tijolo.vlAltura * vlEscalaY);

      final RRect retanguloArredondado = RRect.fromRectAndRadius(retangulo, const Radius.circular(6.0));

      if (_cores.usaNeon) {
        tintaSombra.color = corBase.withValues(alpha: 0.25);
        canvas.drawRRect(RRect.fromRectAndRadius(retangulo.inflate(2.0), const Radius.circular(7.0)), tintaSombra);
      } else {
        tintaSombra.color = _cores.corTinta.withValues(alpha: 0.14);
        canvas.drawRRect(RRect.fromRectAndRadius(retangulo.translate(0.0, 2.5), const Radius.circular(6.0)), tintaSombra);
      }

      tintaTijolo.color = tijolo.qtResistencia >= 2 ? corBase : corBase.withValues(alpha: 0.9);
      canvas.drawRRect(retanguloArredondado, tintaTijolo);

      if (tijolo.qtResistencia >= 2) {
        tintaBorda.color = _cores.corTextoSobreDestaque.withValues(alpha: 0.72);
        canvas.drawRRect(retanguloArredondado.deflate(1.5), tintaBorda);
      }
    }
  }

  void _desenharRaquete(Canvas canvas, double vlEscalaX, double vlEscalaY) {
    final double vlLargura = QuebraTijolosRegras.vlLarguraRaquete * vlEscalaX;
    final double vlAltura = QuebraTijolosRegras.vlAlturaRaquete * vlEscalaY;
    final Rect retangulo = Rect.fromLTWH(_vlRaqueteX * vlEscalaX - vlLargura * 0.5, QuebraTijolosRegras.vlRaqueteY * vlEscalaY, vlLargura, vlAltura);
    final Color corRaquete = _cores.usaNeon ? _cores.corCiano : _cores.corVioleta;
    final Paint tintaRaquete = Paint()..color = corRaquete;
    final RRect retanguloArredondado = RRect.fromRectAndRadius(retangulo, Radius.circular(vlAltura * 0.5));

    if (_cores.usaNeon) {
      final Paint tintaBrilho = Paint()..color = corRaquete.withValues(alpha: 0.34);

      canvas.drawRRect(RRect.fromRectAndRadius(retangulo.inflate(3.5), Radius.circular(vlAltura * 0.7)), tintaBrilho);
    } else {
      final Paint tintaSombra = Paint()..color = _cores.corVioletaEscuro;

      canvas.drawRRect(RRect.fromRectAndRadius(retangulo.translate(0.0, 3.0), Radius.circular(vlAltura * 0.5)), tintaSombra);
    }

    canvas.drawRRect(retanguloArredondado, tintaRaquete);
  }

  void _desenharBola(Canvas canvas, double vlEscalaX, double vlEscalaY) {
    final Offset centro = Offset(_vlBolaX * vlEscalaX, _vlBolaY * vlEscalaY);
    final double vlRaio = QuebraTijolosRegras.vlRaioBola * vlEscalaX;
    final Color corBola = _cores.usaNeon ? _cores.corLima : _cores.corCoral;
    final Paint tintaBola = Paint()..color = corBola;
    final Paint tintaBrilhoInterno = Paint()..color = _cores.corTextoSobreDestaque.withValues(alpha: 0.45);

    if (_cores.usaNeon) {
      final Paint tintaHalo = Paint()..color = corBola.withValues(alpha: 0.34);

      canvas.drawCircle(centro, vlRaio * 1.5, tintaHalo);
    }

    canvas.drawCircle(centro, vlRaio, tintaBola);
    canvas.drawCircle(centro.translate(-vlRaio * 0.28, -vlRaio * 0.28), vlRaio * 0.26, tintaBrilhoInterno);
  }

  @override
  Color backgroundColor() {
    return Colors.transparent;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_fimDeJogo || _pausado || size.x <= 0.0) {
      return;
    }

    final double vlNovoX = event.canvasEndPosition.x / size.x;

    _vlRaqueteX = QuebraTijolosRegras.limitarRaqueteX(vlNovoX);

    if (_bolaPresa) {
      _vlBolaX = _vlRaqueteX;
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    lancarBola();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_pausado || _fimDeJogo || _bolaPresa) {
      return;
    }

    final ResultadoQuadroQuebra resultado = QuebraTijolosRegras.avancarQuadro(
      nrFase: _nrFase,
      listaTijolo: _listaTijolo,
      vlRaqueteX: _vlRaqueteX,
      vlBolaX: _vlBolaX,
      vlBolaY: _vlBolaY,
      vlVelocidadeX: _vlVelocidadeX,
      vlVelocidadeY: _vlVelocidadeY,
      qtVida: _qtVida,
      bolaPresa: _bolaPresa,
      vlDeltaTempo: dt,
    );

    _listaTijolo = resultado.listaTijolo;
    _vlBolaX = resultado.vlBolaX;
    _vlBolaY = resultado.vlBolaY;
    _vlVelocidadeX = resultado.vlVelocidadeX;
    _vlVelocidadeY = resultado.vlVelocidadeY;
    _qtVida = resultado.qtVida;
    _bolaPresa = resultado.bolaPresa;
    _fimDeJogo = resultado.fimDeJogo;

    if (resultado.vlPontuacaoGanha > 0) {
      onPontuar(resultado.vlPontuacaoGanha, _listaTijolo.length);
    }

    if (resultado.perdeuVida) {
      onPerderVida(_qtVida);
      return;
    }

    if (resultado.faseConcluida) {
      _carregarFase(_nrFase + 1);
      onConcluirFase(_nrFase, _listaTijolo.length);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (size.x <= 0.0 || size.y <= 0.0) {
      return;
    }

    final double vlEscalaX = size.x / QuebraTijolosRegras.vlLarguraArea;
    final double vlEscalaY = size.y / QuebraTijolosRegras.vlAlturaArea;

    _desenharFundo(canvas, Size(size.x, size.y));
    _desenharTijolos(canvas, vlEscalaX, vlEscalaY);
    _desenharRaquete(canvas, vlEscalaX, vlEscalaY);
    _desenharBola(canvas, vlEscalaX, vlEscalaY);
  }
}
