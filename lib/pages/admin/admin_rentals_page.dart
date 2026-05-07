import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme.dart';
import '../../models/rental_model.dart';
import '../../services/rental_service.dart';
import '../../utils/formatter.dart';

class AdminRentalsPage extends StatefulWidget {
  const AdminRentalsPage({super.key});

  @override
  State<AdminRentalsPage> createState() => _AdminRentalsPageState();
}

class _AdminRentalsPageState extends State<AdminRentalsPage>
    with SingleTickerProviderStateMixin {
  List<Rental> _rentals = [];
  bool _loading = true;
  late TabController _tabCtrl;

  // Tab: tambah waiting_payment
  final _statuses = ['Semua', 'pending', 'waiting_payment', 'confirmed', 'ongoing', 'completed', 'cancelled'];
  final _statusLabels = ['Semua', 'Belum Bayar', 'Verifikasi ⚡', 'Dikonfirmasi', 'Berlangsung', 'Selesai', 'Dibatalkan'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _statuses.length, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final result = await RentalService.getAllRentals();
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() {
        _rentals = result['rentals'];
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  List<Rental> _filtered(String status) {
    if (status == 'Semua') return _rentals;
    return _rentals.where((r) => r.status == status).toList();
  }

  // ── Review: approve / reject ─────────────────────────────────────────────
  Future<void> _reviewRental(Rental rental) async {
    final reasonCtrl = TextEditingController();
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Review Pesanan', style: GoogleFonts.urbanist(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                const SizedBox(height: 4),
                Text('Pesanan #${rental.id}', style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 20),

                // Info pesanan
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    children: [
                      _reviewInfoRow('Penyewa', rental.user?.name ?? 'User #${rental.userId}', Icons.person_outline),
                      const SizedBox(height: 8),
                      _reviewInfoRow('Mobil', rental.car?.name ?? 'Mobil #${rental.carId}', Icons.directions_car_outlined),
                      const SizedBox(height: 8),
                      _reviewInfoRow('Tanggal', '${Formatter.date(rental.startDate)} → ${Formatter.date(rental.endDate)}', Icons.calendar_today_outlined),
                      const SizedBox(height: 8),
                      _reviewInfoRow('Total', Formatter.currency(rental.totalPrice), Icons.payments_outlined),
                      const SizedBox(height: 8),
                      _reviewInfoRow('Pembayaran', rental.paymentMethodLabel, Icons.payment_outlined),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Alasan penolakan (opsional)
                Text('Alasan Penolakan (jika ditolak)', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700, color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 6),
                TextField(
                  controller: reasonCtrl,
                  maxLines: 2,
                  style: GoogleFonts.urbanist(fontWeight: FontWeight.w600, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Contoh: Dokumen tidak lengkap...',
                    hintStyle: GoogleFonts.urbanist(color: AppTheme.textSecondary.withOpacity(0.6)),
                    filled: true,
                    fillColor: AppTheme.bg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.accent, width: 2)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 20),

                // Tombol aksi
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(ctx, {'action': 'reject', 'reason': reasonCtrl.text}),
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppTheme.error.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.error.withOpacity(0.4)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.close_rounded, color: AppTheme.error, size: 18),
                              const SizedBox(width: 6),
                              Text('Tolak', style: GoogleFonts.urbanist(color: AppTheme.error, fontWeight: FontWeight.w800, fontSize: 15)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(ctx, {'action': 'approve'}),
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppTheme.success, Color(0xFF059669)]),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [BoxShadow(color: AppTheme.success.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                              const SizedBox(width: 6),
                              Text('Setujui', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );

    if (result == null) return;

    final action = result['action'] as String;
    final reason = result['reason'] as String?;

    final res = await RentalService.reviewRental(rental.id, action, reason: reason?.isNotEmpty == true ? reason : null);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        res['success'] == true
            ? (action == 'approve' ? '✅ Pesanan berhasil disetujui' : '❌ Pesanan berhasil ditolak')
            : (res['message'] ?? 'Gagal'),
        style: GoogleFonts.urbanist(fontWeight: FontWeight.w700),
      ),
      backgroundColor: res['success'] == true
          ? (action == 'approve' ? AppTheme.success : AppTheme.error)
          : AppTheme.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));

    if (res['success'] == true) _load();
  }

  // ── Update status biasa ──────────────────────────────────────────────────
  Future<void> _updateStatus(Rental rental) async {
    final nextStatuses = _getNextStatuses(rental.status);
    if (nextStatuses.isEmpty) return;

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Update Status', style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primary)),
            const SizedBox(height: 16),
            ...nextStatuses.map((s) => ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: _statusColor(s).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(_statusIcon(s), color: _statusColor(s), size: 18),
              ),
              title: Text(_statusLabel(s), style: GoogleFonts.urbanist(fontWeight: FontWeight.w700, color: AppTheme.primary)),
              onTap: () => Navigator.pop(context, s),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (selected != null) {
      final res = await RentalService.updateRentalStatus(rental.id, selected);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          res['success'] == true ? 'Status diupdate ke ${_statusLabel(selected)}' : (res['message'] ?? 'Gagal'),
          style: GoogleFonts.urbanist(fontWeight: FontWeight.w700),
        ),
        backgroundColor: res['success'] == true ? AppTheme.success : AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      if (res['success'] == true) _load();
    }
  }

  List<String> _getNextStatuses(String current) {
    switch (current) {
      case 'confirmed': return ['ongoing', 'cancelled'];
      case 'ongoing': return ['completed', 'cancelled'];
      default: return [];
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'pending': return AppTheme.warning;
      case 'waiting_payment': return const Color(0xFF6366F1);
      case 'confirmed': return AppTheme.accent;
      case 'ongoing': return AppTheme.success;
      case 'completed': return AppTheme.textSecondary;
      case 'cancelled': return AppTheme.error;
      default: return AppTheme.textSecondary;
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'pending': return Icons.payment_outlined;
      case 'waiting_payment': return Icons.hourglass_top_rounded;
      case 'confirmed': return Icons.check_circle_outline;
      case 'ongoing': return Icons.directions_car;
      case 'completed': return Icons.task_alt;
      case 'cancelled': return Icons.cancel_outlined;
      default: return Icons.info_outline;
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'pending': return 'Belum Bayar';
      case 'waiting_payment': return 'Verifikasi';
      case 'confirmed': return 'Dikonfirmasi';
      case 'ongoing': return 'Berlangsung';
      case 'completed': return 'Selesai';
      case 'cancelled': return 'Dibatalkan';
      default: return s;
    }
  }

  Widget _reviewInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Text('$label: ', style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
        Expanded(child: Text(value, style: GoogleFonts.urbanist(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primary))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Hitung badge waiting_payment
    final waitingCount = _rentals.where((r) => r.status == 'waiting_payment').length;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Kelola Pesanan'),
            if (waitingCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFF6366F1), borderRadius: BorderRadius.circular(20)),
                child: Text('$waitingCount', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
              ),
            ],
          ],
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.urbanist(fontWeight: FontWeight.w800, fontSize: 12),
          unselectedLabelStyle: GoogleFonts.urbanist(fontWeight: FontWeight.w600, fontSize: 12),
          tabs: _statusLabels.map((l) => Tab(text: l)).toList(),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              color: AppTheme.primary,
              child: TabBarView(
                controller: _tabCtrl,
                children: _statuses.map((s) {
                  final list = _filtered(s);
                  if (list.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 48, color: AppTheme.textSecondary.withOpacity(0.3)),
                          const SizedBox(height: 12),
                          Text('Tidak ada pesanan', style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _AdminRentalCard(
                      rental: list[i],
                      statusColor: _statusColor(list[i].status),
                      statusIcon: _statusIcon(list[i].status),
                      onReview: list[i].status == 'waiting_payment' ? () => _reviewRental(list[i]) : null,
                      onUpdateStatus: _getNextStatuses(list[i].status).isNotEmpty ? () => _updateStatus(list[i]) : null,
                    ),
                  );
                }).toList(),
              ),
            ),
    );
  }
}

// ── Card pesanan admin ────────────────────────────────────────────────────────
class _AdminRentalCard extends StatelessWidget {
  final Rental rental;
  final Color statusColor;
  final IconData statusIcon;
  final VoidCallback? onReview;
  final VoidCallback? onUpdateStatus;

  const _AdminRentalCard({
    required this.rental,
    required this.statusColor,
    required this.statusIcon,
    this.onReview,
    this.onUpdateStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isWaiting = rental.status == 'waiting_payment';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isWaiting ? const Color(0xFF6366F1).withOpacity(0.4) : AppTheme.border, width: isWaiting ? 2 : 1),
        boxShadow: [
          BoxShadow(
            color: isWaiting ? const Color(0xFF6366F1).withOpacity(0.1) : Colors.black.withOpacity(0.04),
            blurRadius: isWaiting ? 16 : 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Text('#${rental.id}', style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                if (isWaiting)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFF6366F1), borderRadius: BorderRadius.circular(20)),
                    child: Text('PERLU REVIEW', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 9)),
                  ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 11, color: statusColor),
                      const SizedBox(width: 4),
                      Text(rental.statusLabel, style: GoogleFonts.urbanist(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(rental.car?.name ?? 'Mobil #${rental.carId}',
                              style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 12, color: AppTheme.textSecondary),
                              const SizedBox(width: 4),
                              Text(rental.user?.name ?? 'User #${rental.userId}',
                                  style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(Formatter.currency(rental.totalPrice),
                        style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.accent)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 12, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${Formatter.date(rental.startDate)} → ${Formatter.date(rental.endDate)} (${rental.totalDays}h)',
                      style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                if (rental.paymentMethod != null && rental.paymentMethod!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.payment_outlined, size: 12, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(rental.paymentMethodLabel,
                          style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Action buttons
          if (onReview != null || onUpdateStatus != null)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Row(
                children: [
                  if (onReview != null)
                    Expanded(
                      child: GestureDetector(
                        onTap: onReview,
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF4F46E5)]),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: const Color(0xFF6366F1).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.rate_review_outlined, color: Colors.white, size: 15),
                              const SizedBox(width: 6),
                              Text('Review Pembayaran', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (onUpdateStatus != null) ...[
                    if (onReview != null) const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onUpdateStatus,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.update, color: AppTheme.primary, size: 15),
                            const SizedBox(width: 6),
                            Text('Update', style: GoogleFonts.urbanist(color: AppTheme.primary, fontWeight: FontWeight.w800, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
