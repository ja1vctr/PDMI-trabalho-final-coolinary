import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/auth_service.dart';
import 'categories_view.dart';
import 'community_recipes_view.dart';
import 'meals_view.dart';
import 'theme/deco_brasil.dart';
import 'widgets/deco/deco_ornaments.dart';
import 'widgets/deco/ladrilho_nav_button.dart';
import 'widgets/deco/museu_holografico.dart';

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
    final saudacao = DecoFonts.labelStyle(
      size: 13,
      spacing: 1.2,
      color: DecoColors.papel,
    );
    return Scaffold(
      backgroundColor: DecoColors.mataEscura,
      body: Stack(
        children: [
          // Museu holográfico: obras brasileiras passando ao fundo.
          const Positioned.fill(child: MuseuHolografico(contentWidth: 560)),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  foregroundColor: DecoColors.ouroClaro,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  automaticallyImplyLeading: false,
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: isCompact ? 130 : 220,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Olá, $_primeiroNome!',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: saudacao.copyWith(
                                    color: DecoColors.ouroClaro,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  usuario.email ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: saudacao.copyWith(
                                    fontSize: 12,
                                    letterSpacing: 0.3,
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
                            Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: OutlinedButton.icon(
                                onPressed: auth.sair,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: DecoColors.ouroClaro,
                                  backgroundColor: DecoColors.mataEscura
                                      .withValues(alpha: 0.6),
                                  side: const BorderSide(
                                    color: DecoColors.ouro,
                                  ),
                                  shape: const RoundedRectangleBorder(),
                                  textStyle: DecoFonts.labelStyle(
                                    size: 12,
                                    spacing: 2,
                                  ),
                                ),
                                icon: const Icon(Icons.logout, size: 18),
                                label: const Text('SAIR DA CONTA'),
                              ),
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
                          padding: EdgeInsets.fromLTRB(
                            isCompact ? 16 : 24,
                            0,
                            isCompact ? 16 : 24,
                            32,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 520),
                              child: _conteudo(context, isCompact),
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
        ],
      ),
    );
  }

  Widget _conteudo(BuildContext context, bool isCompact) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: DecoEmblem(width: isCompact ? 170 : 210)),
        const SizedBox(height: 14),
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: DecoLogotype(
              size: isCompact ? 38 : 48,
              color: DecoColors.ouroClaro,
            ),
          ),
        ),
        const SizedBox(height: 14),
        // A Column estica os filhos: sem o Center, a linha encolhida
        // do divisor ficaria encostada à esquerda.
        Center(
          child: DiamondDivider(
            label: 'MUSEU DOS SABORES DO BRASIL',
            lineLength: isCompact ? 10 : 44,
            style: DecoFonts.labelStyle(
              size: isCompact ? 10 : 12,
              spacing: isCompact ? 1.4 : 3,
              color: DecoColors.ouroClaro,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Descubra novos sabores.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: DecoFonts.display,
            fontSize: isCompact ? 28 : 34,
            height: 1.15,
            color: DecoColors.papel,
            shadows: const [Shadow(color: Colors.black87, blurRadius: 12)],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Explore receitas incríveis e transforme cada refeição '
          'em um momento especial.',
          textAlign: TextAlign.center,
          style: DecoFonts.labelStyle(
            size: 15,
            weight: 400,
            spacing: 0.3,
            color: DecoColors.creme,
          ).copyWith(height: 1.5),
        ),
        const SizedBox(height: 30),
        LadrilhoNavButton(
          icon: Icons.soup_kitchen,
          title: 'Categorias',
          subtitle: 'Ver receitas por categoria',
          shortcut: 'Alt+1',
          onTap: () => _open(context, const CategoriesView()),
        ),
        const SizedBox(height: 16),
        LadrilhoNavButton(
          icon: Icons.search,
          title: 'Buscar receita',
          subtitle: 'Buscar por nome ou ingrediente',
          shortcut: 'Alt+2',
          onTap: () => _open(context, const MealsView()),
        ),
        const SizedBox(height: 16),
        LadrilhoNavButton(
          icon: Icons.people_alt_outlined,
          title: 'Receitas da comunidade',
          subtitle: 'Criar e editar receitas compartilhadas',
          shortcut: 'Alt+3',
          onTap: () => _open(context, const CommunityRecipesView()),
        ),
        const SizedBox(height: 26),
        // A Column estica os filhos: sem o Center, a linha encolhida
        // do divisor ficaria encostada à esquerda.
        Center(
          child: DiamondDivider(
            label: 'DO BRASIL PARA A SUA MESA',
            lineLength: isCompact ? 18 : 40,
            style: DecoFonts.labelStyle(
              size: 10.5,
              spacing: isCompact ? 2.2 : 3,
              color: DecoColors.ouro,
            ),
          ),
        ),
      ],
    );
  }
}
