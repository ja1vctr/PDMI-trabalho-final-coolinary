import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/auth_service.dart';
import '../viewmodels/home_preview_viewmodel.dart';
import 'categories_view.dart';
import 'community_recipes_view.dart';
import 'meals_view.dart';
import 'widgets/preview_nav_card.dart';

/// Tela 1 - Início.
class HomeView extends StatelessWidget {
  const HomeView({super.key, required this.usuario, required this.auth});

  final User usuario;
  final AuthService auth;

  String get _primeiroNome {
    final dados = usuario.userMetadata ?? {};
    final nome =
        (dados['full_name'] ??
                dados['name'] ??
                usuario.email?.split('@').first ??
                'usuário')
            .toString();
    return nome.trim().split(' ').first;
  }

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomePreviewViewModel()..load(),
      child: Builder(builder: _buildPage),
    );
  }

  Widget _buildPage(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 480;

    // Atalhos para quem usa teclado: Alt+1, Alt+2 e Alt+3 abrem as seções.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
            _open(context, const CategoriesView()),
        const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
            _open(context, const MealsView()),
        const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
            _open(context, const CommunityRecipesView()),
      },
      child: Focus(autofocus: true, child: _scaffold(context, isCompact)),
    );
  }

  Widget _scaffold(BuildContext context, bool isCompact) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/home_background.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                title: const Text('Receitas'),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                foregroundColor: Colors.white,
                elevation: 0,
                scrolledUnderElevation: 0,
                pinned: false,
                floating: false,
                snap: false,
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: isCompact ? 110 : 180,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Olá, $_primeiroNome!',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                usuario.email ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                // 12 é o mínimo legível; branco puro mantém
                                // o contraste sobre a foto escurecida.
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isCompact)
                          IconButton(
                            onPressed: auth.sair,
                            tooltip: 'Sair da conta',
                            icon: const Icon(Icons.logout),
                          )
                        else
                          TextButton.icon(
                            onPressed: auth.sair,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.logout),
                            label: const Text('Sair da conta'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              SliverLayoutBuilder(
                builder: (context, constraints) {
                  return SliverToBoxAdapter(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.remainingPaintExtent,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Logo decorativo: o leitor de tela pula.
                                ExcludeSemantics(
                                  child: Center(
                                    child: Container(
                                      width: 112,
                                      height: 112,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.orange,
                                            Colors.deepOrange,
                                          ],
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.black38,
                                            blurRadius: 20,
                                            offset: Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.restaurant_menu,
                                        size: 56,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'Descubra novos sabores.',
                                  semanticsLabel:
                                      'Coolinary. Descubra novos sabores.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        height: 1.2,
                                        shadows: const [
                                          Shadow(
                                            color: Colors.black54,
                                            blurRadius: 8,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Explore receitas incríveis e transforme cada refeição em um momento especial.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                        height: 1.5,
                                      ),
                                ),
                                const SizedBox(height: 32),
                                // Fotos dos pratos aparecem dentro dos
                                // botões ao passar o mouse / focar.
                                Consumer<HomePreviewViewModel>(
                                  builder: (context, previews, _) => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      PreviewNavCard(
                                        icon: Icons.soup_kitchen,
                                        title: 'Categorias',
                                        subtitle: 'Ver receitas por categoria',
                                        images: previews.categoryImages,
                                        onTap: () => _open(
                                          context,
                                          const CategoriesView(),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      PreviewNavCard(
                                        icon: Icons.search,
                                        title: 'Buscar receita',
                                        subtitle:
                                            'Buscar por nome ou ingrediente',
                                        images: previews.searchImages,
                                        onTap: () =>
                                            _open(context, const MealsView()),
                                      ),
                                      const SizedBox(height: 14),
                                      PreviewNavCard(
                                        icon: Icons.people_alt_outlined,
                                        title: 'Receitas da comunidade',
                                        subtitle: 'Criar e editar receitas compartilhadas',
                                        images: previews.communityImages,
                                        onTap: () => _open(
                                          context,
                                          const CommunityRecipesView(),
                                        ),
                                      ),
                                    ],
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
