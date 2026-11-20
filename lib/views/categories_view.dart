import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meals_query.dart';
import '../viewmodels/categories_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'meals_view.dart';
import 'widgets/state_widgets.dart';

/// Tela 2 - Lista de categorias (vindas da API).
class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CategoriesViewModel()..loadCategories(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Categorias')),
        body: SafeArea(
          child: Consumer<CategoriesViewModel>(
            builder: (context, viewModel, _) {
              switch (viewModel.state) {
                case ViewState.loading:
                  return const LoadingStateWidget();
                case ViewState.error:
                  return ErrorStateWidget(
                    message: viewModel.errorMessage,
                    onRetry: viewModel.loadCategories,
                  );
                case ViewState.empty:
                  return const EmptyStateWidget(
                      message: 'Nenhuma categoria encontrada.');
                case ViewState.success:
                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: viewModel.categories.length,
                    itemBuilder: (context, index) {
                      final category = viewModel.categories[index];
                      return Card(
                        child: ListTile(
                          leading: NetworkThumb(url: category.thumbUrl),
                          title: Text(category.name),
                          subtitle: Text(
                            category.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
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
