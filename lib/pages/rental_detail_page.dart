import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../models/rental_model.dart';
import '../services/rental_service.dart';
import '../utils/formatter.dart';

class RentalDetailPage extends StatefulWidget {
  final int rentalId;
  const RentalDetailPage({super.key, required this.rentalId});

  @override
  State<RentalDetailPage> createState() => _RentalDetailPageState();
}

class _RentalDetailPageState extends State<RentalDetailPage> {
  Rental? _rental;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    final result = await RentalService.getRentalById(widget.rentalId);
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() { _rental = result['rental']; _loading = false; });
    } else {
      setState(() { _error = result['message']; _loading = false; });
    }
  }

  Color get _statusColor {
    switch (_rental?.status) {
      case 'pending': return AppTheme.warning;
      case 'confirmed': return AppTheme.accent;
      case 'ongoing': return AppTheme.success;
      case 'completed': return AppTheme.textSecondary;
      case 'cancelled': return AppTheme.error;
      default: return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text('Detail Pesanan #${widget.rentalId}'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: GoogleFonts.urbanist(color: AppTheme.error)))
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final r = _rental!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _statusColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: _statusColor.withOpacity(0.15), shape: BoxShape.circle),
                  child: Icon(_statusIcon, color: _statusColor, size: 24),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Status Pesanan', style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                    Text(r.statusLabel, style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w900, color: _statusColor)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Car info
          _sectionTitle('Informasi Mobil'),
          _infoCard([
            _infoRow('Nama Mobil', r.car?.name ?? 'Mobil #${r.carId}'),
            _infoRow('Merek', r.car?.brand ?? '-'),
            _infoRow('Transmisi', r.car?.transmission ?? '-'),
            _infoRow('Kapasitas', r.car?.seats != null ? '${r.car!.seats} Orang' : '-'),
          ]),
          const SizedBox(height: 16),

          // Rental info
          _sectionTitle('Detail Sewa'),
          _infoCard([
            _infoRow('Tanggal Mulai', Formatter.date(r.startDate)),
            _infoRow('Tanggal Selesai', Formatter.date(r.endDate)),
            _infoRow('Durasi', '${r.totalDays} hari'),
            if (r.notes != null && r.notes!.isNotEmpty) _infoRow('Catatan', r.notes!),
          ]),
          const SizedBox(height: 16),

          // Payment info
          _sectionTitle('Rincian Pembayaran'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Harga per hari', style: GoogleFonts.urbanist(color: Colors.white60, fontWeight: FontWeight.w600, fontSize: 13)),
                    Text(
                      r.car != null ? Formatter.currency(r.car!.pricePerDay) : '-',
                      style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Durasi', style: GoogleFonts.urbanist(color: Colors.white60, fontWeight: FontWeight.w600, fontSize: 13)),
                    Text('${r.totalDays} hari', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Colors.white24),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                    Text(
                      Formatter.currency(r.totalPrice),
                      style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Timestamps
          _sectionTitle('Informasi Pesanan'),
          _infoCard([
            _infoRow('ID Pesanan', '#${r.id}'),
            _infoRow('Dibuat', Formatter.dateTime(r.createdAt)),
          ]),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  IconData get _statusIcon {
    switch (_rental?.status) {
      case 'pending': return Icons.hourglass_empty;
      case 'confirmed': return Icons.check_circle_outline;
      case 'ongoing': return Icons.directions_car;
      case 'completed': return Icons.task_alt;
      case 'cancelled': return Icons.cancel_outlined;
      default: return Icons.info_outline;
    }
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: GoogleFonts.urbanist(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primary)),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: children.map((w) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: w)).toList(),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: GoogleFonts.urbanist(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
        ),
        Expanded(
          child: Text(value, style: GoogleFonts.urbanist(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
        ),
      ],
    );
  }
}
