import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/community_categories.dart';
import '../models/community_recipe.dart';
import '../viewmodels/community_recipe_form_viewmodel.dart';
import 'theme/deco_brasil.dart';
import 'widgets/deco/deco_ornaments.dart';
import 'widgets/dictation_button.dart';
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

  /// Todos os campos aceitam ditado em português pelo microfone.
  InputDecoration _decoration(
    String label,
    TextEditingController controller, {
    String? helperText,
  }) {
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      alignLabelWithHint: true,
      suffixIcon: DictationButton(controller: controller),
    );
  }

  /// Há algo escrito que ainda não foi salvo?
  bool get _isDirty {
    final recipe = widget.recipe;
    return _nameController.text != (recipe?.name ?? '') ||
        _categoryController.text != (recipe?.category ?? '') ||
        _ingredientsController.text != (recipe?.ingredients ?? '') ||
        _instructionsController.text != (recipe?.instructions ?? '');
  }

  /// Saída de emergência sem perder trabalho por engano: pergunta antes de
  /// descartar o que foi escrito.
  Future<void> _leave() async {
    if (!_isDirty) {
      Navigator.pop(context);
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text(
          'O que você escreveu nesta receita ainda não foi salvo e será perdido.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Continuar editando'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Falta preencher alguns campos: veja os avisos em vermelho.',
          ),
        ),
      );
      return;
    }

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
        // Voltar (botão, gesto ou Esc) passa por _leave; Ctrl+S salva.
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !viewModel.saving) _leave();
          },
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(
                LogicalKeyboardKey.keyS,
                control: true,
              ): () {
                if (!viewModel.saving) _save();
              },
            },
            child: Focus(
              autofocus: true,
              child: Scaffold(
                body: ResponsiveSafeArea(
                  child: CustomScrollView(
                    slivers: [
                      SliverAppBar(
                        title: Text(
                          isEditing ? 'Editar receita' : 'Nova receita',
                        ),
                        centerTitle: true,
                        backgroundColor: Colors.transparent,
                        surfaceTintColor: Colors.transparent,
                        elevation: 0,
                        scrolledUnderElevation: 0,
                        pinned: false,
                        floating: false,
                        snap: false,
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverToBoxAdapter(
                          // Mesma caixa do login: papel, filete dourado
                          // duplo e cantos em degrau.
                          child: DecoFrame(
                            color: DecoColors.ouroVelho,
                            fill: const Color(0xFFFCF8F1),
                            shadowColor: Colors.black,
                            padding: EdgeInsets.fromLTRB(
                              MediaQuery.sizeOf(context).width < 480 ? 18 : 28,
                              30,
                              MediaQuery.sizeOf(context).width < 480 ? 18 : 28,
                              24,
                            ),
                            child: Form(
                              key: _formKey,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'CADERNO DA COMUNIDADE',
                                    textAlign: TextAlign.center,
                                    style: DecoFonts.labelStyle(
                                      size: 12,
                                      spacing: 3,
                                      color: DecoColors.terracota,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isEditing
                                        ? 'Atualize a receita'
                                        : 'Compartilhe uma receita',
                                    textAlign: TextAlign.center,
                                    style: DecoFonts.titleStyle(size: 32),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isEditing
                                        ? 'Atualize os dados da receita compartilhada.'
                                        : 'Cadastre uma receita para toda a comunidade.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: DecoColors.tinta,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const DiamondDivider(
                                    color: DecoColors.ouroVelho,
                                  ),
                                  const SizedBox(height: 22),
                                  TextFormField(
                                    controller: _nameController,
                                    enabled: !viewModel.saving,
                                    decoration: _decoration(
                                      'Nome da receita',
                                      _nameController,
                                    ),
                                    maxLength: 80,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) => viewModel
                                        .validateRequired(value, 'o nome'),
                                  ),
                                  const SizedBox(height: 16),
                                  // Lista fechada: a mesma do filtro da
                                  // comunidade, então o filtro sempre encontra.
                                  DropdownButtonFormField<String>(
                                    initialValue:
                                        _categoryController.text.trim().isEmpty
                                        ? null
                                        : _categoryController.text.trim(),
                                    isExpanded: true,
                                    dropdownColor: DecoColors.papel,
                                    menuMaxHeight: 360,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Categoria',
                                      prefixIcon: Icon(Icons.category_outlined),
                                    ),
                                    items: [
                                      for (final option
                                          in CommunityCategories.optionsIncluding(
                                            _categoryController.text,
                                          ))
                                        DropdownMenuItem(
                                          value: option,
                                          child: Text(option),
                                        ),
                                    ],
                                    onChanged: viewModel.saving
                                        ? null
                                        : (value) => _categoryController.text =
                                              value ?? '',
                                    validator: (value) =>
                                        value == null || value.isEmpty
                                        ? 'Escolha uma categoria.'
                                        : null,
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _ingredientsController,
                                    enabled: !viewModel.saving,
                                    decoration: _decoration(
                                      'Ingredientes',
                                      _ingredientsController,
                                      helperText: 'Um por linha. Toque no microfone para ditar.',
                                    ),
                                    maxLines: 5,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    validator: (value) =>
                                        viewModel.validateRequired(
                                          value,
                                          'os ingredientes',
                                        ),
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _instructionsController,
                                    enabled: !viewModel.saving,
                                    decoration: _decoration(
                                      'Modo de preparo',
                                      _instructionsController,
                                    ),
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
                                  // Ações centralizadas na caixa, como no
                                  // login: a principal (verde) por último.
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 12,
                                    runSpacing: 8,
                                    children: [
                                      OutlinedButton(
                                        onPressed: viewModel.saving
                                            ? null
                                            : _leave,
                                        child: const Text('Cancelar'),
                                      ),
                                      FilledButton.icon(
                                        onPressed: viewModel.saving
                                            ? null
                                            : _save,
                                        icon: const Icon(Icons.save_outlined),
                                        label: Text(
                                          viewModel.saving
                                              ? 'Salvando...'
                                              : isEditing
                                              ? 'Salvar alterações'
                                              : 'Cadastrar receita',
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (viewModel.errorMessage.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    Semantics(
                                      liveRegion: true,
                                      child: Text(
                                        viewModel.errorMessage,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (viewModel.saving) ...[
                                    const SizedBox(height: 16),
                                    const LinearProgressIndicator(
                                      semanticsLabel: 'Salvando receita',
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
