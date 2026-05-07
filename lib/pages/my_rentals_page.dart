import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../models/rental_model.dart';
import '../services/auth_service.dart';
import '../services/rental_service.dart';
import '../utils/formatter.dart';
import 'login_page.dart';
import 'payment_page.dart';
import 'rental_detail_page.dart';

class MyRentalsPage extends StatefulWidget {
  const MyRentalsPage({super.key});

  @override
  State<MyRentalsPage> createState() => _MyRentalsPageState();
}

class _MyRentalsPageState extends State<MyRentalsPage>
    with SingleTickerProviderStateMixin {
  List<Rental> _rentals = [];
  bool _loading = true;
  bool _isLoggedIn = false;
  late TabController _tabCtrl;

  final _tabs = ['Semua', 'Bayar', 'Verifikasi', 'Aktif', 'Selesai'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    _checkAndLoad();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkAndLoad() async {
    final loggedIn = await AuthService.isLoggedIn();
    setState(() => _isLoggedIn = loggedIn);
    if (loggedIn) _loadRentals();
  }

  Future<void> _loadRentals() async {
    setState(() => _loading = true);
    final result = await RentalService.getMyRentals();
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() { _rentals = result['rentals']; _loading = false; });
    } else {
      setState(() => _loading = false);
    }
  }

  List<Rental> _filtered(String tab) {
    switch (tab) {
      case 'Bayar': return _rentals.where((r) => r.status == 'pending').toList();
      case 'Verifikasi': return _rentals.where((r) => r.status == 'waiting_payment').toList();
      case 'Aktif': return _rentals.where((r) => r.status == 'confirmed' || r.status == 'ongoing').toList();
      case 'Selesai': return _rentals.where((r) => r.status == 'completed' || r.status == 'cancelled').toList();
      default: return _rentals;
    }
  }

  int _countTab(String tab) => _filtered(tab).length;

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) return _buildLoginPrompt();

    final pendingCount = _countTab('Bayar');
    final waitingCount = _countTab('Verifikasi');

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.urbanist(fontWeight: FontWeight.w800, fontSize: 12),
          unselectedLabelStyle: GoogleFonts.urbanist(fontWeight: FontWeight.w600, fontSize: 12),
          tabs: _tabs.map((t) {
            int? badge;
            if (t == 'Bayar' && pendingCount > 0) badge = pendingCount;
            if (t == 'Verifikasi' && waitingCount > 0) badge = waitingCount;
            return Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t),
                  if (badge != null) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(color: AppTheme.error, borderRadius: BorderRadius.circular(10)),
                      child: Text('$badge', style: GoogleFonts.urbanist(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadRentals,
              color: AppTheme.primary,
              child: TabBarView(
                controller: _tabCtrl,
                children: _tabs.map((tab) {
                  final list = _filtered(tab);
                  if (list.isEmpty) return _buildEmpty(tab);
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _RentalCard(
                      rental: list[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => RentalDetailPage(rentalId: list[i].id)),
                      ).then((_) => _loadRentals()),
                      onPay: list[i].needsPayment
                          ? () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => PaymentPage(rental: list[i])),
                              ).then((_) => _loadRentals())
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ),
    );
  }

  Widget _buildEmpty(String tab) {
    final msgs = {
      'Semua': 'Belum ada pesanan',
      'Bayar': 'Tidak ada pesanan yang perlu dibayar',
      'Verifikasi': 'Tidak ada pesanan yang menunggu verifikasi',
      'Aktif': 'Tidak ada pesanan aktif',
      'Selesai': 'Belum ada pesanan selesai',
    };
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 64, color: AppTheme.textSecondary.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(msgs[tab] ?? 'Tidak ada pesanan',
              style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 72, color: AppTheme.textSecondary.withOpacity(0.3)),
              const SizedBox(height: 20),
              Text('Login Diperlukan', style: GoogleFonts.urbanist(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primary)),
              const SizedBox(height: 10),
              Text('Masuk untuk melihat riwayat pesanan Anda.', textAlign: TextAlign.center, style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
              const SizedBox(height: 28),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage())).then((_) => _checkAndLoad()),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: Text('Masuk', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Rental Card ───────────────────────────────────────────────────────────────
class _RentalCard extends StatelessWidget {
  final Rental rental;
  final VoidCallback onTap;
  final VoidCallback? onPay;

  const _RentalCard({required this.rental, required this.onTap, this.onPay});

  Color get _statusColor {
    switch (rental.status) {
      case 'pending': return AppTheme.warning;
      case 'waiting_payment': return const Color(0xFF6366F1);
      case 'confirmed': return AppTheme.accent;
      case 'ongoing': return AppTheme.success;
      case 'completed': return AppTheme.textSecondary;
      case 'cancelled': return AppTheme.error;
      default: return AppTheme.textSecondary;
    }
  }

  IconData get _statusIcon {
    switch (rental.status) {
      case 'pending': return Icons.payment_outlined;
      case 'waiting_payment': return Icons.hourglass_top_rounded;
      case 'confirmed': return Icons.check_circle_outline;
      case 'ongoing': return Icons.directions_car;
      case 'completed': return Icons.task_alt;
      case 'cancelled': return Icons.cancel_outlined;
      default: return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPending = rental.status == 'pending';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isPending ? AppTheme.warning.withOpacity(0.4) : AppTheme.border,
            width: isPending ? 1.5 : 1,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.directions_car, color: AppTheme.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rental.car?.name ?? 'Mobil #${rental.carId}',
                                style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                            Text(rental.car?.brand ?? '',
                                style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _statusColor.withOpacity(0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_statusIcon, size: 11, color: _statusColor),
                            const SizedBox(width: 4),
                            Text(rental.statusLabel, style: GoogleFonts.urbanist(fontSize: 10, fontWeight: FontWeight.w700, color: _statusColor)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 12, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text('${Formatter.date(rental.startDate)} → ${Formatter.date(rental.endDate)}',
                          style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${rental.totalDays} hari', style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                          Text(Formatter.currency(rental.totalPrice),
                              style: GoogleFonts.urbanist(fontSize: 14, fontWeight: FontWeight.w900, color: AppTheme.accent)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tombol bayar jika pending
            if (onPay != null)
              GestureDetector(
                onTap: onPay,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF4F46E5)]),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.payment_rounded, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Text('Bayar Sekarang', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 11),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
