import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zona_off/ajustes/ajustes_notifier.dart';
import 'package:zona_off/core/componentes/pilula_info.dart';
import 'package:zona_off/core/componentes/seletor_opcao.dart';
import 'package:zona_off/core/feedback/vibracao.dart';
import 'package:zona_off/core/som/som_servico.dart';
import 'package:zona_off/core/tema/cores_jogo.dart';

class AjustesPage extends ConsumerWidget {
  const AjustesPage({super.key});

  static const List<OpcaoSeletor<String>> _listaModoTema = <OpcaoSeletor<String>>[
    OpcaoSeletor<String>(valor: 'sistema', dsRotulo: 'Sistema'),
    OpcaoSeletor<String>(valor: 'claro', dsRotulo: 'Claro'),
    OpcaoSeletor<String>(valor: 'escuro', dsRotulo: 'Escuro'),
  ];

  void _alterarModoTema(WidgetRef ref, String dsModoTema) {
    ref.read(ajustesProvider.notifier).alterarModoTema(dsModoTema);
    ref.read(vibracaoProvider).vibrarLeve();
  }

  void _alternarVibracao(WidgetRef ref) {
    ref.read(ajustesProvider.notifier).alternarVibracao();
    ref.read(vibracaoProvider).vibrarLeve();
  }

  void _alternarSom(WidgetRef ref) {
    ref.read(ajustesProvider.notifier).alternarSom();
    ref.read(vibracaoProvider).vibrarLeve();

    if (ref.read(ajustesProvider).som) {
      ref.read(somServicoProvider).tocarToque();
    }
  }

  Widget _montarCartaoLinha(BuildContext context, {required Widget child}) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;

    return Container(
      margin: const EdgeInsets.only(
        bottom: 12.0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 14.0,
        vertical: 14.0,
      ),
      decoration: BoxDecoration(
        color: cores.corSuperficie,
        borderRadius: BorderRadius.circular(16.0),
        border: cores.usaNeon ? Border.all(color: cores.corLinha, width: 1.0) : null,
        boxShadow: cores.usaNeon ? null : <BoxShadow>[BoxShadow(color: cores.corLinha, offset: const Offset(0.0, 4.0))],
      ),
      child: child,
    );
  }

  Widget _montarInterruptor(BuildContext context, bool ativo) {
    final CoresJogo cores = Theme.of(context).extension<CoresJogo>()!;
    final Color corFundo = ativo ? cores.corMenta : cores.corLinha;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: 46.0,
      height: 26.0,
      padding: const EdgeInsets.all(3.0),
      decoration: BoxDecoration(color: corFundo, borderRadius: BorderRadius.circular(13.0)),
      alignment: ativo ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: 20.0,
        height: 20.0,
        decoration: BoxDecoration(
          color: cores.corTextoSobreDestaque,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData tema = Theme.of(context);
    final CoresJogo cores = tema.extension<CoresJogo>()!;
    final AjustesEstado estado = ref.watch(ajustesProvider);
    final String dsTitulo = cores.usaNeon ? 'Ajustes'.toUpperCase() : 'Ajustes';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18.0, 12.0, 18.0, 24.0),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  dsTitulo,
                  style: tema.textTheme.headlineMedium,
                ),
              ),
              const PilulaInfo(
                dsTexto: 'Offline',
                icone: Icons.airplanemode_active_rounded,
              ),
            ],
          ),
          const SizedBox(
            height: 4.0,
          ),
          Text(
            'Preferências salvas no aparelho',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(
            height: 18.0,
          ),
          _montarCartaoLinha(
            context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Aparência',
                  style: tema.textTheme.titleMedium,
                ),
                const SizedBox(
                  height: 4.0,
                ),
                Text(
                  'Claro: Brinquedo · Escuro: Neon',
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(
                  height: 12.0,
                ),
                SeletorOpcao<String>(
                  onSelecionar: (String dsModo) => _alterarModoTema(ref, dsModo),
                  listaOpcao: _listaModoTema,
                  valorSelecionado: estado.dsModoTema,
                  rolavel: false,
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _alternarVibracao(ref),
            child: _montarCartaoLinha(
              context,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Vibração',
                          style: tema.textTheme.titleMedium,
                        ),
                        const SizedBox(
                          height: 2.0,
                        ),
                        Text(
                          'Toque leve ao jogar e vencer',
                          style: tema.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    width: 12.0,
                  ),
                  _montarInterruptor(context, estado.vibrar),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _alternarSom(ref),
            child: _montarCartaoLinha(
              context,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Sons',
                          style: tema.textTheme.titleMedium,
                        ),
                        const SizedBox(
                          height: 2.0,
                        ),
                        Text(
                          'Efeitos curtos ao jogar e vencer',
                          style: tema.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    width: 12.0,
                  ),
                  _montarInterruptor(context, estado.som),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
