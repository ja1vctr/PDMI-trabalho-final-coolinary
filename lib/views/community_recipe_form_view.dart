import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/community_recipe.dart';
import '../viewmodels/community_recipe_form_viewmodel.dart';
import 'widgets/responsive_safe_area.dart';

/// Formulario usado tanto para cadastrar quanto para editar uma receita.
class CommunityRecipeFormView extends StatelessWidget {
  final CommunityRecipe? recipe;

  const CommunityRecipeFormView({super.key, this.recipe});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CommunityRecipeFormViewModel(),
      child: _CommunityRecipeForm(recipe: recipe),
    );
  }
}

class _CommunityRecipeForm extends StatefulWidget {
  final CommunityRecipe? recipe;

  const _CommunityRecipeForm({this.recipe});

  @override
  State<_CommunityRecipeForm> createState() => _CommunityRecipeFormState();
}

class _CommunityRecipeFormState extends State<_CommunityRecipeForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _ingredientsController;
  late final TextEditingController _instructionsController;

  @override
  void initState() {
    super.initState();
    final recipe = widget.recipe;
    _nameController = TextEditingController(text: recipe?.name ?? '');
    _categoryController = TextEditingController(text: recipe?.category ?? '');
    _ingredientsController = TextEditingController(
      text: recipe?.ingredients ?? '',
    );
    _instructionsController = TextEditingController(
      text: recipe?.instructions ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String label, {String? helperText}) {
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.94),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    final viewModel = context.read<CommunityRecipeFormViewModel>();
    final saved = await viewModel.save(
      id: widget.recipe?.id,
      name: _nameController.text,
      category: _categoryController.text,
      ingredients: _ingredientsController.text,
      instructions: _instructionsController.text,
    );

    if (!mounted) return;

    if (saved) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(viewModel.errorMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.recipe != null;

    return Consumer<CommunityRecipeFormViewModel>(
      builder: (context, viewModel, _) {
        return Scaffold(
          body: ResponsiveSafeArea(
            backgroundAsset: 'assets/listas_background.jpg',
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  title: Text(isEditing ? 'Editar receita' : 'Nova receita'),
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
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                isEditing
                                    ? 'Atualize os dados da receita compartilhada.'
                                    : 'Cadastre uma receita para toda a comunidade.',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _nameController,
                                enabled: !viewModel.saving,
                                decoration: _decoration('Nome da receita'),
                                textCapitalization:
                                    TextCapitalization.sentences,
                                textInputAction: TextInputAction.next,
                                validator: (value) =>
                                    viewModel.validateRequired(value, 'o nome'),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _categoryController,
                                enabled: !viewModel.saving,
                                decoration: _decoration('Categoria'),
                                textCapitalization:
                                    TextCapitalization.sentences,
                                textInputAction: TextInputAction.next,
                                validator: (value) => viewModel
                                    .validateRequired(value, 'a categoria'),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _ingredientsController,
                                enabled: !viewModel.saving,
                                decoration: _decoration(
                                  'Ingredientes',
                                  helperText:
                                      'Voce pode informar um por linha.',
                                ),
                                maxLines: 5,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                validator: (value) => viewModel
                                    .validateRequired(value, 'os ingredientes'),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _instructionsController,
                                enabled: !viewModel.saving,
                                decoration: _decoration('Modo de preparo'),
                                maxLines: 7,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                validator: (value) =>
                                    viewModel.validateRequired(
                                      value,
                                      'o modo de preparo',
                                    ),
                              ),
                              const SizedBox(height: 24),
                              FilledButton.icon(
                                onPressed: viewModel.saving ? null : _save,
                                icon: const Icon(Icons.save_outlined),
                                label: Text(
                                  isEditing
                                      ? 'Salvar alteracoes'
                                      : 'Cadastrar receita',
                                ),
                              ),
                              if (viewModel.errorMessage.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                Text(
                                  viewModel.errorMessage,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ],
                              if (viewModel.saving) ...[
                                const SizedBox(height: 16),
                                const LinearProgressIndicator(),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
