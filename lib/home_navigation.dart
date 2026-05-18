import 'dart:async';
import 'dart:math';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:muslim_app/view/asmaul_husna_page.dart';
import 'package:muslim_app/view/catatan_ramadhan_page.dart';
import 'package:muslim_app/view/doa_page.dart';
import 'package:muslim_app/view/kiblat_page.dart';
import 'package:muslim_app/view/shalat_page.dart';
import 'package:muslim_app/view/surat_page.dart';
import 'package:muslim_app/view/chat_page.dart';
import 'package:muslim_app/view/tasbih_page.dart';
import 'package:muslim_app/view/catatan_shalat_page.dart';
import 'package:muslim_app/view/catatan_infaq_page.dart';
import 'package:muslim_app/view/detail_ceramah_page.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:muslim_app/viewmodel/shalat_view_model.dart';
import 'package:muslim_app/viewmodel/catatan_ramadhan_view_model.dart';
import 'package:muslim_app/viewmodel/favorite_view_model.dart';
import 'view/user_profile_page.dart';

// 1. Custom Painter untuk efek bintang berkilauan
class TwinklingStarsPainter extends CustomPainter {
  final double time;

  TwinklingStarsPainter({required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 50; i++) {
      double x = (random.nextDouble() * size.width) % size.width;
      double y = (random.nextDouble() * size.height) % size.height;
      double size_ = 1.5 + math.sin(time * 2 + i) * 0.5;
      double opacity = 0.2 + 0.2 * math.sin(time * 3 + i);

      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), size_, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// 2. Custom Painter untuk efek bulan sabit
class CrescentMoonPainter extends CustomPainter {
  final double phase;

  CrescentMoonPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.amber.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width - 80, 80), 60, paint);

    final erasePaint = Paint()
      ..color = Colors.transparent
      ..blendMode = BlendMode.clear;

    canvas.drawCircle(Offset(size.width - 60, 60), 50, erasePaint);

    paint.color = Colors.white.withOpacity(0.1);
    canvas.drawCircle(Offset(size.width - 120, 60), 20, paint);
    canvas.drawCircle(Offset(size.width - 40, 120), 15, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 3. Custom Painter untuk efek pola geometris islami
class IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1B5E20).withOpacity(0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (int i = 0; i < 10; i++) {
      double spacing = size.width / 10;
      canvas.drawLine(
        Offset(i * spacing, 0),
        Offset(i * spacing, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(0, i * spacing),
        Offset(size.width, i * spacing),
        paint,
      );
    }

    paint.strokeWidth = 0.5;
    for (int i = -10; i < 10; i++) {
      canvas.drawLine(
        Offset(i * 50, 0),
        Offset(i * 50 + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 4. Widget untuk efek partikel melayang
class FloatingParticle extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration duration;
  final double delay;

  const FloatingParticle({
    super.key,
    required this.child,
    this.amplitude = 10,
    this.duration = const Duration(seconds: 3),
    this.delay = 0,
  });

  @override
  State<FloatingParticle> createState() => _FloatingParticleState();
}

class _FloatingParticleState extends State<FloatingParticle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this)
      ..repeat(reverse: true);

    _animation = Tween<double>(
      begin: -widget.amplitude,
      end: widget.amplitude,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    Future.delayed(Duration(milliseconds: (widget.delay * 1000).toInt()), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: widget.child,
        );
      },
    );
  }
}

// 5. Widget untuk efek glow
class GlowEffect extends StatelessWidget {
  final Widget child;
  final Color color;
  final double radius;

  const GlowEffect({
    super.key,
    required this.child,
    this.color = Colors.amber,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: radius,
            spreadRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}

// 6. Background utama dengan semua detail
class AnimatedIslamicBackground extends StatefulWidget {
  final Widget child;

  const AnimatedIslamicBackground({super.key, required this.child});

  @override
  State<AnimatedIslamicBackground> createState() =>
      _AnimatedIslamicBackgroundState();
}

class _AnimatedIslamicBackgroundState extends State<AnimatedIslamicBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.5,
          colors: [
            const Color(0xFFE8F5E9).withOpacity(0.8),
            const Color(0xFFC8E6C9).withOpacity(0.6),
            const Color(0xFFA5D6A7).withOpacity(0.4),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          CustomPaint(painter: IslamicPatternPainter(), size: Size.infinite),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: TwinklingStarsPainter(
                  time: _controller.value * 2 * math.pi,
                ),
                size: Size.infinite,
              );
            },
          ),
          CustomPaint(
            painter: CrescentMoonPainter(phase: 0),
            size: Size.infinite,
          ),
          Positioned(
            top: 100,
            left: 50,
            child: FloatingParticle(
              amplitude: 15,
              duration: const Duration(seconds: 4),
              delay: 0,
              child: Icon(
                Icons.star_rounded,
                color: Colors.amber.withOpacity(0.2),
                size: 40,
              ),
            ),
          ),
          Positioned(
            bottom: 200,
            right: 70,
            child: FloatingParticle(
              amplitude: 20,
              duration: const Duration(seconds: 5),
              delay: 1,
              child: Icon(
                Icons.nightlight_round_rounded,
                color: Colors.green.withOpacity(0.15),
                size: 60,
              ),
            ),
          ),
          Positioned(
            top: 300,
            right: 120,
            child: FloatingParticle(
              amplitude: 10,
              duration: const Duration(seconds: 3),
              delay: 2,
              child: Icon(
                Icons.circle,
                color: Colors.amber.withOpacity(0.1),
                size: 20,
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: -50,
            child: GlowEffect(
              color: Colors.amber.shade300,
              radius: 80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Colors.amber.withOpacity(0.1), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: GlowEffect(
              color: Colors.green.shade300,
              radius: 80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Colors.green.withOpacity(0.1), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

// Custom Page Route dengan efek slide
class SlidePageRoute extends PageRouteBuilder {
  final Widget page;
  SlidePageRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          return SlideTransition(position: offsetAnimation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      );
}

class BottomSlidePageRoute extends PageRouteBuilder {
  final Widget page;
  BottomSlidePageRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          return SlideTransition(position: offsetAnimation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      );
}

// ==================== FUNGSI HELPER UNTUK FORMAT TANGGAL ====================
String formatTanggalIndonesia(DateTime date) {
  const months = [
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
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatHariJam(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  final dateOnly = DateTime(date.year, date.month, date.day);

  if (dateOnly == today) {
    return "Hari ini, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
  }
  if (dateOnly == yesterday) {
    return "Kemarin, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
  }
  return '${date.day} ${_getMonthName(date.month)} ${date.year}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

String _getMonthName(int month) {
  const months = [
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
  return months[month - 1];
}

class HomeNavigation extends StatefulWidget {
  const HomeNavigation({super.key});

  @override
  State<HomeNavigation> createState() => _HomeNavigationState();
}

class _HomeNavigationState extends State<HomeNavigation>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // State untuk status ibadah
  List<bool> _todayShalatStatus = [false, false, false, false, false];
  Map<String, dynamic>? _latestCeramah;
  bool _isLoadingShalat = true;
  bool _isLoadingCeramah = true;

  // Prayer times
  DateTime? _nextPrayerTime;
  String _nextPrayerName = '';
  String _nextPrayerRaw = '';

  // Quote of the day
  final List<Map<String, String>> _dailyQuotes = [
    {
      'quote':
          'Barangsiapa menempuh jalan untuk mencari ilmu, Allah akan mudahkan baginya jalan menuju surga.',
      'source': 'HR. Muslim',
    },
    {
      'quote':
          'Sebaik-baik kalian adalah yang belajar Al-Quran dan mengajarkannya.',
      'source': 'HR. Bukhari',
    },
    {
      'quote': 'Senyummu di hadapan saudaramu adalah sedekah.',
      'source': 'HR. Tirmidzi',
    },
    {'quote': 'Sabar adalah cahaya.', 'source': 'HR. Muslim'},
    {'quote': 'Sedekah tidak akan mengurangi harta.', 'source': 'HR. Muslim'},
    {'quote': 'Surga berada di bawah telapak kaki ibu.', 'source': 'HR. Ahmad'},
    {
      'quote': 'Perbanyaklah mengingat pemutus kelezatan, yaitu kematian.',
      'source': 'HR. Tirmidzi',
    },
    {
      'quote':
          'Sebaik-baik manusia adalah yang paling bermanfaat bagi manusia lainnya.',
      'source': 'HR. Ahmad',
    },
    {
      'quote':
          'Allah tidak melihat kepada bentuk rupa dan harta kalian, tetapi Dia melihat kepada hati dan amal kalian.',
      'source': 'HR. Muslim',
    },
    {
      'quote':
          'Doa adalah senjata orang mukmin, tiang agama, dan cahaya langit dan bumi.',
      'source': 'HR. Hakim',
    },
  ];
  late Map<String, String> _selectedQuote;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();

    final random = Random();
    _selectedQuote = _dailyQuotes[random.nextInt(_dailyQuotes.length)];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
    });
  }

  Future<void> _loadAllData() async {
    final shalatVM = context.read<ShalatViewModel>();
    final ramadhanVM = context.read<RamadhanViewModel>();
    final favoriteVM = context.read<FavoriteViewModel>();
    final now = DateTime.now();

    await Future.wait([
      shalatVM.fetchMonthlySchedule(
        cityId: 1206,
        year: now.year,
        month: now.month,
      ),
      ramadhanVM.fetchInfaqCount(),
      ramadhanVM.fetchInfaqHistory(),
      ramadhanVM.fetchCeramahHistory(),
      favoriteVM.loadAllFavorites(),
    ]);

    await _loadRamadanStatus();
    _updateNextPrayer(shalatVM);
  }

  void _updateNextPrayer(ShalatViewModel vm) {
    if (vm.schedules.isEmpty) return;
    final today = _getTodaySchedule(vm.schedules);
    if (today == null) return;
    final nextPrayer = _getNextPrayer(today);
    setState(() {
      _nextPrayerTime = nextPrayer['time'];
      _nextPrayerName = nextPrayer['name'];
      _nextPrayerRaw = nextPrayer['raw'];
    });
  }

  Future<void> _loadRamadanStatus() async {
    final ramadhanVM = context.read<RamadhanViewModel>();

    if (mounted) setState(() => _isLoadingShalat = true);
    final shalatStatus = await ramadhanVM.getTodayShalat();
    if (mounted) {
      setState(() {
        _todayShalatStatus =
            shalatStatus ?? [false, false, false, false, false];
        _isLoadingShalat = false;
      });
    }

    if (mounted) setState(() => _isLoadingCeramah = true);
    await ramadhanVM.fetchCeramahHistory();
    final latest = ramadhanVM.ceramahHistory.isNotEmpty
        ? ramadhanVM.ceramahHistory.first
        : null;
    if (mounted) {
      setState(() {
        _latestCeramah = latest;
        _isLoadingCeramah = false;
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    final shalatVM = context.read<ShalatViewModel>();
    final ramadhanVM = context.read<RamadhanViewModel>();
    final favoriteVM = context.read<FavoriteViewModel>();
    final now = DateTime.now();

    await Future.wait([
      shalatVM.fetchMonthlySchedule(
        cityId: 1206,
        year: now.year,
        month: now.month,
      ),
      ramadhanVM.fetchInfaqCount(),
      ramadhanVM.fetchInfaqHistory(),
      ramadhanVM.fetchCeramahHistory(),
      favoriteVM.loadAllFavorites(),
    ]);

    await _loadRamadanStatus();
    _updateNextPrayer(shalatVM);
    setState(() {
      final random = Random();
      _selectedQuote = _dailyQuotes[random.nextInt(_dailyQuotes.length)];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: _buildSideDrawer(context),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              color: const Color(0xFF1B5E20),
              backgroundColor: Colors.white,
              strokeWidth: 2.5,
              displacement: 10,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            const SizedBox(height: 16),
                            _buildPrayerCard(),
                            const SizedBox(height: 20),
                            _buildDailyQuoteCard(),
                            const SizedBox(height: 20),
                            _buildRamadanCard(),
                            const SizedBox(height: 24),
                            _buildAIChatButton(),
                            const SizedBox(height: 24),
                            _buildRamadanStatusCards(),
                            const SizedBox(height: 24),
                            _buildQuickActions(),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final user = Supabase.instance.client.auth.currentUser;
    final username = user?.userMetadata?['username'] ?? 'Pengguna';
    final avatarUrl = user?.userMetadata?['avatar_url'] ?? "";

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 20,
        right: 20,
        bottom: 16,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B5E20).withOpacity(0.5),
            blurRadius: 30,
            spreadRadius: 5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                icon: const Icon(
                  Icons.menu_rounded,
                  color: Colors.white,
                  size: 24,
                ),
                padding: EdgeInsets.zero,
                splashRadius: 20,
              ),
              Column(
                children: [
                  Text(
                    "Muslim App",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.2,
                      shadows: [
                        Shadow(
                          color: Colors.amber.withOpacity(0.5),
                          blurRadius: 10,
                          offset: Offset(0, 0),
                        ),
                        Shadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(1, 1),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "Halo, $username",
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  SlidePageRoute(page: const UserProfilePage()),
                ),
                borderRadius: BorderRadius.circular(25),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.amber, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white,
                    backgroundImage: avatarUrl.isNotEmpty
                        ? NetworkImage(avatarUrl)
                        : null,
                    child: avatarUrl.isEmpty
                        ? const Icon(
                            Icons.person,
                            color: Color(0xFF1B5E20),
                            size: 20,
                          )
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSideDrawer(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final favoriteVM = context.watch<FavoriteViewModel>();

    final String userName =
        user?.userMetadata?['username'] ??
        user?.userMetadata?['full_name'] ??
        user?.userMetadata?['name'] ??
        user?.email?.split('@').first ??
        'Pengguna';
    final String userEmail = user?.email ?? 'email@example.com';
    final String avatarUrl =
        user?.userMetadata?['avatar_url'] ??
        user?.userMetadata?['picture'] ??
        "";

    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1B5E20),
              const Color(0xFF2E7D32),
              const Color(0xFF43A047),
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(
                userName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              accountEmail: Text(
                userEmail,
                style: const TextStyle(fontSize: 14),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: avatarUrl.isNotEmpty
                    ? NetworkImage(avatarUrl)
                    : null,
                child: avatarUrl.isEmpty
                    ? const Icon(
                        Icons.person,
                        size: 40,
                        color: Color(0xFF1B5E20),
                      )
                    : null,
              ),
              decoration: const BoxDecoration(color: Colors.transparent),
            ),
            _buildDrawerItem(
              Icons.home_rounded,
              'Beranda',
              () => Navigator.pop(context),
            ),
            _buildDrawerItem(Icons.person_rounded, 'Profil Saya', () {
              Navigator.pop(context);
              Navigator.push(
                context,
                SlidePageRoute(page: const UserProfilePage()),
              );
            }),
            _buildDrawerItem(
              Icons.book_rounded,
              'Al-Quran',
              () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  SlidePageRoute(page: const SuratPage()),
                );
              },
              badge: favoriteVM.surahFavorites.length,
            ),
            _buildDrawerItem(Icons.mosque_rounded, 'Jadwal Shalat', () {
              Navigator.pop(context);
              Navigator.push(context, SlidePageRoute(page: const ShalatPage()));
            }),
            _buildDrawerItem(
              Icons.menu_book_rounded,
              'Doa Harian',
              () {
                Navigator.pop(context);
                Navigator.push(context, SlidePageRoute(page: const DoaPage()));
              },
              badge: favoriteVM.doaFavorites.length,
            ),
            _buildDrawerItem(Icons.auto_awesome_rounded, 'AI Muslim Chat', () {
              Navigator.pop(context);
              Navigator.push(context, BottomSlidePageRoute(page: ChatScreen()));
            }),
            const Divider(color: Colors.white54, thickness: 1),
            _buildDrawerItem(
              Icons.star_rounded,
              'Asmaul Husna',
              () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  SlidePageRoute(page: const AsmaulHusnaPage()),
                );
              },
              badge: favoriteVM.asmaulHusnaFavorites.length,
            ),
            _buildDrawerItem(Icons.timer_rounded, 'Tasbih Digital', () {
              Navigator.pop(context);
              Navigator.push(context, SlidePageRoute(page: const TasbihPage()));
            }),
            _buildDrawerItem(Icons.explore_rounded, 'Arah Kiblat', () {
              Navigator.pop(context);
              Navigator.push(context, SlidePageRoute(page: const QiblaView()));
            }),
            const Divider(color: Colors.white54, thickness: 1),
            _buildDrawerItem(Icons.edit_note_rounded, 'Catatan Ramadhan', () {
              Navigator.pop(context);
              Navigator.push(
                context,
                SlidePageRoute(page: const CatatanRamadhanPage()),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    int badge = 0,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: badge > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.white, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    '$badge',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
          : const Icon(Icons.chevron_right, color: Colors.white70),
      onTap: onTap,
      hoverColor: Colors.white.withOpacity(0.1),
      splashColor: Colors.white.withOpacity(0.2),
    );
  }

  // ==================== DAILY QUOTE CARD ====================
  Widget _buildDailyQuoteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B5E20).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.format_quote_rounded,
              color: Colors.amber,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kutipan Hari Ini',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedQuote['quote']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                  softWrap: true,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _selectedQuote['source']!,
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== REDESIGNED PRAYER CARD ====================
  Widget _buildPrayerCard() {
    return GlowEffect(
      color: Colors.green,
      radius: 15,
      child: Builder(
        builder: (context) {
          final vm = context.watch<ShalatViewModel>();

          if (vm.isLoading) {
            return _buildShimmerCard();
          }

          if (vm.error != null || vm.schedules.isEmpty) {
            return _buildErrorRetryCard(vm);
          }

          final today = _getTodaySchedule(vm.schedules);
          if (today == null) return _buildNoScheduleCard();

          return _buildPrayerContent(vm, today);
        },
      ),
    );
  }

  Widget _buildPrayerContent(ShalatViewModel vm, dynamic today) {
    final nextPrayer = _getNextPrayer(today);
    final iconData = _getPrayerIcon(nextPrayer['name']);
    final now = DateTime.now();
    final nextPrayerTime = nextPrayer['time'] as DateTime;

    // Hitung selisih dengan validasi
    Duration diff;
    try {
      diff = nextPrayerTime.difference(now);
      if (diff.isNegative) {
        diff = Duration.zero;
      }
    } catch (e) {
      diff = const Duration(hours: 1);
    }

    final hours = diff.inHours.toString().padLeft(2, '0');
    final minutes = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = diff.inSeconds.remainder(60).toString().padLeft(2, '0');

    return InkWell(
      onTap: () =>
          Navigator.push(context, SlidePageRoute(page: const ShalatPage())),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B5E20).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1.5),
        ),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Colors.amber,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Lokasi Anda',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: Colors.amber,
                        size: 10,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatTanggalIndonesia(now),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Main prayer info
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.amber.withOpacity(0.3),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(iconData, color: Colors.amber, size: 32),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Shalat Berikutnya',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        nextPrayer['name'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        nextPrayer['raw'],
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$hours:$minutes:$seconds',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: 1 - (diff.inSeconds / (24 * 3600)).clamp(0.0, 1.0),
                backgroundColor: Colors.white.withOpacity(0.15),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 16),

            // All prayer times
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPrayerTimeItem(
                  'Subuh',
                  today.subuh,
                  nextPrayer['name'] == 'Subuh',
                ),
                _buildPrayerTimeItem(
                  'Dzuhur',
                  today.dzuhur,
                  nextPrayer['name'] == 'Dzuhur',
                ),
                _buildPrayerTimeItem(
                  'Ashar',
                  today.ashar,
                  nextPrayer['name'] == 'Ashar',
                ),
                _buildPrayerTimeItem(
                  'Maghrib',
                  today.maghrib,
                  nextPrayer['name'] == 'Maghrib',
                ),
                _buildPrayerTimeItem(
                  'Isya',
                  today.isya,
                  nextPrayer['name'] == 'Isya',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerTimeItem(String name, String time, bool isNext) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: isNext ? Colors.amber.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isNext
            ? Border.all(color: Colors.amber.withOpacity(0.3))
            : null,
      ),
      child: Column(
        children: [
          Text(
            name,
            style: TextStyle(
              color: isNext ? Colors.amber : Colors.white70,
              fontSize: 10,
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            time.substring(0, 5),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRamadanCard() {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        SlidePageRoute(page: const CatatanRamadhanPage()),
      ),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B4513), Color(0xFFB95C1A)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8B4513).withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(color: Colors.amber.withOpacity(0.2), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.edit_note_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Catatan Ramadhan",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    "Catat amalan & raih pahala",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIChatButton() {
    return GlowEffect(
      color: Colors.blue,
      radius: 25,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () =>
              Navigator.push(context, BottomSlidePageRoute(page: ChatScreen())),
          borderRadius: BorderRadius.circular(20),
          splashColor: Colors.blue.withOpacity(0.3),
          highlightColor: Colors.blue.withOpacity(0.2),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF1976D2),
                  Color(0xFF2196F3),
                  Color(0xFF42A5F5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1976D2).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
              border: Border.all(
                color: Colors.amber.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "AI Muslim Assistant",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Tanya apapun tentang Islam",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRamadanStatusCards() {
    final ramadhanVM = context.watch<RamadhanViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Ringkasan Ibadah', const Color(0xFF8B4513)),
        const SizedBox(height: 12),
        _buildShalatStatusCard(ramadhanVM),
        const SizedBox(height: 10),
        _buildInfaqStatusCard(ramadhanVM),
        const SizedBox(height: 10),
        _buildCeramahStatusCard(ramadhanVM),
      ],
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.3), blurRadius: 4),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1B5E20),
          ),
        ),
      ],
    );
  }

  Widget _buildShalatStatusCard(RamadhanViewModel vm) {
    final completedCount = _todayShalatStatus.where((status) => status).length;
    final progress = completedCount / 5;
    final isComplete = completedCount == 5;
    final currentPoints = completedCount * 4;

    return InkWell(
      onTap: () => Navigator.push(
        context,
        SlidePageRoute(page: const CatatanShalatPage()),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFF1B5E20), const Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.mosque_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Shalat Hari Ini',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isComplete
                              ? Colors.green.withOpacity(0.1)
                              : Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$currentPoints/20 poin',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isComplete ? Colors.green : Colors.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        _isLoadingShalat ? '-' : '$completedCount/5',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _isLoadingShalat ? 0 : progress,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isComplete
                                  ? Colors.green
                                  : const Color(0xFFFFB74D),
                            ),
                            minHeight: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isLoadingShalat
                        ? 'Memuat...'
                        : (isComplete
                              ? 'Lengkap ✓ +20 poin'
                              : 'Sisa ${5 - completedCount} shalat (+4 poin/shalat)'),
                    style: TextStyle(
                      fontSize: 12,
                      color: isComplete ? Colors.green : Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Color(0xFF1B5E20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfaqStatusCard(RamadhanViewModel vm) {
    final sudahInfaqHariIni = vm.infaqCount > 0;
    final totalNominal = vm.totalInfaqNominal;

    return InkWell(
      onTap: () => Navigator.push(
        context,
        SlidePageRoute(page: const CatatanInfaqPage()),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFF1B5E20), const Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.volunteer_activism_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Infaq',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatRupiah(totalNominal),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sudahInfaqHariIni
                        ? 'Sudah infaq hari ini (+5 poin)'
                        : 'Belum infaq hari ini',
                    style: TextStyle(
                      fontSize: 12,
                      color: sudahInfaqHariIni
                          ? Colors.green
                          : Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Color(0xFF1B5E20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCeramahStatusCard(RamadhanViewModel vm) {
    return InkWell(
      onTap: () {
        if (_latestCeramah != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailCeramahPage(data: _latestCeramah!),
            ),
          );
        } else {
          Navigator.push(
            context,
            SlidePageRoute(page: const CatatanRamadhanPage()),
          );
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFF1B5E20), const Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.history_edu_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ceramah Terakhir',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (_isLoadingCeramah)
                    const Text(
                      'Memuat...',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    )
                  else if (_latestCeramah != null) ...[
                    Text(
                      _latestCeramah!['penceramah'] ?? 'Tidak diketahui',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B5E20),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatHariJam(
                        DateTime.parse(_latestCeramah!['created_at']),
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'Belum ada catatan ceramah',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Tap untuk mulai mencatat',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Color(0xFF1B5E20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Menu', const Color(0xFF1B5E20)),
        const SizedBox(height: 12),
        _buildQuickActionItem(
          Icons.mosque_rounded,
          "Shalat",
          const Color(0xFF1B5E20),
          const ShalatPage(),
        ),
        _buildQuickActionItem(
          Icons.menu_book_rounded,
          "Doa",
          const Color(0xFF1565C0),
          const DoaPage(),
        ),
        _buildQuickActionItem(
          Icons.book_rounded,
          "Al-Quran",
          const Color(0xFFC2185B),
          const SuratPage(),
        ),
        _buildQuickActionItem(
          Icons.explore_rounded,
          "Kiblat",
          const Color(0xFFFF8F00),
          const QiblaView(),
        ),
        _buildQuickActionItem(
          Icons.star_rounded,
          "Asmaul Husna",
          const Color(0xFF7B1FA2),
          const AsmaulHusnaPage(),
        ),
        _buildQuickActionItem(
          Icons.timer_rounded,
          "Tasbih",
          const Color(0xFF00695C),
          const TasbihPage(),
        ),
      ],
    );
  }

  Widget _buildQuickActionItem(
    IconData icon,
    String label,
    Color color,
    Widget page,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(context, SlidePageRoute(page: page)),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2E3B4E),
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: color.withOpacity(0.5),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper methods
  String _formatRupiah(int nominal) {
    final formatter = NumberFormat("#,###", "id_ID");
    return "Rp ${formatter.format(nominal)}";
  }

  IconData _getPrayerIcon(String? name) {
    switch (name) {
      case 'Subuh':
        return Icons.wb_twilight;
      case 'Dzuhur':
        return Icons.wb_sunny;
      case 'Ashar':
        return Icons.wb_cloudy;
      case 'Maghrib':
        return Icons.nightlight_round;
      case 'Isya':
        return Icons.nights_stay;
      default:
        return Icons.access_time;
    }
  }

  /// Cari jadwal hari ini
  dynamic _getTodaySchedule(List<dynamic> schedules) {
    final now = DateTime.now();
    final todayDateOnly = DateFormat('dd/MM/yyyy').format(now);
    for (var schedule in schedules) {
      if (schedule.tanggal.contains(todayDateOnly)) return schedule;
    }
    return schedules.isNotEmpty ? schedules.first : null;
  }

  /// Cari shalat berikutnya dengan logika yang benar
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
        final dt = _parseTimeSafe(today.tanggal, entry.value);
        final nowWithoutSeconds = DateTime(
          now.year,
          now.month,
          now.day,
          now.hour,
          now.minute,
        );
        final prayerWithoutSeconds = DateTime(
          dt.year,
          dt.month,
          dt.day,
          dt.hour,
          dt.minute,
        );

        if (prayerWithoutSeconds.isAfter(nowWithoutSeconds) ||
            prayerWithoutSeconds.isAtSameMomentAs(nowWithoutSeconds)) {
          return {'name': entry.key, 'time': dt, 'raw': entry.value};
        }
      } catch (e) {
        continue;
      }
    }

    // Ambil Subuh besok
    try {
      final dtSubuh = _parseTimeSafe(today.tanggal, prayers['Subuh']!);
      final tomorrowSubuh = DateTime(
        dtSubuh.year,
        dtSubuh.month,
        dtSubuh.day + 1,
        dtSubuh.hour,
        dtSubuh.minute,
      );
      return {'name': 'Subuh', 'time': tomorrowSubuh, 'raw': prayers['Subuh']};
    } catch (e) {
      return _getFallbackNextPrayer(now);
    }
  }

  /// Fallback jika semua gagal
  Map<String, dynamic> _getFallbackNextPrayer(DateTime now) {
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final fallbackTime = DateTime(
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
      4,
      30,
    );
    return {'name': 'Subuh', 'time': fallbackTime, 'raw': '04:30'};
  }

  /// Parsing tanggal + jam jadi DateTime dengan validasi aman
  DateTime _parseTimeSafe(String tanggal, String jam) {
    try {
      if (tanggal.isEmpty) {
        final now = DateTime.now();
        return DateTime(now.year, now.month, now.day);
      }

      String cleanTanggal = tanggal.contains(',')
          ? tanggal.split(',').last.trim()
          : tanggal.trim();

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

      return DateTime(date.year, date.month, date.day, hour, minute);
    } catch (e) {
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day, 0, 0);
    }
  }

  Widget _buildShimmerCard() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildErrorRetryCard(ShalatViewModel vm) {
    return InkWell(
      onTap: () {
        final now = DateTime.now();
        vm.fetchMonthlySchedule(cityId: 1206, year: now.year, month: now.month);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1B5E20),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Column(
          children: [
            Icon(Icons.refresh_rounded, color: Colors.white, size: 40),
            SizedBox(height: 8),
            Text(
              "Ketuk untuk memuat ulang",
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoScheduleCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B5E20),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Icon(Icons.schedule, color: Colors.white, size: 40),
          SizedBox(height: 8),
          Text(
            "Jadwal tidak tersedia",
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
