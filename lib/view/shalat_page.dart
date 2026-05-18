import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodel/shalat_view_model.dart';

class ShalatPage extends StatefulWidget {
  static const routeName = '/shalat';
  const ShalatPage({super.key});

  @override
  State<ShalatPage> createState() => _ShalatPageState();
}

class _ShalatPageState extends State<ShalatPage> {
  final int cityId = 1206;
  final int year = 2026;
  final int month = DateTime.now().month;

  Timer? _timer;
  String _currentDate = '';

  @override
  void initState() {
    super.initState();
    _updateCurrentDate();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShalatViewModel>().fetchMonthlySchedule(
        cityId: cityId,
        year: year,
        month: month,
      );
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _updateCurrentDate() {
    final now = DateTime.now();
    final days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    _currentDate =
        '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShalatViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1B5E20),
                  Color(0xFF2E7D32),
                  Color(0xFF43A047),
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(35),
                bottomRight: Radius.circular(35),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B5E20).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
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
                        const Spacer(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.amber.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "Jadwal Shalat",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(1, 1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: Colors.amber.shade300,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _currentDate,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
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
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Builder(
                builder: (_) {
                  if (vm.isLoading) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(
                            color: Color(0xFF1B5E20),
                            strokeWidth: 3,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Memuat jadwal shalat...',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (vm.error != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red[400],
                            size: 60,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Gagal memuat data",
                            style: TextStyle(
                              color: Colors.grey[800],
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            vm.error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              context
                                  .read<ShalatViewModel>()
                                  .fetchMonthlySchedule(
                                    cityId: cityId,
                                    year: year,
                                    month: month,
                                  );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B5E20),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 3,
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.refresh, size: 18),
                                SizedBox(width: 8),
                                Text('Coba Lagi'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (vm.schedules.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Colors.grey[400],
                            size: 60,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada jadwal',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final today = _getTodaySchedule(vm.schedules);
                  if (today == null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            color: Colors.grey[400],
                            size: 60,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Jadwal hari ini tidak ditemukan',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final nextPrayer = _getNextPrayer(today);

                  return Column(
                    children: [
                      _nextPrayerHighlightNew(nextPrayer),
                      const SizedBox(height: 25),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1B5E20).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.schedule,
                                color: Color(0xFF1B5E20),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Jadwal Lengkap',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: ListView(
                              padding: const EdgeInsets.all(20),
                              children: [
                                _rowNew(
                                  Icons.wb_twilight,
                                  "Subuh",
                                  today.subuh,
                                  const Color(0xFF2196F3),
                                ),
                                const Divider(height: 25),
                                _rowNew(
                                  Icons.sunny,
                                  "Dzuhur",
                                  today.dzuhur,
                                  const Color(0xFFFF9800),
                                ),
                                const Divider(height: 25),
                                _rowNew(
                                  Icons.cloud,
                                  "Ashar",
                                  today.ashar,
                                  const Color(0xFF9C27B0),
                                ),
                                const Divider(height: 25),
                                _rowNew(
                                  Icons.nightlight_round,
                                  "Maghrib",
                                  today.maghrib,
                                  const Color(0xFFF44336),
                                ),
                                const Divider(height: 25),
                                _rowNew(
                                  Icons.nights_stay,
                                  "Isya",
                                  today.isya,
                                  const Color(0xFF607D8B),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowNew(IconData icon, String label, String value, Color color) {
    final isNext = _isNextPrayer(label);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isNext ? color.withOpacity(0.08) : Colors.transparent,
        border: isNext
            ? Border.all(color: color.withOpacity(0.3), width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 45,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Waktu shalat',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3), width: 1),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isNextPrayer(String prayerName) {
    final vm = context.read<ShalatViewModel>();
    if (vm.schedules.isEmpty) return false;

    final today = _getTodaySchedule(vm.schedules);
    if (today == null) return false;

    final nextPrayer = _getNextPrayer(today);
    return nextPrayer['name'] == prayerName;
  }

  Widget _nextPrayerHighlightNew(Map<String, dynamic> nextPrayer) {
    final now = DateTime.now();
    final prayerTime = nextPrayer['time'] as DateTime;

    Duration diff = prayerTime.difference(now);
    if (diff.isNegative) {
      diff = Duration.zero;
    }

    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final totalSeconds = diff.inSeconds;
    final hours = twoDigits(totalSeconds ~/ 3600);
    final minutes = twoDigits((totalSeconds % 3600) ~/ 60);
    final seconds = twoDigits(totalSeconds % 60);

    Color getCardColor(String prayerName) {
      switch (prayerName) {
        case 'Subuh':
          return const Color(0xFF2196F3);
        case 'Dzuhur':
          return const Color(0xFFFF9800);
        case 'Ashar':
          return const Color(0xFF9C27B0);
        case 'Maghrib':
          return const Color(0xFFF44336);
        case 'Isya':
          return const Color(0xFF607D8B);
        default:
          return const Color(0xFF1B5E20);
      }
    }

    final cardColor = getCardColor(nextPrayer['name']);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cardColor, cardColor.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: cardColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            "MENJELANG ${nextPrayer['name'].toUpperCase()}",
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nextPrayer['raw'],
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Waktu shalat",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SizedBox(height: 5),
                  Text(
                    '$hours:$minutes:$seconds',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    "Tersisa",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          LinearProgressIndicator(
            value: 1 - (diff.inSeconds / (24 * 3600)).clamp(0.0, 1.0),
            backgroundColor: Colors.white.withOpacity(0.2),
            color: Colors.white,
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }

  dynamic _getTodaySchedule(List<dynamic> schedules) {
    final now = DateTime.now();
    final todayDateOnly = DateFormat('dd/MM/yyyy').format(now);

    for (var schedule in schedules) {
      if (schedule.tanggal.contains(todayDateOnly)) {
        return schedule;
      }
    }
    return schedules.isNotEmpty ? schedules.first : null;
  }

  Map<String, dynamic> _getNextPrayer(dynamic today) {
    final now = DateTime.now();

    if (today == null) {
      return _getFallbackNextPrayer(now);
    }

    final prayers = {
      'Subuh': today.subuh ?? '00:00',
      'Dzuhur': today.dzuhur ?? '00:00',
      'Ashar': today.ashar ?? '00:00',
      'Maghrib': today.maghrib ?? '00:00',
      'Isya': today.isya ?? '00:00',
    };

    for (var entry in prayers.entries) {
      try {
        final dt = _parseTime(today.tanggal, entry.value);
        if (dt.isAfter(now)) {
          return {'name': entry.key, 'time': dt, 'raw': entry.value};
        }
      } catch (e) {
        continue;
      }
    }

    try {
      final dtSubuh = _parseTime(today.tanggal, prayers['Subuh']!);
      final tomorrowSubuh = DateTime(
        dtSubuh.year,
        dtSubuh.month,
        dtSubuh.day + 1,
        dtSubuh.hour,
        dtSubuh.minute,
        0,
      );
      return {'name': 'Subuh', 'time': tomorrowSubuh, 'raw': prayers['Subuh']};
    } catch (e) {
      return _getFallbackNextPrayer(now);
    }
  }

  Map<String, dynamic> _getFallbackNextPrayer(DateTime now) {
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final fallbackTime = DateTime(
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
      4,
      30,
      0,
    );
    return {'name': 'Subuh', 'time': fallbackTime, 'raw': '04:30'};
  }

  DateTime _parseTime(String tanggal, String jam) {
    try {
      if (tanggal.isEmpty) {
        final now = DateTime.now();
        return DateTime(now.year, now.month, now.day);
      }

      String cleanTanggal = tanggal;
      if (tanggal.contains(',')) {
        cleanTanggal = tanggal.split(',').last.trim();
      }
      cleanTanggal = cleanTanggal.trim();

      DateTime date;
      try {
        date = DateFormat("dd/MM/yyyy").parse(cleanTanggal);
      } catch (e) {
        final now = DateTime.now();
        date = DateTime(now.year, now.month, now.day);
      }

      if (jam.isEmpty || jam == '--:--' || !jam.contains(':')) {
        return DateTime(date.year, date.month, date.day, 0, 0);
      }

      jam = jam.trim();
      final parts = jam.split(':');

      int hour = int.tryParse(parts[0]) ?? 0;
      int minute = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;

      hour = hour.clamp(0, 23);
      minute = minute.clamp(0, 59);

      return DateTime(date.year, date.month, date.day, hour, minute, 0);
    } catch (e) {
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day, 0, 0);
    }
  }
}
