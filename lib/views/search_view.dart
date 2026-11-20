import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meals_query.dart';
import '../viewmodels/search_viewmodel.dart';
import 'meals_view.dart';

/// Tela 3 - Formulário de busca (com validação).
class SearchView extends StatelessWidget {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SearchViewModel(),
      child: const _SearchForm(),
    );
  }
}

class _SearchForm extends StatefulWidget {
  const _SearchForm();

  @override
  State<_SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<_SearchForm> {
  final _formKey = GlobalKey<FormState>();
  final _termController = TextEditingController();

  @override
  void dispose() {
    _termController.dispose();
    super.dispose();
  }

  void _submit(SearchViewModel viewModel) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final query = viewModel.buildQuery(_termController.text);
    // Navegação feita na View.
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MealsView(query: query)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<SearchViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar receita')),
      body: SafeArea(
        // ListView evita overflow quando o teclado abre.
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<MealsQueryType>(
                    decoration: const InputDecoration(
                      labelText: 'Tipo de busca',
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Selecione'),
                    items: viewModel.searchTypes
                        .map((type) => DropdownMenuItem(
                              value: type,
                              child: Text(viewModel.labelFor(type)),
                            ))
                        .toList(),
                    onChanged: viewModel.selectType,
                    validator: viewModel.validateType,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _termController,
                    decoration: const InputDecoration(
                      labelText: 'Termo de busca',
                      helperText:
                          'A API está em inglês. Ex.: chicken, beef, pasta',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                    ),
                    textInputAction: TextInputAction.search,
                    validator: viewModel.validateTerm,
                    onFieldSubmitted: (_) => _submit(viewModel),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => _submit(viewModel),
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
