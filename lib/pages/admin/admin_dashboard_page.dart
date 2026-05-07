import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme.dart';
import '../../models/rental_model.dart';
import '../../services/rental_service.dart';
import '../../utils/formatter.dart';
import 'admin_cars_page.dart';
import 'admin_rentals_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  DashboardStats? _stats;
  bool _loading = true;
  String? _error;
  int _touchedBarIndex = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    final result = await RentalService.getDashboardStats();
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() { _stats = result['stats']; _loading = false; });
    } else {
      setState(() { _error = result['message']; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppTheme.primary,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            if (_loading)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              SliverFillRemaining(child: _buildError())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildStatsGrid(),
                    const SizedBox(height: 20),
                    _buildRevenueCard(),
                    const SizedBox(height: 24),
                    _buildTopCarsChart(),
                    const SizedBox(height: 24),
                    _buildStatusPieChart(),
                    const SizedBox(height: 24),
                    _buildQuickActions(),
                    const SizedBox(height: 20),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      backgroundColor: AppTheme.primary,
      automaticallyImplyLeading: false,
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.warning.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.warning.withOpacity(0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.admin_panel_settings, color: AppTheme.warning, size: 13),
                        const SizedBox(width: 4),
                        Text('Admin Panel', style: GoogleFonts.urbanist(color: AppTheme.warning, fontSize: 11, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Dashboard', style: GoogleFonts.urbanist(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                  Text('Ringkasan performa armada', style: GoogleFonts.urbanist(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    final s = _stats!;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: [
        _statCard('Pengguna', '${s.totalUsers}', Icons.people_outline, AppTheme.accent),
        _statCard('Total Mobil', '${s.totalCars}', Icons.directions_car_outlined, AppTheme.success),
        _statCard('Tersedia', '${s.availableCars}', Icons.check_circle_outline, AppTheme.warning),
        _statCard('Aktif', '${s.activeRentals}', Icons.directions_car, AppTheme.error),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: GoogleFonts.urbanist(fontSize: 26, fontWeight: FontWeight.w900, color: AppTheme.primary)),
              Text(label, style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Pendapatan', style: GoogleFonts.urbanist(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(
                  Formatter.currency(_stats!.totalRevenue),
                  style: GoogleFonts.urbanist(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _miniStat('${_stats!.totalRentals}', 'Transaksi'),
                    const SizedBox(width: 16),
                    _miniStat('${_stats!.pendingRentals}', 'Pending'),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 36),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
        Text(label, style: GoogleFonts.urbanist(color: Colors.white60, fontWeight: FontWeight.w500, fontSize: 11)),
      ],
    );
  }

  // ─── BAR CHART: Top Mobil Tersewa ───────────────────────────────────────────
  Widget _buildTopCarsChart() {
    final topCars = _stats!.topRentedCars;
    if (topCars.isEmpty) {
      return _emptyChart('Belum ada data penyewaan');
    }

    final maxY = topCars.map((c) => c.totalRented.toDouble()).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppTheme.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.bar_chart_rounded, color: AppTheme.accent, size: 20),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mobil Paling Sering Disewa', style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                  Text('Top ${topCars.length} berdasarkan jumlah sewa', style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY + (maxY * 0.3).ceilToDouble(),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppTheme.primary,
                    tooltipRoundedRadius: 10,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final car = topCars[group.x];
                      return BarTooltipItem(
                        '${car.carName}\n',
                        GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                        children: [
                          TextSpan(
                            text: '${car.totalRented}x disewa',
                            style: GoogleFonts.urbanist(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 11),
                          ),
                        ],
                      );
                    },
                  ),
                  touchCallback: (event, response) {
                    setState(() {
                      _touchedBarIndex = response?.spot?.touchedBarGroupIndex ?? -1;
                    });
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i >= topCars.length) return const SizedBox();
                        final name = topCars[i].carName;
                        final short = name.length > 7 ? name.substring(0, 7) : name;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            short,
                            style: GoogleFonts.urbanist(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: i == _touchedBarIndex ? AppTheme.accent : AppTheme.textSecondary,
                            ),
                          ),
                        );
                      },
                      reservedSize: 28,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox();
                        return Text(
                          value.toInt().toString(),
                          style: GoogleFonts.urbanist(fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(color: AppTheme.border, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(topCars.length, (i) {
                  final isTouched = i == _touchedBarIndex;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: topCars[i].totalRented.toDouble(),
                        width: 28,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: isTouched
                              ? [AppTheme.accent, const Color(0xFF60A5FA)]
                              : [AppTheme.primary, const Color(0xFF1E3A5F)],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Legend list
          ...topCars.asMap().entries.map((e) => _topCarLegendRow(e.key + 1, e.value)),
        ],
      ),
    );
  }

  Widget _topCarLegendRow(int rank, TopCar car) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: rank == 1
                  ? const Color(0xFFFBBF24)
                  : rank == 2
                      ? const Color(0xFF94A3B8)
                      : rank == 3
                          ? const Color(0xFFCD7C2F)
                          : AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: GoogleFonts.urbanist(
                  color: rank <= 3 ? Colors.white : AppTheme.textSecondary,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${car.carName} (${car.brand})',
                    style: GoogleFonts.urbanist(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                Text(Formatter.currency(car.totalRevenue),
                    style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${car.totalRented}x',
              style: GoogleFonts.urbanist(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.accent),
            ),
          ),
        ],
      ),
    );
  }

  // ─── PIE CHART: Distribusi Status ───────────────────────────────────────────
  Widget _buildStatusPieChart() {
    final dists = _stats!.rentalStatusDist.where((d) => d.count > 0).toList();
    if (dists.isEmpty) return const SizedBox();

    final total = dists.fold<int>(0, (sum, d) => sum + d.count);
    final colors = [AppTheme.warning, AppTheme.accent, AppTheme.success, AppTheme.textSecondary, AppTheme.error];
    final labels = {'pending': 'Menunggu', 'confirmed': 'Dikonfirmasi', 'ongoing': 'Berlangsung', 'completed': 'Selesai', 'cancelled': 'Dibatalkan'};

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppTheme.success.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.pie_chart_outline_rounded, color: AppTheme.success, size: 20),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Distribusi Status Pesanan', style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                  Text('Total $total transaksi', style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                height: 160,
                width: 160,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 40,
                    sections: dists.asMap().entries.map((e) {
                      final color = colors[e.key % colors.length];
                      final pct = (e.value.count / total * 100).toStringAsFixed(0);
                      return PieChartSectionData(
                        color: color,
                        value: e.value.count.toDouble(),
                        title: '$pct%',
                        radius: 50,
                        titleStyle: GoogleFonts.urbanist(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: dists.asMap().entries.map((e) {
                    final color = colors[e.key % colors.length];
                    final label = labels[e.value.status] ?? e.value.status;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
                          const SizedBox(width: 8),
                          Expanded(child: Text(label, style: GoogleFonts.urbanist(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primary))),
                          Text('${e.value.count}', style: GoogleFonts.urbanist(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Kelola', style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primary)),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _actionCard(
                'Kelola Mobil',
                'Tambah, edit, hapus armada',
                Icons.directions_car_rounded,
                AppTheme.accent,
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminCarsPage())).then((_) => _load()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _actionCard(
                'Kelola Pesanan',
                'Update status pesanan',
                Icons.receipt_long_rounded,
                AppTheme.success,
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminRentalsPage())).then((_) => _load()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(title, style: GoogleFonts.urbanist(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primary)),
            const SizedBox(height: 4),
            Text(subtitle, style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _emptyChart(String msg) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Center(
        child: Text(msg, style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_error!, style: GoogleFonts.urbanist(color: AppTheme.error)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _load, child: const Text('Coba Lagi')),
        ],
      ),
    );
  }
}
