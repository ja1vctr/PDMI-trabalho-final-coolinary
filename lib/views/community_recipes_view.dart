import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/community_recipe.dart';
import '../viewmodels/community_recipes_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'community_recipe_form_view.dart';
import 'widgets/responsive_safe_area.dart';
import 'widgets/state_widgets.dart';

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
          '"${recipe.name}" sera removida para todos os usuarios. '
          'Essa acao nao pode ser desfeita.',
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

    final error = await context.read<CommunityRecipesViewModel>().deleteRecipe(
      recipe.id,
    );
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Receita excluida com sucesso.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CommunityRecipesViewModel()..loadRecipes(),
      child: Consumer<CommunityRecipesViewModel>(
        builder: (context, viewModel, _) {
          return Scaffold(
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
                    switch (viewModel.state) {
                      ViewState.loading => const SliverFillRemaining(
                        child: LoadingStateWidget(),
                      ),
                      ViewState.error => SliverFillRemaining(
                        child: ErrorStateWidget(
                          message: viewModel.errorMessage,
                          onRetry: viewModel.loadRecipes,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      ViewState.empty => const SliverFillRemaining(
                        child: EmptyStateWidget(
                          message: 'Nenhuma receita comunitaria cadastrada. Toque em "Nova receita" para começar.',
                          foregroundColor: Colors.white,
                        ),
                      ),
                      ViewState.success => SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverList.separated(
                          itemCount: viewModel.recipes.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final recipe = viewModel.recipes[index];
                            return _RecipeCard(
                              recipe: recipe,
                              deleting: viewModel.deleting,
                              onEdit: () => _openForm(context, recipe),
                              onDelete: () => _confirmDelete(context, recipe),
                            );
                          },
                        ),
                      ),
                    },
                  ],
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Nova receita'),
            ),
          );
        },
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
        leading: const CircleAvatar(child: Icon(Icons.restaurant_menu)),
        title: Text(
          recipe.name,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(recipe.category),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ingredientes',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(recipe.ingredients),
                const SizedBox(height: 16),
                Text(
                  'Modo de preparo',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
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
                      onPressed: onDelete,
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
