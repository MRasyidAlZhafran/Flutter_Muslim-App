import 'package:flutter/material.dart';
import 'package:muslim_app/viewmodel/catatan_ramadhan_view_model.dart';
import 'package:provider/provider.dart';
import 'dart:async';

class CatatanShalatPage extends StatefulWidget {
  const CatatanShalatPage({super.key});

  @override
  State<CatatanShalatPage> createState() => _CatatanShalatPageState();
}

class _CatatanShalatPageState extends State<CatatanShalatPage> {
  final List<String> _listShalat = [
    "Subuh",
    "Dzuhur",
    "Ashar",
    "Maghrib",
    "Isya",
  ];

  final List<IconData> _shalatIcons = [
    Icons.wb_twilight_rounded,
    Icons.wb_sunny_rounded,
    Icons.cloud_rounded,
    Icons.nightlight_round_rounded,
    Icons.nights_stay_rounded,
  ];

  final List<Color> _shalatColors = [
    const Color(0xFF4FC3F7),
    const Color(0xFFFFB74D),
    const Color(0xFF9575CD),
    const Color(0xFFF06292),
    const Color(0xFF7986CB),
  ];

  late List<bool> _isDone;
  late List<bool> _isLocked;

  bool _showConfetti = false;
  bool _isSaving = false;
  bool _hasSubmitted = false;
  int _completedCount = 0;
  int _points = 0;

  // Konstanta poin
  final int _poinPerShalat = 4;
  final int _poinTotal = 20;

  @override
  void initState() {
    super.initState();
    _isDone = List.filled(5, false);
    _isLocked = List.filled(5, false);
    _hasSubmitted = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTodayData();
    });
  }

  Future<void> _loadTodayData() async {
    try {
      final vm = context.read<RamadhanViewModel>();
      final alreadyRecorded = await vm.isShalatAlreadyRecordedToday();

      if (alreadyRecorded) {
        final todayShalat = await vm.getTodayShalat();
        if (todayShalat != null && mounted) {
          setState(() {
            _isDone = todayShalat.map((value) => value ?? false).toList();
            while (_isDone.length < 5) {
              _isDone.add(false);
            }

            int count = _isDone.where((status) => status).length;
            if (count == 5) {
              _hasSubmitted = true;
            }

            _isLocked = List.generate(5, (index) => _isDone[index]);
          });
          _updateCounters();
        }
      }
    } catch (e) {
      debugPrint("Error loading data: $e");
    }
  }

  void _updateCounters() {
    setState(() {
      _completedCount = _isDone.where((status) => status).length;
      _points = _calculatePoints(_isDone);
    });
  }

  int _calculatePoints(List<bool> checklist) {
    int completedCount = checklist.where((status) => status).length;
    if (completedCount == 0) return 0;
    if (completedCount == 5) return _poinTotal; // 20 poin untuk 5 shalat
    return completedCount * _poinPerShalat; // 4 poin per shalat
  }

  void _showConfettiAnimation() {
    setState(() {
      _showConfetti = true;
    });
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showConfetti = false;
        });
      }
    });
  }

  Future<void> _simpanCatatan() async {
    if (_completedCount == 0) {
      _showFeedback(context, false, 0);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final vm = context.read<RamadhanViewModel>();
      await vm.submitShalat(_isDone);

      setState(() {
        for (int i = 0; i < _isDone.length; i++) {
          if (_isDone[i]) {
            _isLocked[i] = true;
          }
        }

        if (_completedCount == 5) {
          _hasSubmitted = true;
        }
      });

      if (_completedCount == 5) {
        _showConfettiAnimation();
      }

      _showFeedback(context, _completedCount == 5, _points);
    } catch (e) {
      debugPrint("Error saving: $e");
      if (mounted) {
        _showErrorDialog(e.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.red, size: 24),
            SizedBox(width: 8),
            Text(
              "Tidak Bisa Menyimpan",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          error.replaceFirst('Exception: ', ''),
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF1B5E20),
            ),
            child: const Text(
              "Mengerti",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RamadhanViewModel>(
      builder: (context, vm, child) {
        final progress = _completedCount / _listShalat.length;
        final isAllCompleted = _completedCount == _listShalat.length;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: CustomScrollView(
            slivers: [
              // Header dengan gradient hijau (konsisten)
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                expandedHeight: 140,
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF1B5E20),
                          Color(0xFF2E7D32),
                          Color(0xFF43A047),
                        ],
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(35),
                        bottomRight: Radius.circular(35),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x331B5E20),
                          blurRadius: 20,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Row(
                          children: [
                            // Tombol back
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Icon
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.checklist_rtl_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Title
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Catatan Shalat",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "+4 Poin per shalat",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w500,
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
              ),

              // Konten Utama
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Card Progress Shalat
                      _buildProgressCard(progress, isAllCompleted),

                      const SizedBox(height: 20),

                      // Header Daftar Shalat
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B5E20),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "Daftar Shalat",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            "$_completedCount/5",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // List Shalat
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _listShalat.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildShalatItem(index),
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      // Info Messages
                      _buildInfoMessages(),

                      const SizedBox(height: 20),

                      // Tombol Submit
                      _buildSubmitButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressCard(double progress, bool isAllCompleted) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B5E20).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Shalat Hari Ini",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.checklist_rtl_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "$_completedCount/5",
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.emoji_events_rounded,
                      color: Colors.yellow.shade600,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "$_points/$_poinTotal Poin",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              isAllCompleted
                  ? "Shalat Lengkap! +$_poinTotal Poin"
                  : "+${_completedCount * _poinPerShalat} Poin",
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShalatItem(int index) {
    final bool isLocked = _isLocked[index];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: _isDone[index]
              ? _shalatColors[index].withOpacity(0.3)
              : Colors.grey.withOpacity(0.15),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Icon dengan background
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _isDone[index]
                    ? _shalatColors[index].withOpacity(0.15)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _shalatIcons[index],
                color: _isDone[index]
                    ? _shalatColors[index]
                    : Colors.grey.shade400,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),

            // Nama dan status
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _listShalat[index],
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _isDone[index]
                          ? _shalatColors[index]
                          : const Color(0xFF2E3B4E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isDone[index]
                        ? (isLocked
                              ? "Sudah dicatat (+$_poinPerShalat poin)"
                              : "Sudah dikerjakan")
                        : "Belum dikerjakan (+$_poinPerShalat poin)",
                    style: TextStyle(
                      fontSize: 12,
                      color: _isDone[index]
                          ? Colors.green.shade600
                          : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),

            // Poin
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _isDone[index]
                    ? _shalatColors[index].withOpacity(0.1)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _isDone[index] ? "+$_poinPerShalat" : "$_poinPerShalat",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _isDone[index]
                      ? _shalatColors[index]
                      : Colors.grey.shade400,
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Checkbox
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: _isDone[index],
                activeColor: _shalatColors[index],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                side: BorderSide(
                  color: _isDone[index]
                      ? _shalatColors[index]
                      : Colors.grey.shade300,
                  width: 2,
                ),
                onChanged: (isLocked || _hasSubmitted)
                    ? null
                    : (val) {
                        if (val != null) {
                          setState(() {
                            _isDone[index] = val;
                            _updateCounters();
                          });
                        }
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoMessages() {
    if (_hasSubmitted) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Alhamdulillah! Shalat hari ini sudah tercatat semua. Besok bisa mengisi lagi.",
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_completedCount == 5) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.amber.shade200),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: Colors.amber, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Alhamdulillah! Semua shalat sudah dipilih. Klik submit untuk menyimpan.",
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_completedCount > 0) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1B5E20).withOpacity(0.2)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFF1B5E20),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Kamu akan mendapatkan $_points dari $_poinTotal poin",
                style: const TextStyle(
                  color: Color(0xFF1B5E20),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _hasSubmitted
              ? Colors.grey.shade400
              : (_completedCount == 5
                    ? Colors.amber.shade600
                    : const Color(0xFF1B5E20)),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 0,
        ),
        onPressed: (_isSaving || _completedCount == 0 || _hasSubmitted)
            ? null
            : _simpanCatatan,
        child: _isSaving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _hasSubmitted
                        ? Icons.check_circle_rounded
                        : (_completedCount == 5
                              ? Icons.emoji_events_rounded
                              : Icons.save_rounded),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _hasSubmitted
                        ? "SUDAH TERCATAT HARI INI"
                        : (_completedCount == 5
                              ? "SIMPAN & DAPATKAN $_poinTotal POIN"
                              : "SIMPAN CATATAN"),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _showFeedback(BuildContext context, bool isComplete, int points) {
    String title = isComplete ? "Alhamdulillah! 🎉" : "Catatan Disimpan! ✓";
    String message = isComplete
        ? "Shalat 5 waktu lengkap!\nKamu mendapatkan $_poinTotal poin."
        : "Kamu telah mencatat $_completedCount shalat\nMendapatkan $points poin.";

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B5E20).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isComplete
                      ? Icons.emoji_events_rounded
                      : Icons.check_circle_rounded,
                  color: const Color(0xFF1B5E20),
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "OK",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
