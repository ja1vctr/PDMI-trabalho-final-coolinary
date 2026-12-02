import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/meals_query.dart';
import '../models/recent_search.dart';
import '../viewmodels/meals_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'meal_detail_view.dart';
import 'theme/app_theme.dart';
import 'widgets/dictation_button.dart';
import 'widgets/responsive_safe_area.dart';
import 'widgets/state_widgets.dart';
import 'widgets/windowsill_search_bar.dart';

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
  final _termFocus = FocusNode();
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuery;
    final isCategory = initial?.type == MealsQueryType.category;
    _selectedCategory = isCategory ? initial!.value : null;
    _termController = TextEditingController(
      text: isCategory ? '' : initial?.value ?? '',
    );
  }

  @override
  void dispose() {
    _termController.dispose();
    _termFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final viewModel = context.read<MealsViewModel>();
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final term = viewModel.selectedType == MealsQueryType.category
        ? _selectedCategory!
        : _termController.text;
    await viewModel.search(term);
  }

  void _selectType(MealsQueryType type) {
    _termController.clear();
    setState(() => _selectedCategory = null);
    context.read<MealsViewModel>().selectType(type);
  }

  IconData _iconFor(MealsQueryType type) => switch (type) {
    MealsQueryType.name => Icons.restaurant_menu,
    MealsQueryType.ingredient => Icons.egg_alt_outlined,
    MealsQueryType.category => Icons.category_outlined,
  };

  /// Seletor em pílula: as 3 opções ficam visíveis o tempo todo
  /// (reconhecimento em vez de memorização), sem abrir menu.
  Widget _typeSelector(MealsViewModel viewModel) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showIcons = constraints.maxWidth >= 420;
        return SegmentedButton<MealsQueryType>(
          showSelectedIcon: false,
          segments: [
            for (final type in viewModel.searchTypes)
              ButtonSegment(
                value: type,
                label: Text(viewModel.shortLabelFor(type)),
                icon: showIcons ? Icon(_iconFor(type)) : null,
                tooltip: 'Buscar por ${viewModel.labelFor(type).toLowerCase()}',
              ),
          ],
          selected: {viewModel.selectedType},
          onSelectionChanged: (selection) => _selectType(selection.first),
        );
      },
    );
  }

  Widget _termField(MealsViewModel viewModel) {
    return TextFormField(
      controller: _termController,
      focusNode: _termFocus,
      decoration: InputDecoration(
        labelText: viewModel.labelFor(viewModel.selectedType),
        helperText: viewModel.termHelper,
        prefixIcon: const Icon(Icons.search),
        // "X" para apagar tudo de uma vez (só aparece com texto).
        suffixIcon: ValueListenableBuilder(
          valueListenable: _termController,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: () {
                    _termController.clear();
                    _termFocus.requestFocus();
                  },
                  tooltip: 'Apagar texto',
                  icon: const Icon(Icons.close),
                ),
        ),
      ),
      textInputAction: TextInputAction.search,
      validator: viewModel.validateTerm,
      onFieldSubmitted: (_) => _submit(),
    );
  }

  /// Categoria: lista fechada em vez de campo livre (prevenção de erros).
  Widget _categoryField(MealsViewModel viewModel) {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCategory,
      isExpanded: true,
      borderRadius: BorderRadius.circular(AppRadii.field),
      dropdownColor: Colors.white,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      decoration: InputDecoration(
        labelText: 'Categoria',
        helperText: viewModel.termHelper,
        prefixIcon: const Icon(Icons.category_outlined),
      ),
      items: [
        for (final category in viewModel.categoryOptions)
          DropdownMenuItem(
            value: category,
            child: Text(viewModel.categoryLabel(category)),
          ),
      ],
      validator: (value) => value == null ? 'Escolha uma categoria.' : null,
      onChanged: (value) {
        setState(() => _selectedCategory = value);
        if (value != null) _submit();
      },
    );
  }

  Widget _searchArea(MealsViewModel viewModel) {
    final isCategory = viewModel.selectedType == MealsQueryType.category;
    final loading = viewModel.state == ViewState.loading;

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Encontre sua próxima receita',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _typeSelector(viewModel),
          const SizedBox(height: 4),
          WindowsillSearchBar(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: isCategory
                      ? _categoryField(viewModel)
                      : _termField(viewModel),
                ),
                if (!isCategory)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: DictationButton(
                      controller: _termController,
                      onFinished: _submit,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Tooltip(
                    message: 'Buscar',
                    child: FilledButton(
                      onPressed: loading ? null : _submit,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.all(14),
                        minimumSize: const Size(52, 52),
                      ),
                      child: loading
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                semanticsLabel: 'Buscando',
                              ),
                            )
                          : const Icon(Icons.search, semanticLabel: 'Buscar'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (viewModel.recentSearches.isNotEmpty) ...[
            const SizedBox(height: 12),
            _recentSearches(viewModel),
          ],
        ],
      ),
    );
  }

  /// Buscas anteriores como atalhos: um toque repete, o "x" remove.
  Widget _recentSearches(MealsViewModel viewModel) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Recentes:',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: Colors.white),
        ),
        for (final search in viewModel.recentSearches)
          InputChip(
            avatar: Icon(_iconFor(search.type), size: 18),
            label: Text(viewModel.recentLabel(search)),
            backgroundColor: Colors.white,
            tooltip: 'Buscar "${viewModel.recentLabel(search)}" de novo',
            onPressed: () => _repeat(viewModel, search),
            onDeleted: () => viewModel.removeRecent(search),
            deleteButtonTooltipMessage: 'Remover dos recentes',
          ),
        TextButton(
          onPressed: viewModel.clearRecent,
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          child: const Text('Limpar'),
        ),
      ],
    );
  }

  void _repeat(MealsViewModel viewModel, RecentSearch search) {
    FocusScope.of(context).unfocus();
    setState(() {
      if (search.type == MealsQueryType.category) {
        _selectedCategory = search.term;
        _termController.clear();
      } else {
        _selectedCategory = null;
        _termController.text = search.term;
      }
    });
    viewModel.searchRecent(search);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MealsViewModel>(
      builder: (context, viewModel, _) {
        // Ctrl+K: vai direto para o campo de busca (atalho de quem já usa).
        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyK, control: true): () {
              if (viewModel.selectedType == MealsQueryType.category) {
                _selectType(MealsQueryType.name);
              }
              _termFocus.requestFocus();
            },
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              body: ResponsiveSafeArea(
                backgroundAsset: 'assets/listas_background.jpg',
                child: CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      title: Text(
                        viewModel.queryLabel,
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
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      sliver: SliverToBoxAdapter(child: _searchArea(viewModel)),
                    ),
                    if (!viewModel.hasQuery)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyStateWidget(
                          message:
                              'Escolha como quer buscar e escreva (ou dite) o que '
                              'procura. Pode ser em português!',
                          foregroundColor: Colors.white,
                        ),
                      )
                    else
                      switch (viewModel.state) {
                        ViewState.loading => SliverFillRemaining(
                          hasScrollBody: false,
                          child: LoadingStateWidget(
                            message: viewModel.loadingMessage,
                          ),
                        ),
                        ViewState.error => SliverFillRemaining(
                          hasScrollBody: false,
                          child: ErrorStateWidget(
                            message: viewModel.errorMessage,
                            onRetry: viewModel.loadMeals,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        ViewState.empty => SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyStateWidget(
                            message: viewModel.emptyMessage,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        ViewState.success => SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverList.separated(
                            itemCount: viewModel.meals.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return ResultCount(
                                  count: viewModel.meals.length,
                                  singular: 'receita',
                                  plural: 'receitas',
                                );
                              }
                              final meal = viewModel.meals[index - 1];
                              final name = viewModel.displayName(meal);
                              return Card(
                                margin: EdgeInsets.zero,
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  leading: NetworkThumb(
                                    url: meal.thumbUrl,
                                    semanticLabel: 'Foto do prato $name',
                                  ),
                                  title: Text(
                                    name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right,
                                    color: AppColors.primary,
                                  ),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => MealDetailView(
                                        mealId: meal.id,
                                        mealName: name,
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
            ),
          ),
        );
      },
    );
  }
}
