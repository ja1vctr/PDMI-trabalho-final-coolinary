import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/meals_query.dart';
import '../viewmodels/meals_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'meal_detail_view.dart';
import 'widgets/responsive_safe_area.dart';
import 'widgets/state_widgets.dart';

/// Lista de receitas com o formulario de busca integrado.
class MealsView extends StatelessWidget {
  final MealsQuery? initialQuery;

  const MealsView({super.key, this.initialQuery});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MealsViewModel(initialQuery: initialQuery)..loadInitial(),
      child: _MealsViewContent(initialQuery: initialQuery),
    );
  }
}

class _MealsViewContent extends StatefulWidget {
  final MealsQuery? initialQuery;

  const _MealsViewContent({this.initialQuery});

  @override
  State<_MealsViewContent> createState() => _MealsViewContentState();
}

class _MealsViewContentState extends State<_MealsViewContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _termController;

  @override
  void initState() {
    super.initState();
    _termController = TextEditingController(
      text: widget.initialQuery?.value ?? '',
    );
  }

  @override
  void dispose() {
    _termController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    await context.read<MealsViewModel>().search(_termController.text);
  }

  void _selectType(MealsQueryType? type) {
    _termController.clear();
    context.read<MealsViewModel>().selectType(type);
  }

  Widget _typeField(MealsViewModel viewModel) {
    return DropdownButtonFormField<MealsQueryType>(
      initialValue: viewModel.selectedType,
      decoration: const InputDecoration(
        labelText: 'Tipo de busca',
        border: OutlineInputBorder(),
      ),
      items: viewModel.searchTypes
          .map(
            (type) => DropdownMenuItem(
              value: type,
              child: Text(viewModel.labelFor(type)),
            ),
          )
          .toList(),
      onChanged: _selectType,
    );
  }

  Widget _termField(MealsViewModel viewModel) {
    return TextFormField(
      controller: _termController,
      decoration: InputDecoration(
        labelText: viewModel.labelFor(viewModel.selectedType),
        helperText: viewModel.termHelper,
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.search),
      ),
      textInputAction: TextInputAction.search,
      validator: viewModel.validateTerm,
      onFieldSubmitted: (_) => _submit(),
    );
  }

  Widget _searchCard(MealsViewModel viewModel) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 640;

            return Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Encontre sua proxima receita',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 220, child: _typeField(viewModel)),
                        const SizedBox(width: 12),
                        Expanded(child: _termField(viewModel)),
                      ],
                    )
                  else ...[
                    _typeField(viewModel),
                    const SizedBox(height: 16),
                    _termField(viewModel),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: viewModel.state == ViewState.loading
                        ? null
                        : _submit,
                    icon: const Icon(Icons.search),
                    label: Text(
                      viewModel.state == ViewState.loading
                          ? 'Buscando...'
                          : 'Buscar',
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MealsViewModel>(
      builder: (context, viewModel, _) {
        return Scaffold(
          body: ResponsiveSafeArea(
            backgroundAsset: 'assets/listas_background.jpg',
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  title: Text(
                    viewModel.query?.value ?? 'Buscar receitas',
                    overflow: TextOverflow.ellipsis,
                  ),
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(child: _searchCard(viewModel)),
                ),
                if (!viewModel.hasQuery)
                  const SliverFillRemaining(
                    child: EmptyStateWidget(
                      message: 'Escolha o tipo de busca e informe um termo para encontrar receitas.',
                      foregroundColor: Colors.white,
                    ),
                  )
                else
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
                            'Nenhuma receita encontrada para "${viewModel.query!.value}".',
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
            ),
          ),
        );
      },
    );
  }
}
