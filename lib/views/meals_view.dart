import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meals_query.dart';
import '../viewmodels/meals_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'meal_detail_view.dart';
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
        appBar: AppBar(
          title: Text(query.title, overflow: TextOverflow.ellipsis),
        ),
        body: SafeArea(
          child: Consumer<MealsViewModel>(
            builder: (context, viewModel, _) {
              switch (viewModel.state) {
                case ViewState.loading:
                  return const LoadingStateWidget();
                case ViewState.error:
                  return ErrorStateWidget(
                    message: viewModel.errorMessage,
                    onRetry: viewModel.loadMeals,
                  );
                case ViewState.empty:
                  return EmptyStateWidget(
                    message:
                        'Nenhuma receita encontrada para "${query.value}".',
                  );
                case ViewState.success:
                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: viewModel.meals.length,
                    itemBuilder: (context, index) {
                      final meal = viewModel.meals[index];
                      return Card(
                        child: ListTile(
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
                  );
              }
            },
          ),
        ),
      ),
    );
  }
}
