import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import '../models/meals_query.dart';
import '../viewmodels/categories_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'meals_view.dart';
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
                  switch (viewModel.state) {
                    ViewState.loading => const SliverFillRemaining(
                      child: LoadingStateWidget(),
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
                    ViewState.success => SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      sliver: SliverList.separated(
                        itemCount: viewModel.categories.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final category = viewModel.categories[index];
                          return Card(
                            margin: EdgeInsets.zero,
                            elevation: 2,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MealsView(
                                    query: MealsQuery(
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
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            category.name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            category.description,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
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
                                    const SizedBox(width: 12),
                                    // Icon(
                                    //   Icons.chevron_right,
                                    //   color: Theme.of(context)
                                    //       .colorScheme
                                    //       .onSurfaceVariant,
                                    // ),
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
