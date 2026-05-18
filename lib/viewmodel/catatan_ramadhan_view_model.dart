import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RamadhanViewModel extends ChangeNotifier {
  final supabase = Supabase.instance.client;

  int _totalPoint = 0;
  int _infaqCount = 0;
  int get totalPoint => _totalPoint;
  int get infaqCount => _infaqCount;
  int _totalInfaqNominal = 0;
  int get totalInfaqNominal => _totalInfaqNominal;

  int _ceramahCount = 0;
  int get ceramahCount => _ceramahCount;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Map<String, dynamic>> _leaderboard = [];
  List<Map<String, dynamic>> get leaderboard => _leaderboard;

  List<Map<String, dynamic>> _infaqHistory = [];
  List<Map<String, dynamic>> get infaqHistory => _infaqHistory;

  List<Map<String, dynamic>> _ceramahHistory = [];
  List<Map<String, dynamic>> get ceramahHistory => _ceramahHistory;

  // Menyimpan history shalat per hari
  Map<String, List<bool>> _shalatHistory = {};
  Map<String, int> _shalatPointsHistory = {};

  // --- FUNGSI AUTH ---

  Future<bool> signUp(String email, String password, String username) async {
    _isLoading = true;
    notifyListeners();
    try {
      await supabase.auth.signUp(
        email: email,
        password: password,
        data: {'username': username},
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await supabase.auth.signInWithPassword(email: email, password: password);
      await fetchTotalInfaqNominal();
      await fetchUserPoint();
      await fetchInfaqCount();
      await fetchInfaqHistory();
      await fetchCeramahHistory();
      await fetchCeramahCount();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // --- FUNGSI POIN & DATABASE ---

  Future<void> fetchUserPoint() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final response = await supabase
          .from('profiles')
          .select('total_point')
          .eq('id', user.id)
          .maybeSingle();

      _totalPoint = response?['total_point'] as int? ?? 0;
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetch point: $e");
      _totalPoint = 0;
      notifyListeners();
    }
  }

  Future<void> submitInfaq(int nominal) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      // CEK APAKAH SUDAH INFAQ HARI INI (1x per hari)
      final today = DateTime.now().toIso8601String().split('T')[0];
      final existingToday = await supabase
          .from('infaq_history')
          .select('id')
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();

      if (existingToday != null) {
        throw Exception('Kamu hanya bisa infaq 1x dalam sehari');
      }

      // CEK NOMINAL PER TRANSAKSI (maksimal Rp 100.000)
      if (nominal > 100000) {
        throw Exception('Maksimal infaq Rp 100.000 per hari');
      }

      // Update poin (5 poin per infaq)
      await _updatePointToDatabase(5);

      // Simpan history infaq
      await supabase.from('infaq_history').insert({
        'user_id': user.id,
        'nominal': nominal,
        'points': 5,
        'date': today,
        'created_at': DateTime.now().toIso8601String(),
      });

      // Update total nominal (akumulasi semua infaq)
      _totalInfaqNominal += nominal;

      // Refresh data
      await fetchInfaqHistory();
      await fetchTotalInfaqNominal();

      notifyListeners();
    } catch (e) {
      debugPrint("Error submit infaq: $e");
      rethrow;
    }
  }

  Future<void> fetchInfaqHistory() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final response = await supabase
          .from('infaq_history')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(20);

      _infaqHistory = [];

      for (var item in response) {
        int nominal = 0;
        if (item.containsKey('nominal') && item['nominal'] != null) {
          nominal = item['nominal'] as int;
        }

        int points = 0;
        if (item.containsKey('points') && item['points'] != null) {
          points = item['points'] as int;
        }

        String createdAt = '';
        if (item.containsKey('created_at') && item['created_at'] != null) {
          createdAt = item['created_at'] as String;
        } else if (item.containsKey('date') && item['date'] != null) {
          createdAt = '${item['date']}T00:00:00';
        } else {
          createdAt = DateTime.now().toIso8601String();
        }

        _infaqHistory.add({
          'id': item['id'] ?? 0,
          'user_id': item['user_id'] ?? '',
          'nominal': nominal,
          'points': points,
          'created_at': createdAt,
        });
      }

      await fetchTotalInfaqNominal();
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetch infaq history: $e");
      _infaqHistory = [];
      notifyListeners();
    }
  }

  Future<void> fetchInfaqCount() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final response = await supabase
          .from('infaq_daily_count')
          .select('count')
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();

      if (response != null && response['count'] != null) {
        _infaqCount = response['count'] as int;
      } else {
        final historyToday = await supabase
            .from('infaq_history')
            .select('id')
            .eq('user_id', user.id)
            .eq('date', today);

        _infaqCount = historyToday.length;
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Error fetch infaq count: $e");
      _infaqCount = 0;
      notifyListeners();
    }
  }

  Future<void> _updatePointToDatabase(int additionalPoints) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final currentData = await supabase
          .from('profiles')
          .select('total_point')
          .eq('id', user.id)
          .maybeSingle();

      int currentPoint = 0;
      if (currentData != null && currentData['total_point'] != null) {
        currentPoint = currentData['total_point'] as int;
      }

      int newTotalPoint = currentPoint + additionalPoints;

      await supabase
          .from('profiles')
          .update({'total_point': newTotalPoint})
          .eq('id', user.id);

      _totalPoint = newTotalPoint;
      notifyListeners();
    } catch (e) {
      debugPrint("Gagal update poin: $e");
    }
  }

  Future<void> fetchTotalInfaqNominal() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final response = await supabase
          .from('infaq_history')
          .select('nominal')
          .eq('user_id', user.id);

      int total = 0;
      for (var item in response) {
        total += item['nominal'] as int;
      }

      _totalInfaqNominal = total;
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetch total infaq nominal: $e");
      _totalInfaqNominal = 0;
      notifyListeners();
    }
  }

  Future<void> _saveInfaqCount() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final existingData = await supabase
          .from('infaq_daily_count')
          .select()
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();

      if (existingData != null) {
        await supabase
            .from('infaq_daily_count')
            .update({'count': _infaqCount})
            .eq('user_id', user.id)
            .eq('date', today);
      } else {
        await supabase.from('infaq_daily_count').insert({
          'user_id': user.id,
          'date': today,
          'count': _infaqCount,
        });
      }
    } catch (e) {
      debugPrint("Error save infaq count: $e");
    }
  }

  // --- FUNGSI CERAMAH (5x per hari, 5 poin) ---

  Future<void> fetchCeramahCount() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final response = await supabase
          .from('ceramah_daily_count')
          .select('count')
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();

      if (response != null && response['count'] != null) {
        _ceramahCount = response['count'] as int;
      } else {
        final historyToday = await supabase
            .from('ceramah_history')
            .select('id')
            .eq('user_id', user.id)
            .eq('date', today);

        _ceramahCount = historyToday.length;
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Error fetch ceramah count: $e");
      _ceramahCount = 0;
      notifyListeners();
    }
  }

  Future<bool> submitCeramah(Map<String, dynamic> data) async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      debugPrint("User tidak login");
      return false;
    }

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      // CEK JUMLAH CERAMAH HARI INI (maksimal 5)
      final existingToday = await supabase
          .from('ceramah_history')
          .select('id')
          .eq('user_id', user.id)
          .eq('date', today);

      if (existingToday.length >= 5) {
        throw Exception('Kamu hanya bisa mencatat maksimal 5 ceramah per hari');
      }

      // Update poin (5 poin per ceramah)
      await _updatePointToDatabase(5);

      // Simpan history ceramah
      final now = DateTime.now();

      final Map<String, dynamic> insertData = {
        'user_id': user.id,
        'content': data['content'] ?? '',
        'penceramah': data['penceramah'] ?? '',
        'kategori': data['kategori'] ?? '',
        'char_count': data['char_count'] ?? 0,
        'points': 5,
        'date': today,
        'created_at': now.toIso8601String(),
      };

      if (data['lokasi'] != null) {
        insertData['lokasi'] = data['lokasi'];
      }

      if (data['durasi_menit'] != null) {
        insertData['durasi_menit'] = data['durasi_menit'];
      }

      await supabase.from('ceramah_history').insert(insertData);

      // Update atau insert daily count
      await _saveCeramahCount(existingToday.length + 1);

      // Refresh history
      await fetchCeramahHistory();
      await fetchCeramahCount();

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error submit ceramah: $e");
      rethrow;
    }
  }

  Future<void> _saveCeramahCount(int newCount) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final existingData = await supabase
          .from('ceramah_daily_count')
          .select()
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();

      if (existingData != null) {
        await supabase
            .from('ceramah_daily_count')
            .update({'count': newCount})
            .eq('user_id', user.id)
            .eq('date', today);
      } else {
        await supabase.from('ceramah_daily_count').insert({
          'user_id': user.id,
          'date': today,
          'count': newCount,
        });
      }
    } catch (e) {
      debugPrint("Error save ceramah count: $e");
    }
  }

  Future<void> fetchCeramahHistory() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final response = await supabase
          .from('ceramah_history')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(20);

      _ceramahHistory = List<Map<String, dynamic>>.from(response);
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetch ceramah history: $e");
      _ceramahHistory = [];
      notifyListeners();
    }
  }

  // --- FUNGSI SHALAT ---

  Future<void> submitShalat(List<bool> checklist) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final profileData = await supabase
          .from('profiles')
          .select('total_point')
          .eq('id', user.id)
          .maybeSingle();

      int currentTotalPoint = profileData?['total_point'] as int? ?? 0;

      final existingData = await supabase
          .from('shalat_history')
          .select()
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();

      int newPoints = 0;

      if (existingData != null) {
        List<bool> oldChecklist = [
          existingData['subuh'] ?? false,
          existingData['dzuhur'] ?? false,
          existingData['ashar'] ?? false,
          existingData['maghrib'] ?? false,
          existingData['isya'] ?? false,
        ];

        int oldPoints = _calculatePoints(oldChecklist);
        int newPointsTotal = _calculatePoints(checklist);
        newPoints = newPointsTotal - oldPoints;
      } else {
        newPoints = _calculatePoints(checklist);
      }

      if (newPoints != 0) {
        int newTotalPoint = currentTotalPoint + newPoints;

        await supabase
            .from('profiles')
            .update({'total_point': newTotalPoint})
            .eq('id', user.id);

        _totalPoint = newTotalPoint;
      }

      if (existingData != null) {
        await supabase
            .from('shalat_history')
            .update({
              'subuh': checklist[0],
              'dzuhur': checklist[1],
              'ashar': checklist[2],
              'maghrib': checklist[3],
              'isya': checklist[4],
              'points': _calculatePoints(checklist),
            })
            .eq('user_id', user.id)
            .eq('date', today);
      } else {
        await supabase.from('shalat_history').insert({
          'user_id': user.id,
          'date': today,
          'subuh': checklist[0],
          'dzuhur': checklist[1],
          'ashar': checklist[2],
          'maghrib': checklist[3],
          'isya': checklist[4],
          'points': newPoints,
        });
      }

      _shalatHistory[today] = checklist;
      _shalatPointsHistory[today] = _calculatePoints(checklist);

      notifyListeners();
    } catch (e) {
      debugPrint("Error submit shalat: $e");
      rethrow;
    }
  }

  int _calculatePoints(List<bool> checklist) {
    int completedCount = checklist.where((element) => element).length;
    if (completedCount == 0) return 0;
    if (completedCount == 5) return 20;
    return completedCount * 4;
  }

  Future<bool> isShalatAlreadyRecordedToday() async {
    final user = supabase.auth.currentUser;
    if (user == null) return false;

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      final response = await supabase
          .from('shalat_history')
          .select('date')
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();

      return response != null;
    } catch (e) {
      debugPrint("Error cek shalat hari ini: $e");
      return false;
    }
  }

  int calculateShalatPoints(List<bool> checklist) {
    int completedCount = checklist.where((element) => element).length;
    if (completedCount == 0) return 0;
    int points = completedCount * 4;
    bool isAllCompleted = checklist.every((element) => element);
    if (isAllCompleted) {
      points = 20;
    }
    return points;
  }

  Future<List<bool>?> getTodayShalat() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      final response = await supabase
          .from('shalat_history')
          .select('subuh, dzuhur, ashar, maghrib, isya')
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();

      if (response != null) {
        return [
          response['subuh'] ?? false,
          response['dzuhur'] ?? false,
          response['ashar'] ?? false,
          response['maghrib'] ?? false,
          response['isya'] ?? false,
        ];
      }
      return null;
    } catch (e) {
      debugPrint("Error ambil shalat hari ini: $e");
      return null;
    }
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
    _totalPoint = 0;
    _infaqCount = 0;
    _ceramahCount = 0;
    _infaqHistory = [];
    _ceramahHistory = [];
    _shalatHistory.clear();
    _shalatPointsHistory.clear();
    notifyListeners();
  }
}
