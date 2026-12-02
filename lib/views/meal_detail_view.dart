import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/meal_detail.dart';
import '../services/voice_service.dart';
import '../viewmodels/meal_detail_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'widgets/read_aloud_button.dart';
import 'widgets/responsive_safe_area.dart';
import 'widgets/state_widgets.dart';

/// Tela 5 - Detalhes da receita.
class MealDetailView extends StatelessWidget {
  final String mealId;
  final String mealName;

  const MealDetailView({
    super.key,
    required this.mealId,
    required this.mealName,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MealDetailViewModel(mealId: mealId)..loadDetail(),
      child: Scaffold(
        body: ResponsiveSafeArea(
          child: Consumer<MealDetailViewModel>(
            builder: (context, viewModel, _) {
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    title: Text(mealName, overflow: TextOverflow.ellipsis),
                    centerTitle: true,
                    backgroundColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    pinned: false,
                    floating: false,
                    snap: false,
                  ),
                  switch (viewModel.state) {
                    ViewState.loading => SliverFillRemaining(
                      hasScrollBody: false,
                      child: LoadingStateWidget(
                        message: viewModel.loadingMessage,
                      ),
                    ),
                    ViewState.error => SliverFillRemaining(
                      child: ErrorStateWidget(
                        message: viewModel.errorMessage,
                        onRetry: viewModel.loadDetail,
                      ),
                    ),
                    ViewState.empty => const SliverFillRemaining(
                      child: EmptyStateWidget(
                        message: 'Detalhes da receita não encontrados.',
                      ),
                    ),
                    ViewState.success => _MealDetailContent(
                      viewModel: viewModel,
                    ),
                  },
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MealDetailContent extends StatelessWidget {
  final MealDetailViewModel viewModel;

  const _MealDetailContent({required this.viewModel});

  MealDetail get meal => viewModel.meal!;
  bool get _portuguese => viewModel.showingTranslation;

  /// Descrição automática da foto, montada com os dados da receita.
  String get _imageDescription {
    final details = [
      if (meal.category.isNotEmpty) 'categoria ${viewModel.categoryLabel}',
      if (meal.area.isNotEmpty) 'culinária ${viewModel.areaLabel}',
    ];
    final suffix = details.isEmpty ? '' : ', ${details.join(', ')}';
    return 'Foto do prato ${meal.name} pronto para servir$suffix.';
  }

  /// Texto lido pelo botão "Ouvir receita", no idioma que está na tela.
  String get _textToRead => [
    meal.name,
    _portuguese ? 'Ingredientes:' : 'Ingredients:',
    ...meal.ingredients.map((item) => '$item.'),
    _portuguese ? 'Modo de preparo:' : 'Instructions:',
    meal.instructions,
  ].join('\n');

  /// Avisa que o texto foi traduzido por máquina e permite ver o original
  /// (controle e liberdade do usuário).
  Widget _translationNotice(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final String message;
    if (viewModel.translationUnavailable) {
      message =
          'Tradução indisponível agora (sem internet ou limite diário). '
          'Mostrando o texto original em inglês.';
    } else if (_portuguese) {
      message = 'Traduzido automaticamente do inglês.';
    } else {
      message = 'Mostrando o texto original em inglês.';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.translate, size: 20, color: scheme.onPrimaryContainer),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
          if (viewModel.hasTranslation)
            TextButton(
              onPressed: viewModel.toggleOriginal,
              child: Text(_portuguese ? 'Ver original' : 'Ver em português'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                meal.thumbUrl,
                fit: BoxFit.cover,
                semanticLabel: _imageDescription,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(
                    Icons.restaurant,
                    size: 64,
                    semanticLabel: 'Foto de ${meal.name} indisponível',
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(meal.name, style: textTheme.headlineSmall),
          ),
          const SizedBox(height: 12),
          _translationNotice(context),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ReadAloudButton(
              // Troca de idioma recria o botão e para a leitura em curso.
              key: ValueKey(_portuguese),
              textBuilder: () => _textToRead,
              language: _portuguese
                  ? VoiceLanguage.portuguese
                  : VoiceLanguage.english,
              label: _portuguese
                  ? 'Ouvir receita'
                  : 'Ouvir receita (em inglês)',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (meal.category.isNotEmpty)
                Semantics(
                  label: 'Categoria: ${viewModel.categoryLabel}',
                  excludeSemantics: true,
                  child: Chip(
                    avatar: const Icon(Icons.category, size: 18),
                    label: Text(viewModel.categoryLabel),
                  ),
                ),
              if (meal.area.isNotEmpty)
                Semantics(
                  label: 'Culinária: ${viewModel.areaLabel}',
                  excludeSemantics: true,
                  child: Chip(
                    avatar: const Icon(Icons.public, size: 18),
                    label: Text(viewModel.areaLabel),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              'Ingredientes (${meal.ingredients.length})',
              style: textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          ...meal.ingredients.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(child: Text('•  ')),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text('Modo de preparo', style: textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          Text(meal.instructions),
        ]),
      ),
    );
  }
}
