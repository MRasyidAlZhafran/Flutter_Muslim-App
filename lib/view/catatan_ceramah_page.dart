import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodel/catatan_ramadhan_view_model.dart';
import 'detail_ceramah_page.dart';

class CatatanCeramahPage extends StatefulWidget {
  const CatatanCeramahPage({super.key});

  @override
  State<CatatanCeramahPage> createState() => _CatatanCeramahPageState();
}

class _CatatanCeramahPageState extends State<CatatanCeramahPage> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _penceramahController = TextEditingController();
  final TextEditingController _lokasiController = TextEditingController();
  final TextEditingController _menitController = TextEditingController();

  bool _isLoading = false;
  int _charCount = 0;
  String? _selectedKategori;
  List<Map<String, dynamic>> _historyCeramah = [];
  int _todayCeramahCount = 0;

  final List<String> _kategoriList = [
    'Sanlat di Sekolah',
    'Kuliah Subuh',
    'Kajian Maghrib',
    'Belajar Mandiri',
    'Tausiyah',
    'Ceramah Jumat',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _controller.addListener(_updateCharCount);
  }

  @override
  void dispose() {
    _controller.removeListener(_updateCharCount);
    _controller.dispose();
    _penceramahController.dispose();
    _lokasiController.dispose();
    _menitController.dispose();
    super.dispose();
  }

  void _updateCharCount() {
    setState(() {
      _charCount = _controller.text.length;
    });
  }

  Future<void> _loadData() async {
    await _loadHistoryCeramah();
    await _loadTodayCount();
  }

  Future<void> _loadHistoryCeramah() async {
    final vm = context.read<RamadhanViewModel>();
    await vm.fetchCeramahHistory();
    if (mounted) {
      setState(() {
        _historyCeramah = vm.ceramahHistory;
      });
    }
  }

  Future<void> _loadTodayCount() async {
    final vm = context.read<RamadhanViewModel>();
    await vm.fetchCeramahCount();
    if (mounted) {
      setState(() {
        _todayCeramahCount = vm.ceramahCount;
      });
    }
  }

  Future<void> _submitCeramah() async {
    if (_charCount < 100) {
      _showErrorSnackbar("Minimal 100 karakter! ($_charCount/100)");
      return;
    }

    if (_penceramahController.text.isEmpty) {
      _showErrorSnackbar("Nama penceramah harus diisi");
      return;
    }

    if (_selectedKategori == null) {
      _showErrorSnackbar("Pilih kategori ceramah");
      return;
    }

    // CEK BATAS 5 KALI PER HARI
    if (_todayCeramahCount >= 5) {
      _showErrorSnackbar("Kamu sudah mencapai batas 5 ceramah hari ini");
      return;
    }

    int? menit;
    if (_menitController.text.isNotEmpty) {
      menit = int.tryParse(_menitController.text);
      if (menit == null || menit <= 0) {
        _showErrorSnackbar("Durasi menit harus angka positif");
        return;
      }
    }

    setState(() => _isLoading = true);
    final vm = context.read<RamadhanViewModel>();

    try {
      Map<String, dynamic> data = {
        'content': _controller.text,
        'penceramah': _penceramahController.text,
        'kategori': _selectedKategori,
        'char_count': _charCount,
      };

      if (_lokasiController.text.isNotEmpty) {
        data['lokasi'] = _lokasiController.text;
      }

      if (menit != null) {
        data['durasi_menit'] = menit;
      }

      bool sukses = await vm.submitCeramah(data);

      if (mounted && sukses) {
        _showSuccessSnackbar();
        _resetForm();
        await _loadData();
      } else if (mounted && !sukses) {
        _showErrorSnackbar("Gagal menyimpan ceramah");
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackbar(
          "Error: ${e.toString().replaceFirst('Exception: ', '')}",
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    _controller.clear();
    _penceramahController.clear();
    _lokasiController.clear();
    _menitController.clear();
    setState(() {
      _charCount = 0;
      _selectedKategori = null;
    });
  }

  void _showErrorSnackbar(String message) {
    _showSnackbar(message, Colors.red, Icons.error_outline_rounded);
  }

  void _showSuccessSnackbar() {
    _showSnackbar(
      "Ceramah Tercatat! Kamu mendapatkan +5 Poin",
      const Color(0xFF1B5E20),
      Icons.check_circle_rounded,
    );
  }

  void _showSnackbar(String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _formatTanggal(String tanggal) {
    try {
      final date = DateTime.parse(tanggal);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final dateOnly = DateTime(date.year, date.month, date.day);

      if (dateOnly == today) {
        return "Hari ini, ${DateFormat.Hm().format(date)}";
      } else if (dateOnly == yesterday) {
        return "Kemarin, ${DateFormat.Hm().format(date)}";
      } else {
        return DateFormat('dd MMM yyyy, HH:mm', 'id').format(date);
      }
    } catch (e) {
      return tanggal;
    }
  }

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  Widget _buildLabel(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF1B5E20)),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2E3B4E),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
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
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1B5E20).withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history_edu_rounded,
              size: 60,
              color: Color(0xFF1B5E20),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Belum Ada Riwayat Ceramah",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2E3B4E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Ceramah pertama Anda akan muncul di sini",
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: Colors.grey.shade600),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    final content = item['content'] ?? '';
    final penceramah = item['penceramah'] ?? 'Tidak diketahui';
    final kategori = item['kategori'] ?? '-';
    final lokasi = item['lokasi'];
    final durasi = item['durasi_menit'];
    final charCount = item['char_count'] ?? 0;
    final createdAt = item['created_at'] ?? DateTime.now().toIso8601String();

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailCeramahPage(data: item),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
          border: Border.all(color: Colors.grey.withOpacity(0.15), width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.history_edu_rounded,
                      color: Color(0xFF1B5E20),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          penceramah,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatTanggal(createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (durasi != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B5E20).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.timer_rounded,
                            size: 10,
                            color: Color(0xFF1B5E20),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "$durasi menit",
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _truncateText(content, 100),
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildInfoChip(Icons.category_rounded, kategori),
                  if (lokasi != null && lokasi.isNotEmpty)
                    _buildInfoChip(Icons.location_on_rounded, lokasi),
                  _buildInfoChip(
                    Icons.text_fields_rounded,
                    "$charCount karakter",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          // Header dengan gradient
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
                            Icons.history_edu_rounded,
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
                                "Catatan Ceramah",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "+5 Poin per ceramah",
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

          // Konten
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Card Info dengan batas harian
                  _buildDailyLimitCard(),

                  const SizedBox(height: 20),

                  // Form Card
                  _buildFormCard(),

                  const SizedBox(height: 24),

                  // History Header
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
                        "Riwayat Ceramah",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "${_historyCeramah.length} catatan",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // History List
                  _isLoading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(30),
                            child: CircularProgressIndicator(
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                        )
                      : _historyCeramah.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _historyCeramah.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _buildHistoryCard(_historyCeramah[index]);
                          },
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyLimitCard() {
    final sisa = 5 - _todayCeramahCount;
    final progress = _todayCeramahCount / 5;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1B5E20).withOpacity(0.1),
            const Color(0xFF2E7D32).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1B5E20).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.timer_rounded,
                size: 16,
                color: const Color(0xFF1B5E20),
              ),
              const SizedBox(width: 8),
              const Text(
                "Batas Harian",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "$_todayCeramahCount/5 Ceramah",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1B5E20),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: sisa > 0
                      ? Colors.orange.shade50
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: sisa > 0
                        ? Colors.orange.shade200
                        : Colors.green.shade200,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      sisa > 0
                          ? Icons.timer_outlined
                          : Icons.check_circle_rounded,
                      size: 12,
                      color: sisa > 0
                          ? Colors.orange.shade700
                          : Colors.green.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      sisa > 0 ? "Sisa $sisa" : "Penuh",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: sisa > 0
                            ? Colors.orange.shade700
                            : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                sisa > 0 ? const Color(0xFFFFB74D) : Colors.green,
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    final sisa = 5 - _todayCeramahCount;
    final isDisabled = _todayCeramahCount >= 5 || _isLoading;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Tambah Ceramah Baru",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1B5E20),
            ),
          ),
          const SizedBox(height: 20),

          // Nama Penceramah
          _buildLabel("Nama Penceramah", Icons.person_outline_rounded),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: TextField(
              controller: _penceramahController,
              enabled: !isDisabled,
              decoration: InputDecoration(
                hintText: "Contoh: Ustadz Abdul Somad",
                hintStyle: TextStyle(color: Colors.grey.shade500),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Durasi dan Lokasi
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel("Durasi", Icons.timer_outlined),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: TextField(
                        controller: _menitController,
                        enabled: !isDisabled,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "30 (opsional)",
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel("Lokasi", Icons.location_on_outlined),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: TextField(
                        controller: _lokasiController,
                        enabled: !isDisabled,
                        decoration: InputDecoration(
                          hintText: "Masjid (opsional)",
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Kategori
          _buildLabel("Kategori", Icons.category_outlined),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButtonFormField<String>(
              value: _selectedKategori,
              hint: const Text("Pilih kategori"),
              isExpanded: true,
              borderRadius: BorderRadius.circular(12),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
              items: _kategoriList.map((kategori) {
                return DropdownMenuItem(value: kategori, child: Text(kategori));
              }).toList(),
              onChanged: isDisabled
                  ? null
                  : (value) {
                      setState(() {
                        _selectedKategori = value;
                      });
                    },
            ),
          ),

          const SizedBox(height: 20),

          // Isi Ceramah
          _buildLabel("Isi Ceramah", Icons.history_edu_outlined),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _charCount >= 100
                    ? const Color(0xFF1B5E20)
                    : Colors.grey.shade300,
                width: _charCount >= 100 ? 2 : 1.5,
              ),
            ),
            child: TextField(
              controller: _controller,
              maxLines: 5,
              enabled: !isDisabled,
              decoration: InputDecoration(
                hintText: "Tulis isi ceramah...",
                hintStyle: TextStyle(color: Colors.grey.shade500),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(12),
              ),
              // MENGATASI COPY-PASTE
              enableInteractiveSelection: false, // Nonaktifkan seleksi teks
              toolbarOptions: const ToolbarOptions(
                copy: false,
                cut: false,
                paste: false,
                selectAll: false,
              ), // Nonaktifkan toolbar
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8, right: 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _charCount >= 100
                      ? const Color(0xFF1B5E20).withOpacity(0.1)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "$_charCount/100",
                  style: TextStyle(
                    color: _charCount >= 100
                        ? const Color(0xFF1B5E20)
                        : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Info sisa
          if (sisa > 0 && sisa < 5)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: Colors.blue.shade700,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Kamu bisa mencatat $sisa ceramah lagi hari ini",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (_todayCeramahCount >= 5)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Kamu sudah mencapai batas 5 ceramah hari ini",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Tombol Submit
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: !_isLoading && _todayCeramahCount < 5
                  ? _submitCeramah
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.save_rounded, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          _todayCeramahCount >= 5
                              ? "BATAS HARIAN"
                              : "SIMPAN CERAMAH",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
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
}
