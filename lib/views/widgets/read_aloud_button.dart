import 'package:material_ui/material_ui.dart';

import '../../services/voice_service.dart';

/// Botão que lê um texto em voz alta e vira "Parar leitura" enquanto fala.
class ReadAloudButton extends StatefulWidget {
  /// Texto a ser lido; é montado só quando o botão é tocado.
  final String Function() textBuilder;
  final VoiceLanguage language;
  final String label;

  const ReadAloudButton({
    super.key,
    required this.textBuilder,
    this.language = VoiceLanguage.portuguese,
    this.label = 'Ouvir receita',
  });

  @override
  State<ReadAloudButton> createState() => _ReadAloudButtonState();
}

class _ReadAloudButtonState extends State<ReadAloudButton> {
  final _reader = ReadAloudService.instance;
  bool _speaking = false;

  @override
  void dispose() {
    if (_speaking) _reader.stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_speaking) {
      await _reader.stop();
      return;
    }

    setState(() => _speaking = true);
    try {
      await _reader.speak(
        widget.textBuilder(),
        language: widget.language,
        onStopped: () {
          if (mounted) setState(() => _speaking = false);
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _speaking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Leitura em voz alta indisponível neste dispositivo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ação secundária: contorno verde sobre o papel (o verde cheio fica
    // reservado para a ação principal da tela).
    return OutlinedButton.icon(
      onPressed: _toggle,
      icon: Icon(_speaking ? Icons.stop_circle_outlined : Icons.volume_up),
      label: Text(_speaking ? 'Parar leitura' : widget.label),
    );
  }
}
