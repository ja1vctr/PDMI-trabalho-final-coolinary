import 'package:supabase_flutter/supabase_flutter.dart';

/// Unica camada do CRUD comunitario que conversa com o Supabase.
class CommunityRecipeService {
  static const String _table = 'community_recipes';

  final SupabaseClient _client;

  CommunityRecipeService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<List<Map<String, dynamic>>> fetchRecipes() async {
    final rows = await _client
        .from(_table)
        .select('id, name, category, ingredients, instructions, created_at')
        .order('created_at', ascending: false);
    return rows;
  }

  Future<void> createRecipe(Map<String, dynamic> data) async {
    await _client.from(_table).insert(data);
  }

  Future<void> updateRecipe(String id, Map<String, dynamic> data) async {
    await _client.from(_table).update(data).eq('id', id);
  }

  Future<void> deleteRecipe(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}
