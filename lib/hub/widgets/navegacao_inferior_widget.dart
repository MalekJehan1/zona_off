import 'package:flutter/material.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class _ItemNavegacao {
  final IconData icone;
  final String dsRotulo;

  const _ItemNavegacao({required this.icone, required this.dsRotulo});
}

class NavegacaoInferiorWidget extends StatelessWidget {
  final ValueChanged<int> onSelecionarAba;
  final int indiceAtual;

  const NavegacaoInferiorWidget({super.key, required this.onSelecionarAba, required this.indiceAtual});

  static const List<_ItemNavegacao> _listaItem = <_ItemNavegacao>[
    _ItemNavegacao(icone: Icons.grid_view_rounded, dsRotulo: 'Início'),
    _ItemNavegacao(icone: Icons.emoji_events_rounded, dsRotulo: 'Recordes'),
    _ItemNavegacao(icone: Icons.settings_rounded, dsRotulo: 'Ajustes'),
  ];

  void _selecionarAba(int indice) {
    onSelecionarAba(indice);
  }

  Widget _montarItem(BuildContext context, int indice) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final _ItemNavegacao item = _listaItem[indice];
    final bool selecionado = indice == indiceAtual;
    final Color corTexto = selecionado ? cores.corNavAtivoTexto : cores.corTintaSuave;

    return GestureDetector(
      onTap: () => _selecionarAba(indice),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(
          horizontal: 18.0,
          vertical: 8.0,
        ),
        decoration: BoxDecoration(color: selecionado ? cores.corNavAtivoFundo : Colors.transparent, borderRadius: BorderRadius.circular(16.0)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              item.icone,
              size: 22.0,
              color: corTexto,
            ),
            const SizedBox(
              height: 2.0,
            ),
            Text(
              item.dsRotulo,
              style: tema.textTheme.bodySmall?.copyWith(color: corTexto, fontSize: 11.0, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16.0, 6.0, 16.0, 14.0),
        padding: const EdgeInsets.symmetric(
          horizontal: 8.0,
          vertical: 8.0,
        ),
        decoration: BoxDecoration(
          color: cores.corSuperficie.withValues(alpha: cores.usaNeon ? 0.94 : 1.0),
          borderRadius: BorderRadius.circular(cores.vlRaioCartao),
          border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
          boxShadow: cores.usaNeon
              ? <BoxShadow>[BoxShadow(color: cores.corSombraEscura.withValues(alpha: 0.6), offset: const Offset(0.0, 10.0), blurRadius: 26.0)]
              : <BoxShadow>[
                  BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 5.0)),
                  BoxShadow(color: cores.corTinta.withValues(alpha: 0.10), offset: const Offset(0.0, 10.0), blurRadius: 22.0),
                ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List<Widget>.generate(_listaItem.length, (int indice) => _montarItem(context, indice)),
        ),
      ),
    );
  }
}
