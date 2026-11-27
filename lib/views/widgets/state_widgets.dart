import 'package:flutter/material.dart';

/// Estado "carregando".
class LoadingStateWidget extends StatelessWidget {
  const LoadingStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// Estado "vazio".
class EmptyStateWidget extends StatelessWidget {
  final String message;
  final Color? foregroundColor;

  const EmptyStateWidget({
    super.key,
    required this.message,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 64, color: foregroundColor),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: foregroundColor),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado "erro", com botão para tentar de novo.
class ErrorStateWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final Color? foregroundColor;

  const ErrorStateWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: foregroundColor),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Miniatura circular de imagem da internet, com ícone caso a imagem falhe.
class NetworkThumb extends StatelessWidget {
  final String url;
  final double size;

  const NetworkThumb({super.key, required this.url, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url.isEmpty
            ? const Icon(Icons.restaurant)
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.restaurant),
              ),
      ),
    );
  }
}
