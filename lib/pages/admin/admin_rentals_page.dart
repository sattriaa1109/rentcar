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

class _AdminRentalsPageState extends State<AdminRentalsPage> with SingleTickerProviderStateMixin {
  List<Rental> _rentals = [];
  bool _loading = true;
  late TabController _tabCtrl;

  final _statuses = ['Semua', 'pending', 'confirmed', 'ongoing', 'completed', 'cancelled'];
  final _statusLabels = ['Semua', 'Menunggu', 'Dikonfirmasi', 'Berlangsung', 'Selesai', 'Dibatalkan'];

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
      setState(() { _rentals = result['rentals']; _loading = false; });
    } else {
      setState(() => _loading = false);
    }
  }

  List<Rental> _filtered(String status) {
    if (status == 'Semua') return _rentals;
    return _rentals.where((r) => r.status == status).toList();
  }

  Future<void> _updateStatus(Rental rental) async {
    final nextStatuses = _getNextStatuses(rental.status);
    if (nextStatuses.isEmpty) return;

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Update Status', style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primary)),
            const SizedBox(height: 4),
            Text('Pesanan #${rental.id} - ${rental.car?.name ?? ''}', style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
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
      final result = await RentalService.updateRentalStatus(rental.id, selected);
      if (!mounted) return;
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status diupdate ke ${_statusLabel(selected)}', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        _load();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Gagal update', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)), backgroundColor: AppTheme.error, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        );
      }
    }
  }

  List<String> _getNextStatuses(String current) {
    switch (current) {
      case 'pending': return ['confirmed', 'cancelled'];
      case 'confirmed': return ['ongoing', 'cancelled'];
      case 'ongoing': return ['completed', 'cancelled'];
      default: return [];
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'pending': return AppTheme.warning;
      case 'confirmed': return AppTheme.accent;
      case 'ongoing': return AppTheme.success;
      case 'completed': return AppTheme.textSecondary;
      case 'cancelled': return AppTheme.error;
      default: return AppTheme.textSecondary;
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'pending': return Icons.hourglass_empty;
      case 'confirmed': return Icons.check_circle_outline;
      case 'ongoing': return Icons.directions_car;
      case 'completed': return Icons.task_alt;
      case 'cancelled': return Icons.cancel_outlined;
      default: return Icons.info_outline;
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'pending': return 'Menunggu';
      case 'confirmed': return 'Dikonfirmasi';
      case 'ongoing': return 'Berlangsung';
      case 'completed': return 'Selesai';
      case 'cancelled': return 'Dibatalkan';
      default: return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Kelola Pesanan'),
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
                    return Center(child: Text('Tidak ada pesanan', style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _AdminRentalCard(
                      rental: list[i],
                      onUpdateStatus: () => _updateStatus(list[i]),
                      statusColor: _statusColor(list[i].status),
                      statusIcon: _statusIcon(list[i].status),
                    ),
                  );
                }).toList(),
              ),
            ),
    );
  }
}

class _AdminRentalCard extends StatelessWidget {
  final Rental rental;
  final VoidCallback onUpdateStatus;
  final Color statusColor;
  final IconData statusIcon;

  const _AdminRentalCard({
    required this.rental,
    required this.onUpdateStatus,
    required this.statusColor,
    required this.statusIcon,
  });

  @override
  Widget build(BuildContext context) {
    final canUpdate = rental.status != 'completed' && rental.status != 'cancelled';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('#${rental.id}', style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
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
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rental.car?.name ?? 'Mobil #${rental.carId}', style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                    Text(rental.user?.name ?? 'User #${rental.userId}', style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              Text(Formatter.currency(rental.totalPrice), style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.accent)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 12, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${Formatter.date(rental.startDate)} → ${Formatter.date(rental.endDate)}',
                style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              Text('(${rental.totalDays} hari)', style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
              const Spacer(),
              if (canUpdate)
                GestureDetector(
                  onTap: onUpdateStatus,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('Update', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
