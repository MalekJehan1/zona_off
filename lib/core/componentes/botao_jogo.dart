import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

enum EstiloBotaoJogo { primario, secundario, destaque, hero }

class BotaoJogo extends StatefulWidget {
  final VoidCallback? onTap;
  final String dsRotulo;
  final EstiloBotaoJogo estilo;
  final IconData? icone;
  final bool expandido;
  final EdgeInsetsGeometry? padding;

  const BotaoJogo({
    super.key,
    required this.onTap,
    required this.dsRotulo,
    this.estilo = EstiloBotaoJogo.primario,
    this.icone,
    this.expandido = false,
    this.padding,
  });

  @override
  State<BotaoJogo> createState() => _BotaoJogoState();
}

class _BotaoJogoState extends State<BotaoJogo> {
  bool _pressionado = false;

  void _alterarPressionado(bool pressionado) {
    if (widget.onTap == null) {
      return;
    }

    setState(() {
      _pressionado = pressionado;
    });
  }

  void _acionarToque() {
    if (widget.onTap == null) {
      return;
    }

    widget.onTap!();
  }

  Color _buscarCorFundo(CoresJogo cores) {
    switch (widget.estilo) {
      case EstiloBotaoJogo.primario:
        return cores.corCoral;
      case EstiloBotaoJogo.secundario:
        return cores.usaNeon ? Colors.transparent : cores.corSuperficie;
      case EstiloBotaoJogo.destaque:
        return cores.usaNeon ? cores.corLima : cores.corVioleta;
      case EstiloBotaoJogo.hero:
        return cores.usaNeon ? cores.corLima : cores.corTextoSobreDestaque;
    }
  }

  Color _buscarCorDegrau(CoresJogo cores) {
    switch (widget.estilo) {
      case EstiloBotaoJogo.primario:
        return cores.corCoralEscuro;
      case EstiloBotaoJogo.secundario:
        return cores.usaNeon ? cores.corCiano : cores.corLinha;
      case EstiloBotaoJogo.destaque:
        return cores.usaNeon ? cores.corLima : cores.corVioletaEscuro;
      case EstiloBotaoJogo.hero:
        return cores.usaNeon ? cores.corLima : cores.corLinha;
    }
  }

  Color _buscarCorTexto(CoresJogo cores) {
    switch (widget.estilo) {
      case EstiloBotaoJogo.primario:
        return cores.corTextoSobreDestaque;
      case EstiloBotaoJogo.secundario:
        return cores.usaNeon ? cores.corCiano : cores.corTinta;
      case EstiloBotaoJogo.destaque:
        return cores.usaNeon ? cores.corFundo : cores.corTextoSobreDestaque;
      case EstiloBotaoJogo.hero:
        return cores.usaNeon ? cores.corFundo : cores.corVioleta;
    }
  }

  List<BoxShadow> _montarSombras(CoresJogo cores, Color corDegrau, double vlDeslocamento) {
    if (cores.usaNeon) {
      final double vlRaioBrilho = _pressionado ? cores.vlBrilho * 0.5 : cores.vlBrilho;

      return <BoxShadow>[BoxShadow(color: corDegrau.withValues(alpha: 0.45), blurRadius: vlRaioBrilho)];
    }

    return <BoxShadow>[BoxShadow(color: corDegrau, offset: Offset(0.0, vlDeslocamento))];
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final Color corFundo = _buscarCorFundo(cores);
    final Color corDegrau = _buscarCorDegrau(cores);
    final Color corTexto = _buscarCorTexto(cores);
    final String dsTexto = cores.usaNeon ? widget.dsRotulo.toUpperCase() : widget.dsRotulo;
    final double vlDegrauAtual = _pressionado ? cores.vlDegrau * 0.4 : cores.vlDegrau;
    final double vlAfundo = _pressionado ? cores.vlDegrau * 0.6 : 0.0;
    final bool desabilitado = widget.onTap == null;

    final Widget conteudo = Row(
      mainAxisSize: widget.expandido ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (widget.icone != null) ...<Widget>[
          Icon(
            widget.icone,
            size: 18.0,
            color: corTexto,
          ),
          const SizedBox(
            width: 8.0,
          ),
        ],
        Text(dsTexto, style: tema.textTheme.labelLarge?.copyWith(color: corTexto)),
      ],
    );

    return Opacity(
      opacity: desabilitado ? 0.55 : 1.0,
      child: GestureDetector(
        onTap: () => _acionarToque(),
        onTapDown: (_) => _alterarPressionado(true),
        onTapUp: (_) => _alterarPressionado(false),
        onTapCancel: () => _alterarPressionado(false),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: cores.vlDegrau,
          ),
          child: Transform.translate(
            offset: Offset(0.0, vlAfundo),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              width: widget.expandido ? double.infinity : null,
              padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 22.0, vertical: 12.0),
              decoration: BoxDecoration(
                color: corFundo,
                borderRadius: BorderRadius.circular(cores.vlRaioBotao),
                border: cores.usaNeon ? Border.all(color: corDegrau, width: cores.vlBordaNeon) : null,
                boxShadow: _montarSombras(cores, corDegrau, vlDegrauAtual),
              ),
              child: conteudo,
            ),
          ),
        ),
      ),
    );
  }
}
