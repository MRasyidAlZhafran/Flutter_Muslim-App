import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:intl/intl.dart';
import 'package:muslim_app/repository/kiblat_repository.dart';
import 'dart:math' as math;
import 'dart:async';

import 'package:muslim_app/viewmodel/kiblat_view_model.dart';

class QiblaView extends StatefulWidget {
  const QiblaView({Key? key}) : super(key: key);

  @override
  State<QiblaView> createState() => _QiblaViewState();
}

class _QiblaViewState extends State<QiblaView> {
  late final QiblaViewModel _viewModel;
  double _heading = 0.0;
  double _qiblaOffset = 0.0;
  double _targetHeading = 0.0;
  bool _isLoading = false;
  bool _compassAvailable = true;
  StreamSubscription<CompassEvent>? _compassSubscription;
  final _smoothFactor = 0.1;

  @override
  void initState() {
    super.initState();
    _viewModel = QiblaViewModel(apiService: QiblaRepository());
    _checkCompassAvailability();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkCompassAvailability() async {
    try {
      await FlutterCompass.events?.first;
      if (mounted) {
        setState(() => _compassAvailable = true);
        _listenToCompass();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _compassAvailable = false);
      }
    }
  }

  void _listenToCompass() {
    _compassSubscription = FlutterCompass.events?.listen((CompassEvent event) {
      if (mounted && event.heading != null) {
        setState(() {
          _targetHeading = event.heading!;

          double diff = _targetHeading - _heading;

          if (diff > 180) {
            diff -= 360;
          } else if (diff < -180) {
            diff += 360;
          }

          _heading += diff * _smoothFactor;

          _heading = _heading % 360;
          if (_heading < 0) _heading += 360;

          if (_viewModel.qiblaData != null) {
            _qiblaOffset = _heading - _viewModel.qiblaData!.direction;

            while (_qiblaOffset > 180) _qiblaOffset -= 360;
            while (_qiblaOffset < -180) _qiblaOffset += 360;
          }
        });
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        await _viewModel.fetchQiblaDirection(
          position.latitude,
          position.longitude,
        );

        if (mounted && _viewModel.qiblaData != null) {
          setState(() {
            _qiblaOffset = _heading - _viewModel.qiblaData!.direction;
            while (_qiblaOffset > 180) _qiblaOffset -= 360;
            while (_qiblaOffset < -180) _qiblaOffset += 360;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Gagal mendapatkan lokasi: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _getQiblaDirectionText() {
    if (_viewModel.qiblaData == null) return '';
    double degrees = _viewModel.qiblaData!.direction;

    if (degrees >= 337.5 || degrees < 22.5) return 'Utara';
    if (degrees >= 22.5 && degrees < 67.5) return 'Timur Laut';
    if (degrees >= 67.5 && degrees < 112.5) return 'Timur';
    if (degrees >= 112.5 && degrees < 157.5) return 'Tenggara';
    if (degrees >= 157.5 && degrees < 202.5) return 'Selatan';
    if (degrees >= 202.5 && degrees < 247.5) return 'Barat Daya';
    if (degrees >= 247.5 && degrees < 292.5) return 'Barat';
    if (degrees >= 292.5 && degrees < 337.5) return 'Barat Laut';
    return '';
  }

  String _getOffsetDirection() {
    if (_qiblaOffset.abs() < 5) return '✔️ Tepat menghadap Kiblat';
    if (_qiblaOffset > 0) {
      return '← Putar ke kiri ${_qiblaOffset.abs().toStringAsFixed(0)}°';
    } else {
      return '→ Putar ke kanan ${_qiblaOffset.abs().toStringAsFixed(0)}°';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        // LANGSUNG Column, TANPA SafeArea
        children: [
          _buildHeader(),
          Expanded(
            child: AnimatedBuilder(
              animation: _viewModel,
              builder: (context, child) {
                if (_viewModel.isLoading || _isLoading) {
                  return _buildLoadingScreen();
                }

                if (_viewModel.errorMessage != null) {
                  return _buildErrorScreen();
                }

                if (_viewModel.qiblaData != null) {
                  return _buildMainScreen();
                }

                return _buildInitialScreen();
              },
            ),
          ),
        ],
      ),
    );
  }

  // Perbaikan header QiblaView - HAPUS SafeArea dan tambahkan padding manual

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top:
            MediaQuery.of(context).padding.top +
            8, // Menambahkan padding status bar
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tombol back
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
              const SizedBox(width: 48), // Untuk keseimbangan
            ],
          ),
          const SizedBox(height: 12),

          // Judul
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
                "Arah Kiblat",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),

          // Lokasi (jika sudah ada)
          if (_viewModel.qiblaData != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 14,
                    color: Colors.amber.shade300,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_viewModel.qiblaData!.latitude.toStringAsFixed(2)}°, ${_viewModel.qiblaData!.longitude.toStringAsFixed(2)}°',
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
        ],
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF1B5E20)),
          SizedBox(height: 16),
          Text(
            'Mendeteksi lokasi...',
            style: TextStyle(color: Color(0xFF1B5E20), fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 50,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _viewModel.errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 14),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _getCurrentLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFF1B5E20).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                size: 60,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Aktifkan Lokasi',
              style: TextStyle(
                color: Color(0xFF1B5E20),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Aktifkan lokasi untuk mengetahui arah kiblat yang tepat',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
            const SizedBox(height: 35),
            ElevatedButton.icon(
              onPressed: _getCurrentLocation,
              icon: const Icon(Icons.my_location_rounded),
              label: const Text('Aktifkan Lokasi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 35,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainScreen() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Card lokasi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFF1B5E20),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lokasi Anda',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_viewModel.qiblaData!.latitude.toStringAsFixed(4)}°, ${_viewModel.qiblaData!.longitude.toStringAsFixed(4)}°',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _getCurrentLocation,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Kompas
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Lingkaran luar
                  Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                  ),

                  // Arah mata angin
                  const Positioned(
                    top: 45,
                    child: Text('N', style: TextStyle(fontSize: 18)),
                  ),
                  const Positioned(
                    bottom: 45,
                    child: Text('S', style: TextStyle(fontSize: 18)),
                  ),
                  const Positioned(
                    left: 45,
                    child: Text('W', style: TextStyle(fontSize: 18)),
                  ),
                  const Positioned(
                    right: 45,
                    child: Text('E', style: TextStyle(fontSize: 18)),
                  ),

                  // Jarum penanda kiblat (kuning)
                  if (_viewModel.qiblaData != null)
                    Transform.rotate(
                      angle:
                          (_viewModel.qiblaData!.direction - _heading) *
                          math.pi /
                          180,
                      child: Container(
                        width: 220,
                        height: 220,
                        child: CustomPaint(painter: QiblaMarkerPainter()),
                      ),
                    ),

                  // Kabah di tengah
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('🕋', style: TextStyle(fontSize: 25)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Card informasi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Arah Kiblat',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '${_viewModel.qiblaData!.direction.toStringAsFixed(1)}°',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1B5E20),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF1B5E20,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _getQiblaDirectionText(),
                                  style: const TextStyle(
                                    color: Color(0xFF1B5E20),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B5E20).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.explore_rounded,
                          color: Color(0xFF1B5E20),
                          size: 28,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Petunjuk arah
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B5E20).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _qiblaOffset.abs() < 5
                                ? Icons.check_circle_rounded
                                : Icons.navigation_rounded,
                            color: _qiblaOffset.abs() < 5
                                ? Colors.green
                                : const Color(0xFF1B5E20),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Petunjuk Arah',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _getOffsetDirection(),
                                style: TextStyle(
                                  color: _qiblaOffset.abs() < 5
                                      ? Colors.green
                                      : const Color(0xFF1B5E20),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (!_compassAvailable) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.warning_rounded,
                            color: Colors.red,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Kompas tidak tersedia di perangkat ini',
                              style: TextStyle(color: Colors.red, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Petunjuk tambahan
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: const Text(
                "Sejajarkan arah (N) dengan atas ponsel",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Painter untuk penanda kiblat
class QiblaMarkerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..color = Color(0xFF1B5E20)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawLine(center, Offset(center.dx, center.dy - radius + 20), paint);

    canvas.drawCircle(
      Offset(center.dx, center.dy - radius + 20),
      6,
      Paint()..color = Color(0xFF1B5E20),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
