import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/community_categories.dart';
import '../models/community_recipe.dart';
import '../viewmodels/community_recipes_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'community_recipe_form_view.dart';
import 'theme/app_theme.dart';
import 'widgets/read_aloud_button.dart';
import 'widgets/responsive_safe_area.dart';
import 'widgets/state_widgets.dart';
import 'widgets/windowsill_search_bar.dart';

/// Lista colaborativa: todos os usuarios autenticados veem os mesmos dados.
class CommunityRecipesView extends StatelessWidget {
  const CommunityRecipesView({super.key});

  Future<void> _openForm(
    BuildContext context, [
    CommunityRecipe? recipe,
  ]) async {
    final viewModel = context.read<CommunityRecipesViewModel>();
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => CommunityRecipeFormView(recipe: recipe),
      ),
    );

    if (saved == true && context.mounted) {
      await viewModel.loadRecipes();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              recipe == null
                  ? 'Receita cadastrada com sucesso.'
                  : 'Receita atualizada com sucesso.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CommunityRecipe recipe,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir receita?'),
        content: Text(
          '"${recipe.name}" será removida para todos os usuários. '
          'Se mudar de ideia, toque em "Desfazer" logo em seguida.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final viewModel = context.read<CommunityRecipesViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final error = await viewModel.deleteRecipe(recipe.id);
    if (!context.mounted) return;

    // Saída de emergência: a exclusão pode ser desfeita por alguns segundos.
    messenger.showSnackBar(
      SnackBar(
        content: Text(error ?? '"${recipe.name}" foi excluída.'),
        duration: const Duration(seconds: 6),
        action: error != null
            ? null
            : SnackBarAction(
                label: 'Desfazer',
                onPressed: () async {
                  final restoreError = await viewModel.restoreRecipe(recipe);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        restoreError ?? '"${recipe.name}" foi restaurada.',
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CommunityRecipesViewModel()..loadRecipes(),
      child: Consumer<CommunityRecipesViewModel>(
        builder: (context, viewModel, _) {
          // Atalho para quem já conhece o app: Alt+N cria uma receita.
          return CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.keyN, alt: true): () =>
                  _openForm(context),
            },
            child: Focus(
              autofocus: true,
              child: Scaffold(
                body: ResponsiveSafeArea(
                  backgroundAsset: 'assets/listas_background.jpg',
                  child: RefreshIndicator(
                    onRefresh: viewModel.loadRecipes,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        const SliverAppBar(
                          title: Text('Receitas da comunidade'),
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
                            child: _Toolbar(
                              onNewRecipe: () => _openForm(context),
                              filter: _CategoryFilter(
                                category: viewModel.categoryFilter,
                                onApply: viewModel.applyCategoryFilter,
                                onClear: viewModel.clearCategoryFilter,
                              ),
                            ),
                          ),
                        ),
                        switch (viewModel.state) {
                          ViewState.loading => const SliverFillRemaining(
                            hasScrollBody: false,
                            child: LoadingStateWidget(
                              message: 'Buscando as receitas da comunidade...',
                            ),
                          ),
                          ViewState.error => SliverFillRemaining(
                            child: ErrorStateWidget(
                              message: viewModel.errorMessage,
                              onRetry: viewModel.loadRecipes,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ViewState.empty => SliverFillRemaining(
                            child: EmptyStateWidget(
                              message: viewModel.hasCategoryFilter
                                  ? 'Nenhuma receita encontrada para a categoria "${viewModel.categoryFilter}".'
                                  : 'Nenhuma receita comunitária cadastrada. Toque em "Nova receita", no topo, para começar.',
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ViewState.success => SliverPadding(
                            padding: const EdgeInsets.all(16),
                            sliver: SliverList.separated(
                              itemCount: viewModel.recipes.length + 1,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  return ResultCount(
                                    count: viewModel.recipes.length,
                                    singular: 'receita',
                                    plural: 'receitas',
                                  );
                                }
                                final recipe = viewModel.recipes[index - 1];
                                return _RecipeCard(
                                  recipe: recipe,
                                  deleting: viewModel.deleting,
                                  onEdit: () => _openForm(context, recipe),
                                  onDelete: () =>
                                      _confirmDelete(context, recipe),
                                );
                              },
                            ),
                          ),
                        },
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Topo da lista: primeiro a ação principal ("Nova receita"), à esquerda,
/// onde o olhar começa a leitura; depois o filtro.
class _Toolbar extends StatelessWidget {
  final VoidCallback onNewRecipe;
  final Widget filter;

  const _Toolbar({required this.onNewRecipe, required this.filter});

  @override
  Widget build(BuildContext context) {
    final button = Padding(
      // Alinha a base do botão com a base do peitoril.
      padding: const EdgeInsets.only(bottom: 6),
      child: FilledButton.icon(
        onPressed: onNewRecipe,
        style: FilledButton.styleFrom(minimumSize: const Size(0, 58)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova receita'),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 560) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              button,
              const SizedBox(width: 16),
              Expanded(child: filter),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: button),
            filter,
          ],
        );
      },
    );
  }
}

/// Filtro por categoria: lista pré-definida, a mesma usada no cadastro.
class _CategoryFilter extends StatelessWidget {
  static const _all = '';

  final String category;
  final ValueChanged<String> onApply;
  final VoidCallback onClear;

  const _CategoryFilter({
    required this.category,
    required this.onApply,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final options = CommunityCategories.optionsIncluding(category);

    return WindowsillSearchBar(
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              // Recria o menu quando o filtro muda por fora (ex.: limpar).
              key: ValueKey(category),
              initialValue: category,
              isExpanded: true,
              borderRadius: BorderRadius.circular(AppRadii.field),
              dropdownColor: Colors.white,
              menuMaxHeight: 360,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              decoration: const InputDecoration(
                labelText: 'Filtrar por categoria',
                prefixIcon: Icon(Icons.filter_list),
              ),
              items: [
                const DropdownMenuItem(
                  value: _all,
                  child: Text('Todas as categorias'),
                ),
                for (final option in options)
                  DropdownMenuItem(value: option, child: Text(option)),
              ],
              onChanged: (value) {
                if (value == null || value == _all) {
                  onClear();
                } else {
                  onApply(value);
                }
              },
            ),
          ),
          // Saída rápida do filtro ativo.
          if (category.isNotEmpty)
            IconButton(
              onPressed: onClear,
              tooltip: 'Limpar filtro',
              icon: const Icon(Icons.close),
            ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final CommunityRecipe recipe;
  final bool deleting;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  const _RecipeCard({
    required this.recipe,
    required this.deleting,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        leading: const ExcludeSemantics(
          child: CircleAvatar(child: Icon(Icons.restaurant_menu)),
        ),
        title: Text(
          recipe.name,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Categoria: ${recipe.category}'),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReadAloudButton(
                  textBuilder: () => [
                    recipe.name,
                    'Categoria: ${recipe.category}.',
                    'Ingredientes:',
                    recipe.ingredients,
                    'Modo de preparo:',
                    recipe.instructions,
                  ].join('\n'),
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    'Ingredientes',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(recipe.ingredients),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    'Modo de preparo',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(recipe.instructions),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: deleting ? null : onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Editar'),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: deleting ? null : onDelete,
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Excluir'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
