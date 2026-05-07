import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../models/rental_model.dart';
import '../services/rental_service.dart';
import '../utils/formatter.dart';
import '../widgets/app_button.dart';
import 'payment_page.dart';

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
      case 'waiting_payment': return const Color(0xFF6366F1);
      case 'confirmed': return AppTheme.accent;
      case 'ongoing': return AppTheme.success;
      case 'completed': return AppTheme.textSecondary;
      case 'cancelled': return AppTheme.error;
      default: return AppTheme.textSecondary;
    }
  }

  IconData get _statusIcon {
    switch (_rental?.status) {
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
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: Text('Pesanan #${widget.rentalId}'),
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
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _statusColor.withOpacity(0.08),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status Pesanan', style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                      Text(r.statusLabel, style: GoogleFonts.urbanist(fontSize: 17, fontWeight: FontWeight.w900, color: _statusColor)),
                      if (r.status == 'waiting_payment')
                        Text('Menunggu verifikasi admin', style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                      if (r.status == 'cancelled' && r.rejectionReason != null && r.rejectionReason!.isNotEmpty)
                        Text('Alasan: ${r.rejectionReason}', style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.error, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tombol bayar jika masih pending
          if (r.needsPayment) ...[
            AppButton(
              label: 'Lanjutkan Pembayaran',
              icon: Icons.payment_rounded,
              color: const Color(0xFF6366F1),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PaymentPage(rental: r)),
              ).then((_) => _load()),
            ),
            const SizedBox(height: 16),
          ],

          // Info pembayaran jika sudah dipilih
          if (r.paymentMethod != null && r.paymentMethod!.isNotEmpty) ...[
            _sectionTitle('Pembayaran'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_paymentIcon(r.paymentMethod!), color: AppTheme.accent, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Metode Pembayaran', style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                      Text(r.paymentMethodLabel, style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: r.waitingReview ? const Color(0xFF6366F1).withOpacity(0.1) : AppTheme.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      r.waitingReview ? 'Menunggu' : 'Terverifikasi',
                      style: GoogleFonts.urbanist(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: r.waitingReview ? const Color(0xFF6366F1) : AppTheme.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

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

          // Payment summary
          _sectionTitle('Rincian Pembayaran'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _payRow('Harga per hari', r.car != null ? Formatter.currency(r.car!.pricePerDay) : '-'),
                const SizedBox(height: 6),
                _payRow('Durasi', '${r.totalDays} hari'),
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(color: Colors.white24)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                    Text(Formatter.currency(r.totalPrice), style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _sectionTitle('Info Pesanan'),
          _infoCard([
            _infoRow('ID Pesanan', '#${r.id}'),
            _infoRow('Dibuat', Formatter.dateTime(r.createdAt)),
          ]),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  IconData _paymentIcon(String method) {
    switch (method) {
      case 'qris': return Icons.qr_code_2_rounded;
      case 'transfer': return Icons.account_balance_rounded;
      case 'cash': return Icons.payments_rounded;
      default: return Icons.payment;
    }
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w900, color: AppTheme.primary)),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.border)),
      child: Column(children: children.map((w) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: w)).toList()),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 120, child: Text(label, style: GoogleFonts.urbanist(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w600))),
        Expanded(child: Text(value, style: GoogleFonts.urbanist(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary))),
      ],
    );
  }

  Widget _payRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.urbanist(color: Colors.white60, fontWeight: FontWeight.w600, fontSize: 13)),
        Text(value, style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
      ],
    );
  }
}
