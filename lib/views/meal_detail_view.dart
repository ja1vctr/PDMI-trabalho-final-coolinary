import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal_detail.dart';
import '../viewmodels/meal_detail_viewmodel.dart';
import '../viewmodels/view_state.dart';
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
        appBar: AppBar(
          title: Text(mealName, overflow: TextOverflow.ellipsis),
        ),
        body: SafeArea(
          child: Consumer<MealDetailViewModel>(
            builder: (context, viewModel, _) {
              switch (viewModel.state) {
                case ViewState.loading:
                  return const LoadingStateWidget();
                case ViewState.error:
                  return ErrorStateWidget(
                    message: viewModel.errorMessage,
                    onRetry: viewModel.loadDetail,
                  );
                case ViewState.empty:
                  return const EmptyStateWidget(
                      message: 'Detalhes da receita não encontrados.');
                case ViewState.success:
                  return _MealDetailContent(meal: viewModel.meal!);
              }
            },
          ),
        ),
      ),
    );
  }
}

class _MealDetailContent extends StatelessWidget {
  final MealDetail meal;

  const _MealDetailContent({required this.meal});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.network(
              meal.thumbUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Center(child: Icon(Icons.restaurant, size: 64)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(meal.name, style: textTheme.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (meal.category.isNotEmpty)
              Chip(
                avatar: const Icon(Icons.category, size: 18),
                label: Text(meal.category),
              ),
            if (meal.area.isNotEmpty)
              Chip(
                avatar: const Icon(Icons.public, size: 18),
                label: Text(meal.area),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Ingredientes', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        ...meal.ingredients.map(
          (item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('•  '),
                Expanded(child: Text(item)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Modo de preparo', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(meal.instructions),
      ],
    );
  }
}
