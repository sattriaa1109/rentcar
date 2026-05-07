import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../models/rental_model.dart';
import '../services/rental_service.dart';
import '../utils/formatter.dart';
import '../widgets/app_button.dart';

class PaymentPage extends StatefulWidget {
  final Rental rental;
  const PaymentPage({super.key, required this.rental});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? _selectedMethod;
  bool _loading = false;
  bool _confirmed = false;

  final _methods = [
    {'id': 'qris', 'label': 'QRIS', 'icon': Icons.qr_code_2_rounded, 'desc': 'Scan QR dengan aplikasi apapun', 'color': 0xFF6366F1},
    {'id': 'transfer', 'label': 'Transfer Bank', 'icon': Icons.account_balance_rounded, 'desc': 'BCA / Mandiri / BNI / BRI', 'color': 0xFF0EA5E9},
    {'id': 'cash', 'label': 'Bayar Tunai', 'icon': Icons.payments_rounded, 'desc': 'Bayar langsung di kantor kami', 'color': 0xFF10B981},
  ];

  Future<void> _submit() async {
    if (_selectedMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Pilih metode pembayaran terlebih dahulu', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.warning,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }

    setState(() => _loading = true);
    final result = await RentalService.submitPayment(widget.rental.id, _selectedMethod!);
    if (!mounted) return;
    setState(() => _loading = false);

    if (result['success'] == true) {
      setState(() => _confirmed = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? 'Gagal', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Pembayaran'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _confirmed ? _buildSuccess() : _buildPaymentForm(),
    );
  }

  Widget _buildPaymentForm() {
    final r = widget.rental;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order summary
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.receipt_long, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Text('Ringkasan Pesanan', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                  ],
                ),
                const SizedBox(height: 16),
                _summaryRow('Mobil', r.car?.name ?? 'Mobil #${r.carId}'),
                _summaryRow('Tanggal', '${Formatter.date(r.startDate)} → ${Formatter.date(r.endDate)}'),
                _summaryRow('Durasi', '${r.totalDays} hari'),
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(color: Colors.white24)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Bayar', style: GoogleFonts.urbanist(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 13)),
                    Text(Formatter.currency(r.totalPrice), style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          Text('Pilih Metode Pembayaran', style: GoogleFonts.urbanist(fontSize: 17, fontWeight: FontWeight.w900, color: AppTheme.primary)),
          const SizedBox(height: 4),
          Text('Pembayaran akan diverifikasi oleh admin', style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),

          ..._methods.map((m) => _methodCard(m)),
          const SizedBox(height: 24),

          // Info detail per metode
          if (_selectedMethod != null) _buildMethodDetail(),
          const SizedBox(height: 24),

          AppButton(
            label: 'Konfirmasi Pembayaran',
            icon: Icons.check_circle_outline,
            onPressed: _submit,
            isLoading: _loading,
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Pesanan akan diverifikasi admin dalam 1×24 jam',
              style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _methodCard(Map<String, dynamic> m) {
    final selected = _selectedMethod == m['id'];
    final color = Color(m['color'] as int);
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = m['id'] as String),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.06) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? color : AppTheme.border, width: selected ? 2 : 1),
          boxShadow: selected ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4))] : [],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected ? color.withOpacity(0.12) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(m['icon'] as IconData, color: selected ? color : AppTheme.textSecondary, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m['label'] as String, style: GoogleFonts.urbanist(fontSize: 15, fontWeight: FontWeight.w800, color: selected ? color : AppTheme.primary)),
                  Text(m['desc'] as String, style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? color : Colors.transparent,
                border: Border.all(color: selected ? color : AppTheme.border, width: 2),
              ),
              child: selected ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodDetail() {
    switch (_selectedMethod) {
      case 'qris':
        return _infoBox(
          icon: Icons.qr_code_2_rounded,
          color: const Color(0xFF6366F1),
          title: 'Cara Bayar QRIS',
          items: [
            'Buka aplikasi e-wallet atau m-banking',
            'Pilih menu Scan QR / QRIS',
            'Scan QR Code di bawah ini',
            'Masukkan nominal: ${Formatter.currency(widget.rental.totalPrice)}',
            'Konfirmasi pembayaran',
          ],
          extra: _qrisWidget(),
        );
      case 'transfer':
        return _infoBox(
          icon: Icons.account_balance_rounded,
          color: const Color(0xFF0EA5E9),
          title: 'Info Rekening Transfer',
          items: [
            'BCA: 1234567890 a.n. RentCar Indonesia',
            'Mandiri: 0987654321 a.n. RentCar Indonesia',
            'BNI: 1122334455 a.n. RentCar Indonesia',
            'Nominal: ${Formatter.currency(widget.rental.totalPrice)}',
            'Berita: SEWA-${widget.rental.id}',
          ],
        );
      case 'cash':
        return _infoBox(
          icon: Icons.payments_rounded,
          color: const Color(0xFF10B981),
          title: 'Pembayaran Tunai',
          items: [
            'Datang ke kantor kami: Jl. Sudirman No. 1, Jakarta',
            'Jam operasional: 08.00 - 17.00 WIB',
            'Tunjukkan kode pesanan: #${widget.rental.id}',
            'Siapkan uang pas: ${Formatter.currency(widget.rental.totalPrice)}',
          ],
        );
      default:
        return const SizedBox();
    }
  }

  Widget _infoBox({required IconData icon, required Color color, required String title, required List<String> items, Widget? extra}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(title, style: GoogleFonts.urbanist(fontWeight: FontWeight.w800, color: color, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 12),
          ...items.asMap().entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(right: 8, top: 1),
                  decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
                  child: Center(child: Text('${e.key + 1}', style: GoogleFonts.urbanist(fontSize: 10, fontWeight: FontWeight.w800, color: color))),
                ),
                Expanded(child: Text(e.value, style: GoogleFonts.urbanist(fontSize: 13, color: AppTheme.primary, fontWeight: FontWeight.w600))),
              ],
            ),
          )),
          if (extra != null) ...[const SizedBox(height: 12), extra],
        ],
      ),
    );
  }

  Widget _qrisWidget() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.3), width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.qr_code_2_rounded, size: 100, color: Color(0xFF1E293B)),
                Text('QRIS Demo', style: GoogleFonts.urbanist(fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              Clipboard.setData(const ClipboardData(text: 'RENTCAR-QRIS-DEMO'));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Kode QRIS disalin', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
                backgroundColor: AppTheme.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.copy, size: 14, color: Color(0xFF6366F1)),
                  const SizedBox(width: 4),
                  Text('Salin Kode', style: GoogleFonts.urbanist(fontSize: 12, color: const Color(0xFF6366F1), fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.urbanist(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.w500)),
          Text(value, style: GoogleFonts.urbanist(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(color: AppTheme.success.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 52),
            ),
            const SizedBox(height: 24),
            Text('Pembayaran Terkirim!', style: GoogleFonts.urbanist(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primary)),
            const SizedBox(height: 12),
            Text(
              'Pesanan Anda sedang menunggu verifikasi admin.\nBiasanya selesai dalam 1×24 jam.',
              textAlign: TextAlign.center,
              style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w500, height: 1.6),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.payment, color: AppTheme.accent, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    _methods.firstWhere((m) => m['id'] == _selectedMethod)['label'] as String,
                    style: GoogleFonts.urbanist(color: AppTheme.accent, fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            AppButton(
              label: 'Lihat Status Pesanan',
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
