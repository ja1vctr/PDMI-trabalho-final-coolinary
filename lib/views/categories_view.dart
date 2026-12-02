import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import '../models/meals_query.dart';
import '../viewmodels/categories_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'meals_view.dart';
import 'theme/app_theme.dart';
import 'widgets/dictation_button.dart';
import 'widgets/windowsill_search_bar.dart';
import 'widgets/responsive_safe_area.dart';
import 'widgets/state_widgets.dart';

/// Tela 2 - Lista de categorias (vindas da API).
class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CategoriesViewModel()..loadCategories(),
      child: Scaffold(
        body: ResponsiveSafeArea(
          backgroundAsset: 'assets/listas_background.jpg',
          child: Consumer<CategoriesViewModel>(
            builder: (context, viewModel, _) {
              return CustomScrollView(
                slivers: [
                  const SliverAppBar(
                    title: Text('Categorias'),
                    centerTitle: true,
                    backgroundColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    pinned: false,
                    floating: false,
                    snap: false,
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: _CategorySearchField(
                        showClear: viewModel.hasCategoryFilter,
                        onChanged: viewModel.filterCategories,
                        onClear: viewModel.clearCategoryFilter,
                      ),
                    ),
                  ),
                  switch (viewModel.state) {
                    ViewState.loading => const SliverFillRemaining(
                      hasScrollBody: false,
                      child: LoadingStateWidget(
                        message: 'Separando as categorias...',
                      ),
                    ),
                    ViewState.error => SliverFillRemaining(
                      child: ErrorStateWidget(
                        message: viewModel.errorMessage,
                        onRetry: viewModel.loadCategories,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ViewState.empty => const SliverFillRemaining(
                      child: EmptyStateWidget(
                        message: 'Nenhuma categoria encontrada.',
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ViewState.success =>
                      viewModel.categories.isEmpty
                          ? SliverFillRemaining(
                              child: EmptyStateWidget(
                                message:
                                    'Nenhuma categoria encontrada para "${viewModel.categoryFilter}".',
                                foregroundColor: Colors.white,
                              ),
                            )
                          : SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              sliver: SliverList.separated(
                                itemCount: viewModel.categories.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final category = viewModel.categories[index];
                                  return Card(
                                    margin: EdgeInsets.zero,
                                    elevation: 2,
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => MealsView(
                                            initialQuery: MealsQuery(
                                              type: MealsQueryType.category,
                                              value: category.name,
                                            ),
                                          ),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            NetworkThumb(
                                              url: category.thumbUrl,
                                              size: 72,
                                              semanticLabel:
                                                  'Imagem ilustrativa da categoria ${viewModel.labelFor(category)}',
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    viewModel.labelFor(
                                                      category,
                                                    ),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleMedium
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    viewModel.descriptionFor(
                                                      category,
                                                    ),
                                                    maxLines: 3,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          color: Theme.of(context)
                                                              .colorScheme
                                                              .onSurfaceVariant,
                                                          height: 1.35,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            // Seta: sinaliza que o cartão
                                            // abre as receitas (affordance).
                                            const Icon(
                                              Icons.chevron_right,
                                              color: AppColors.primary,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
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

class _CategorySearchField extends StatefulWidget {
  final bool showClear;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _CategorySearchField({
    required this.showClear,
    required this.onChanged,
    required this.onClear,
  });

  @override
  State<_CategorySearchField> createState() => _CategorySearchFieldState();
}

class _CategorySearchFieldState extends State<_CategorySearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onClear();
  }

  @override
  Widget build(BuildContext context) {
    return WindowsillSearchBar(
      child: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: 'Filtrar categorias',
          hintText: 'Ex.: sobremesas, massas, frango',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.showClear)
                IconButton(
                  onPressed: _clear,
                  tooltip: 'Limpar filtro',
                  icon: const Icon(Icons.close),
                ),
              DictationButton(
                controller: _controller,
                onFinished: () => widget.onChanged(_controller.text),
              ),
            ],
          ),
        ),
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
      ),
    );
  }
}
