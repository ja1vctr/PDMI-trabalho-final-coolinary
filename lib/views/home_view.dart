import 'package:flutter/material.dart';

import 'categories_view.dart';
import 'search_view.dart';

/// Tela 1 - Início.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receitas')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Icon(Icons.restaurant_menu, size: 80),
            const SizedBox(height: 12),
            Text(
              'Encontre receitas por categoria, nome ou ingrediente.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const Icon(Icons.category),
                title: const Text('Categorias'),
                subtitle: const Text('Ver receitas por categoria'),
                trailing: const Icon(Icons.chevron_right),
                // Navegação feita na View.
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CategoriesView()),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.search),
                title: const Text('Buscar receita'),
                subtitle: const Text('Buscar por nome ou ingrediente'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchView()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
