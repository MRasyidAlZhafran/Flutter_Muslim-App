import 'package:flutter/material.dart';
import 'package:muslim_app/repository/surat_repository.dart';
import 'package:muslim_app/view/surat_detail_page.dart';
import 'package:muslim_app/viewmodel/surat_detail_view_model.dart';
import 'package:muslim_app/viewmodel/favorite_view_model.dart';
import 'package:provider/provider.dart';
import '../viewmodel/surat_view_model.dart';

class SuratPage extends StatefulWidget {
  const SuratPage({super.key});

  @override
  State<SuratPage> createState() => _SuratPageState();
}

class _SuratPageState extends State<SuratPage> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late TabController _tabController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SuratViewModel>().fetchSuratList();
      context.read<FavoriteViewModel>().loadAllFavorites();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    final suratVM = context.read<SuratViewModel>();
    final favoriteVM = context.read<FavoriteViewModel>();
    await suratVM.fetchSuratList();
    await favoriteVM.loadAllFavorites();
  }

  List<dynamic> _getFilteredSuratList(List<dynamic> suratList) {
    if (_searchQuery.isEmpty) return suratList;

    return suratList.where((s) {
      final namaLatin = s.namaLatin?.toString().toLowerCase() ?? '';
      final nama = s.nama?.toString().toLowerCase() ?? '';
      final arti = s.arti?.toString().toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();

      return namaLatin.contains(query) ||
          nama.contains(query) ||
          arti.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final suratVM = context.watch<SuratViewModel>();
    final favoriteVM = context.watch<FavoriteViewModel>();

    final allSuratList = suratVM.suratList ?? [];
    final filteredList = _getFilteredSuratList(allSuratList);
    final favoriteList = allSuratList
        .where((s) => favoriteVM.isFavorite('surah', s.nomor))
        .toList();
    final favoriteFilteredList = _getFilteredSuratList(favoriteList);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      resizeToAvoidBottomInset: false, // MATIKAN RESIZE OTOMATIS
      body: Column(
        children: [
          // Header dengan gradient hijau
          _buildHeader(favoriteVM.surahFavorites.length),

          // Konten dengan RefreshIndicator
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              color: const Color(0xFF1B5E20),
              backgroundColor: Colors.white,
              strokeWidth: 2.5,
              displacement: 10,
              child: Builder(
                builder: (context) {
                  if (suratVM.isLoading && suratVM.suratList.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1B5E20),
                      ),
                    );
                  }

                  if (suratVM.error != null && suratVM.suratList.isEmpty) {
                    return _buildErrorState(suratVM);
                  }

                  final displayList = _selectedTabIndex == 0
                      ? filteredList
                      : favoriteFilteredList;

                  if (displayList.isEmpty) {
                    return _buildEmptyState(); // EMPTY STATE TIDAK AKAN TERANGKAT
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    itemCount: displayList.length,
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemBuilder: (context, index) {
                      final surat = displayList[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == displayList.length - 1 ? 0 : 12,
                        ),
                        child: _buildSuratCard(surat, suratVM),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // HEADER DIPISAHKAN MENJADI WIDGET TERPISAH
  Widget _buildHeader(int favoriteCount) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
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
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: _refreshData,
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Judul dan counter favorit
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
                    "Al-Qur'an",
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
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Colors.amber.shade300,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "$favoriteCount",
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
              const SizedBox(height: 20),

              // Tab Bar
              Container(
                height: 45,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    color: Colors.white,
                  ),
                  labelColor: const Color(0xFF1B5E20),
                  unselectedLabelColor: Colors.white,
                  labelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.menu_book_rounded, size: 18),
                          SizedBox(width: 6),
                          Text('Semua Surat'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.star_rounded, size: 18),
                          SizedBox(width: 6),
                          Text('Favorit'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Search bar (hanya di tab Semua Surat)
              if (_selectedTabIndex == 0)
                Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Icon(
                        Icons.search_rounded,
                        color: const Color(0xFF1B5E20).withOpacity(0.7),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: "Cari surat...",
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                          ),
                          style: const TextStyle(
                            color: Color(0xFF1B5E20),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            color: Colors.grey.shade500,
                            size: 22,
                          ),
                          splashRadius: 20,
                        ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ERROR STATE
  Widget _buildErrorState(SuratViewModel suratVM) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: Colors.red.shade400,
                size: 50,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              suratVM.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => suratVM.fetchSuratList(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // EMPTY STATE - TIDAK AKAN TERANGKAT SAAT KEYBOARD MUNCUL
  Widget _buildEmptyState() {
    String message;
    IconData icon;

    if (_selectedTabIndex == 0) {
      if (_searchQuery.isNotEmpty) {
        message = 'Tidak ditemukan surat "$_searchQuery"';
        icon = Icons.search_off_rounded;
      } else {
        message = 'Belum ada data surat';
        icon = Icons.book_outlined;
      }
    } else {
      message = 'Belum ada surat favorit';
      icon = Icons.star_border_rounded;
    }

    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.grey, size: 60),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            if (_searchQuery.isNotEmpty && _selectedTabIndex == 0) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  setState(() {
                    _searchController.clear();
                    _searchQuery = '';
                  });
                },
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF1B5E20),
                ),
                child: const Text('Reset Pencarian'),
              ),
            ],
            if (_selectedTabIndex == 1) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  setState(() {
                    _tabController.animateTo(0);
                  });
                },
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF1B5E20),
                ),
                child: const Text('Lihat Semua Surat'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // WIDGET BUILD SURAT CARD (DENGAN FAVORIT)
  Widget _buildSuratCard(dynamic surat, SuratViewModel suratVM) {
    // Ambil FavoriteViewModel dari context
    final favoriteVM = context.watch<FavoriteViewModel>();
    final isFavorite = favoriteVM.isFavorite('surah', surat.nomor);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiProvider(
                providers: [
                  Provider<SuratRepository>(create: (_) => SuratRepository()),
                  ChangeNotifierProvider<SuratDetailViewModel>(
                    create: (context) =>
                        SuratDetailViewModel(context.read<SuratRepository>()),
                  ),
                ],
                child: SuratDetailPage(
                  nomor: surat.nomor,
                  namaLatin: surat.namaLatin,
                ),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        splashColor: const Color(0xFF1B5E20).withOpacity(0.1),
        highlightColor: const Color(0xFF1B5E20).withOpacity(0.05),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: isFavorite
                  ? Colors.amber.shade200
                  : Colors.white.withOpacity(0.8),
              width: isFavorite ? 1.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nomor surat
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isFavorite
                        ? [Colors.amber.shade700, Colors.amber.shade500]
                        : const [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: isFavorite
                          ? Colors.amber.withOpacity(0.3)
                          : const Color(0xFF1B5E20).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${surat.nomor}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Detail surat
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama Latin
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            surat.namaLatin ?? '',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1B5E20),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    // Nama Arab
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        surat.nama ?? '',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Info
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Jumlah Ayat
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B5E20).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.format_list_numbered_rounded,
                                size: 14,
                                color: const Color(0xFF1B5E20).withOpacity(0.7),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${surat.jumlahAyat} Ayat',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(
                                    0xFF1B5E20,
                                  ).withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Tempat Turun dan Arti
                        Row(
                          children: [
                            // Tempat Turun
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF1B5E20,
                                ).withOpacity(0.05),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    surat.tempatTurun?.toLowerCase() == 'mekkah'
                                        ? Icons.location_city_rounded
                                        : Icons.nights_stay_rounded,
                                    size: 12,
                                    color: const Color(
                                      0xFF1B5E20,
                                    ).withOpacity(0.7),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    surat.tempatTurun ?? '',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(
                                        0xFF1B5E20,
                                      ).withOpacity(0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Arti
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF1B5E20,
                                  ).withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.translate_rounded,
                                      size: 12,
                                      color: const Color(
                                        0xFF1B5E20,
                                      ).withOpacity(0.7),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        surat.arti ?? '',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey.shade600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Tombol favorit
              GestureDetector(
                onTap: () async {
                  await favoriteVM.toggleFavorite('surah', surat.nomor);

                  // Tampilkan snackbar
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isFavorite
                            ? 'Dihapus dari favorit'
                            : 'Ditambahkan ke favorit',
                      ),
                      backgroundColor: isFavorite ? Colors.red : Colors.green,
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isFavorite
                        ? Colors.amber.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                    color: isFavorite
                        ? Colors.amber.shade600
                        : Colors.grey.shade400,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
