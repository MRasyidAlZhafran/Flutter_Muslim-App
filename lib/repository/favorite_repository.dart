// lib/repository/favorite_repository.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Ambil semua favorit user berdasarkan tipe
  Future<List<int>> getUserFavorites(String userId, String itemType) async {
    try {
      final response = await _supabase
          .from('user_favorites')
          .select('item_id')
          .eq('user_id', userId)
          .eq('item_type', itemType);

      return response.map<int>((item) => item['item_id'] as int).toList();
    } catch (e) {
      print('Error get favorites: $e');
      return [];
    }
  }

  // Ambil semua favorit (semua tipe)
  Future<Map<String, List<int>>> getAllUserFavorites(String userId) async {
    try {
      final response = await _supabase
          .from('user_favorites')
          .select('item_type, item_id')
          .eq('user_id', userId);

      final Map<String, List<int>> result = {
        'surah': [],
        'doa': [],
        'asmaul_husna': [],
      };

      for (var item in response) {
        final type = item['item_type'] as String;
        final id = item['item_id'] as int;
        result[type]?.add(id);
      }

      return result;
    } catch (e) {
      print('Error get all favorites: $e');
      return {};
    }
  }

  // Tambah favorit
  Future<bool> addFavorite(String userId, String itemType, int itemId) async {
    try {
      await _supabase.from('user_favorites').insert({
        'user_id': userId,
        'item_type': itemType,
        'item_id': itemId,
      });
      return true;
    } catch (e) {
      print('Error add favorite: $e');
      return false;
    }
  }

  // Hapus favorit
  Future<bool> removeFavorite(
    String userId,
    String itemType,
    int itemId,
  ) async {
    try {
      await _supabase
          .from('user_favorites')
          .delete()
          .eq('user_id', userId)
          .eq('item_type', itemType)
          .eq('item_id', itemId);
      return true;
    } catch (e) {
      print('Error remove favorite: $e');
      return false;
    }
  }

  // Cek apakah sudah difavoritkan
  Future<bool> isFavorite(String userId, String itemType, int itemId) async {
    try {
      final response = await _supabase
          .from('user_favorites')
          .select('id')
          .eq('user_id', userId)
          .eq('item_type', itemType)
          .eq('item_id', itemId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      print('Error check favorite: $e');
      return false;
    }
  }
}
