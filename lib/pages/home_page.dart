import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../models/car_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/car_service.dart';
import '../widgets/car_card.dart';
import 'car_detail_page.dart';
import 'admin/admin_cars_page.dart' show CarFormSheet;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Car> _cars = [];
  List<Car> _filteredCars = [];
  bool _loading = true;
  String? _error;
  User? _user;
  String _selectedBrand = 'Semua';
  bool? _filterAvailable;
  final _searchCtrl = TextEditingController();
  List<String> _brands = ['Semua'];

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() { _loading = true; _error = null; });
    _user = await AuthService.getStoredUser();

    final result = await CarService.getCars(limit: 50);
    if (!mounted) return;

    if (result['success'] == true) {
      final cars = result['cars'] as List<Car>;
      final brandSet = <String>{'Semua'};
      for (final c in cars) brandSet.add(c.brand);
      setState(() {
        _cars = cars;
        _brands = brandSet.toList();
        _loading = false;
      });
      _applyFilter();
    } else {
      setState(() { _error = result['message']; _loading = false; });
    }
  }

  Future<void> _deleteCar(Car car) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Mobil', style: GoogleFonts.urbanist(fontWeight: FontWeight.w900)),
        content: Text('Hapus "${car.name}"? Tindakan ini tidak dapat dibatalkan.',
            style: GoogleFonts.urbanist()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Hapus', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final result = await CarService.deleteCar(car.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          result['success'] == true ? 'Mobil berhasil dihapus' : (result['message'] ?? 'Gagal'),
          style: GoogleFonts.urbanist(fontWeight: FontWeight.w700),
        ),
        backgroundColor: result['success'] == true ? AppTheme.success : AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      if (result['success'] == true) _loadData();
    }
  }

  void _applyFilter() {
    final query = _searchCtrl.text.toLowerCase();
    setState(() {
      _filteredCars = _cars.where((c) {
        final matchSearch = query.isEmpty ||
            c.name.toLowerCase().contains(query) ||
            c.brand.toLowerCase().contains(query);
        final matchBrand = _selectedBrand == 'Semua' || c.brand == _selectedBrand;
        final matchAvail = _filterAvailable == null || c.isAvailable == _filterAvailable;
        return matchSearch && matchBrand && matchAvail;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _user?.isAdmin == true;
    return Scaffold(
      backgroundColor: AppTheme.bg,
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => CarFormSheet(onSaved: _loadData),
              ),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: Text('Tambah Mobil', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800)),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.primary,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(child: _buildSearchBar()),
            SliverToBoxAdapter(child: _buildBrandFilter()),
            SliverToBoxAdapter(child: _buildAvailabilityFilter()),
            if (_loading)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              SliverFillRemaining(child: _buildError())
            else if (_filteredCars.isEmpty)
              SliverFillRemaining(child: _buildEmpty())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final car = _filteredCars[i];
                      final isAdmin = _user?.isAdmin == true;
                      return CarCard(
                        car: car,
                        isAdmin: isAdmin,
                        onTap: () {
                          if (isAdmin) {
                            // Admin tap card → buka form edit langsung
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => CarFormSheet(car: car, onSaved: _loadData),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => CarDetailPage(car: car)),
                            ).then((_) => _loadData());
                          }
                        },
                        onEdit: isAdmin
                            ? () => showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => CarFormSheet(car: car, onSaved: _loadData),
                                )
                            : null,
                        onDelete: isAdmin ? () => _deleteCar(car) : null,
                      );
                    },
                    childCount: _filteredCars.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 160,
      floating: false,
      pinned: true,
      backgroundColor: AppTheme.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, ${_user?.name.split(' ').first ?? 'Pengguna'} 👋',
                            style: GoogleFonts.urbanist(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Mau ke mana hari ini?',
                            style: GoogleFonts.urbanist(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            (_user?.name.isNotEmpty == true) ? _user!.name[0].toUpperCase() : 'U',
                            style: GoogleFonts.urbanist(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _statBadge('${_cars.length}', 'Mobil'),
                      const SizedBox(width: 12),
                      _statBadge('${_cars.where((c) => c.isAvailable).length}', 'Tersedia'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statBadge(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(
            value,
            style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.urbanist(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: TextField(
        controller: _searchCtrl,
        style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: 'Cari mobil atau merek...',
          hintStyle: GoogleFonts.urbanist(color: AppTheme.textSecondary),
          prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
                  onPressed: () { _searchCtrl.clear(); _applyFilter(); },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppTheme.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppTheme.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.accent, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandFilter() {
    return SizedBox(
      height: 52,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        itemCount: _brands.length,
        itemBuilder: (_, i) {
          final brand = _brands[i];
          final selected = _selectedBrand == brand;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedBrand = brand);
              _applyFilter();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? AppTheme.primary : AppTheme.border),
              ),
              child: Text(
                brand,
                style: GoogleFonts.urbanist(
                  color: selected ? Colors.white : AppTheme.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvailabilityFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          Text(
            '${_filteredCars.length} mobil ditemukan',
            style: GoogleFonts.urbanist(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          _filterChip('Semua', null),
          const SizedBox(width: 6),
          _filterChip('Tersedia', true),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool? value) {
    final selected = _filterAvailable == value;
    return GestureDetector(
      onTap: () {
        setState(() => _filterAvailable = value);
        _applyFilter();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppTheme.accent : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.accent : AppTheme.border),
        ),
        child: Text(
          label,
          style: GoogleFonts.urbanist(
            color: selected ? Colors.white : AppTheme.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, size: 64, color: AppTheme.textSecondary.withOpacity(0.4)),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat data',
              style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.primary),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: Text('Coba Lagi', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: AppTheme.textSecondary.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text(
            'Tidak ada mobil ditemukan',
            style: GoogleFonts.urbanist(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
