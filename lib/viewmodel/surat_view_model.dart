import 'package:flutter/foundation.dart';
import '../model/surat_response.dart';
import '../repository/surat_repository.dart';

class SuratViewModel extends ChangeNotifier {
  final SuratRepository _repo;
  SuratViewModel(this._repo);

  bool _isLoading = false;
  String? _error;
  List<Surat> _suratList = [];

  // Fitur favorit
  Set<int> _favoriteIds = {};

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Surat> get suratList => _suratList;
  Set<int> get favoriteIds => _favoriteIds;
  int get favoriteCount => _favoriteIds.length;

  Future<void> fetchSuratList() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getSuratList();
      _suratList = res.data;
    } catch (e) {
      _error = e.toString();
      _suratList = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Method untuk favorit
  bool isFavorite(int suratId) {
    return _favoriteIds.contains(suratId);
  }

  void addFavorite(int suratId) {
    if (!_favoriteIds.contains(suratId)) {
      _favoriteIds.add(suratId);
      notifyListeners();
    }
  }

  void removeFavorite(int suratId) {
    if (_favoriteIds.contains(suratId)) {
      _favoriteIds.remove(suratId);
      notifyListeners();
    }
  }

  void toggleFavorite(int suratId) {
    if (_favoriteIds.contains(suratId)) {
      _favoriteIds.remove(suratId);
    } else {
      _favoriteIds.add(suratId);
    }
    notifyListeners();
  }

  void clearAllFavorites() {
    _favoriteIds.clear();
    notifyListeners();
  }

  // Mendapatkan daftar surat favorit
  List<Surat> getFavoriteSuratList() {
    return _suratList.where((s) => _favoriteIds.contains(s.nomor)).toList();
  }
}
