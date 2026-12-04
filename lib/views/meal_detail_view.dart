import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/meal_detail.dart';
import '../services/voice_service.dart';
import '../viewmodels/meal_detail_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'theme/deco_brasil.dart';
import 'widgets/deco/deco_ornaments.dart';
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
        color: scheme.primaryContainer.withValues(alpha: 0.7),
        border: Border.all(color: DecoColors.ouroVelho, width: 0.8),
      ),
      child: Row(
        children: [
          const Icon(Icons.translate, size: 20, color: DecoColors.terracota),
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

  /// Título de seção dentro da ficha: VERSALETE — losango — linha.
  Widget _sectionTitle(String text) => Semantics(
    header: true,
    child: DiamondDivider(
      label: text.toUpperCase(),
      color: DecoColors.ouroVelho,
      style: DecoFonts.labelStyle(
        size: 12.5,
        spacing: 2.4,
        color: DecoColors.terracota,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 480;

    // A receita vira uma "ficha" de papel creme dentro da moldura Art Déco,
    // com a foto do prato emoldurada como um quadro do museu.
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(compact ? 12 : 16, 8, compact ? 12 : 16, 32),
      sliver: SliverToBoxAdapter(
        child: DecoFrame(
          color: DecoColors.ouroVelho,
          fill: const Color(0xFFFCF8F1),
          shadowColor: Colors.black,
          padding: EdgeInsets.fromLTRB(
            compact ? 18 : 30,
            30,
            compact ? 18 : 30,
            26,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoPhotoFrame(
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
                        color: DecoColors.terracota,
                        semanticLabel: 'Foto de ${meal.name} indisponível',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                child: Text(
                  meal.name,
                  textAlign: TextAlign.center,
                  style: DecoFonts.titleStyle(size: compact ? 30 : 36),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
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
              _translationNotice(context),
              const SizedBox(height: 14),
              Center(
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
              const SizedBox(height: 24),
              _sectionTitle('Ingredientes (${meal.ingredients.length})'),
              const SizedBox(height: 12),
              ...meal.ingredients.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ExcludeSemantics(
                        child: Padding(
                          padding: EdgeInsets.only(top: 6, right: 12),
                          child: Icon(
                            Icons.square,
                            size: 7,
                            color: DecoColors.ouroVelho,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(item, style: const TextStyle(height: 1.45)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Modo de preparo'),
              const SizedBox(height: 12),
              Text(
                meal.instructions,
                style: const TextStyle(height: 1.6, fontSize: 15.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
