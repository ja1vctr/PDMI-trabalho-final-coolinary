import 'package:material_ui/material_ui.dart';

import '../../services/voice_service.dart';

/// Botão de microfone para preencher um campo de texto por ditado.
///
/// Use como `suffixIcon` de um [TextField]. O texto falado é acrescentado ao
/// que já estava escrito, então dá para ditar em partes.
class DictationButton extends StatefulWidget {
  final TextEditingController controller;
  final VoiceLanguage language;

  /// Chamado quando o ditado termina com algum texto reconhecido.
  final VoidCallback? onFinished;

  const DictationButton({
    super.key,
    required this.controller,
    this.language = VoiceLanguage.portuguese,
    this.onFinished,
  });

  @override
  State<DictationButton> createState() => _DictationButtonState();
}

class _DictationButtonState extends State<DictationButton> {
  final _dictation = DictationService.instance;
  bool _listening = false;
  bool _starting = false;
  bool _heardSomething = false;

  @override
  void dispose() {
    if (_listening) _dictation.stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_listening) {
      await _dictation.stop();
      return;
    }

    setState(() => _starting = true);
    final ready = await _dictation.ensureReady();
    if (!mounted) return;

    if (!ready) {
      setState(() => _starting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ditado indisponível. Verifique a permissão do microfone ou use '
            'Chrome/Edge no computador.',
          ),
        ),
      );
      return;
    }

    final baseText = widget.controller.text.trimRight();
    _heardSomething = false;

    await _dictation.listen(
      language: widget.language,
      onText: (words) {
        if (!mounted || words.isEmpty) return;
        _heardSomething = true;
        final text = baseText.isEmpty ? words : '$baseText $words';
        widget.controller.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      },
      onStopped: () {
        if (!mounted) return;
        setState(() => _listening = false);
        final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
        if (_heardSomething) {
          widget.onFinished?.call();
        } else {
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Não ouvi nada. Confira se o microfone está ligado e fale '
                'logo depois de tocar no botão.',
              ),
            ),
          );
        }
      },
    );

    if (mounted) {
      setState(() {
        _starting = false;
        _listening = true;
      });
      // Status visível: a pessoa sabe que o app está ouvindo.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.mic, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Ouvindo... pode falar. Toque no microfone para parar.',
                  ),
                ),
              ],
            ),
            duration: Duration(seconds: 4),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final languageName = widget.language == VoiceLanguage.english
        ? ' em inglês'
        : '';

    return IconButton(
      onPressed: _starting ? null : _toggle,
      tooltip: _listening ? 'Parar ditado' : 'Ditar texto$languageName',
      isSelected: _listening,
      color: colors.onSurfaceVariant,
      selectedIcon: Icon(Icons.mic, color: colors.error),
      icon: const Icon(Icons.mic_none),
    );
  }
}
