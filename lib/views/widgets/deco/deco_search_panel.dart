import 'package:material_ui/material_ui.dart';

import '../../theme/deco_brasil.dart';
import 'deco_ornaments.dart';

/// Painel de busca/filtro no estilo da caixa de login: papel creme,
/// moldura dourada dupla com cantos em degrau e losangos no meio das bordas.
///
/// O campo de dentro não desenha a própria caixa (o painel já é a caixa).
/// Quando qualquer campo dentro dele recebe foco, a moldura fica verde-mata
/// e ganha um anel dourado: o foco fica evidente (WCAG 2.4.7).
class DecoSearchPanel extends StatefulWidget {
  const DecoSearchPanel({super.key, required this.child});

  /// Normalmente um campo de texto ou um menu.
  final Widget child;

  @override
  State<DecoSearchPanel> createState() => _DecoSearchPanelState();
}

class _DecoSearchPanelState extends State<DecoSearchPanel> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final fieldTheme = Theme.of(context).copyWith(
      inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
      ),
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        border: Border.all(
          color: _focused ? DecoColors.ouroClaro : Colors.transparent,
          width: 2,
        ),
      ),
      child: DecoFrame(
        color: _focused ? DecoColors.mata : DecoColors.ouroVelho,
        fill: DecoColors.papel,
        shadowColor: Colors.black,
        notch: 10,
        padding: const EdgeInsets.fromLTRB(14, 8, 10, 6),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (hasFocus) => setState(() => _focused = hasFocus),
          child: Theme(data: fieldTheme, child: widget.child),
        ),
      ),
    );
  }
}
