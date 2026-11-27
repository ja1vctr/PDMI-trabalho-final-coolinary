import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import '../models/meals_query.dart';
import '../viewmodels/meals_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'meal_detail_view.dart';
import 'widgets/responsive_safe_area.dart';
import 'widgets/state_widgets.dart';

/// Tela 4 - Lista de receitas (por categoria, nome ou ingrediente).
class MealsView extends StatelessWidget {
  final MealsQuery query;

  const MealsView({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MealsViewModel(query: query)..loadMeals(),
      child: Scaffold(
        body: ResponsiveSafeArea(
          backgroundAsset: 'assets/listas_background.jpg',
          child: Consumer<MealsViewModel>(
            builder: (context, viewModel, _) {
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    title: Text(query.value, overflow: TextOverflow.ellipsis),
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
                        onRetry: viewModel.loadMeals,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ViewState.empty => SliverFillRemaining(
                      child: EmptyStateWidget(
                        message:
                            'Nenhuma receita encontrada para "${query.value}".',
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ViewState.success => SliverPadding(
                      padding: const EdgeInsets.all(8),
                      sliver: SliverList.builder(
                        itemCount: viewModel.meals.length,
                        itemBuilder: (context, index) {
                          final meal = viewModel.meals[index];
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              leading: NetworkThumb(url: meal.thumbUrl),
                              title: Text(
                                meal.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MealDetailView(
                                    mealId: meal.id,
                                    mealName: meal.name,
                                  ),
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
