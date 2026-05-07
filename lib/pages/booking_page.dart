import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../models/car_model.dart';
import '../services/rental_service.dart';
import '../utils/formatter.dart';
import '../widgets/app_button.dart';

class BookingPage extends StatefulWidget {
  final Car car;
  const BookingPage({super.key, required this.car});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? _startDate;
  DateTime? _endDate;
  final _notesCtrl = TextEditingController();
  bool _loading = false;

  int get _totalDays {
    if (_startDate == null || _endDate == null) return 0;
    return _endDate!.difference(_startDate!).inDays;
  }

  double get _totalPrice => _totalDays * widget.car.pricePerDay;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_startDate ?? now)
        : (_endDate ?? (_startDate?.add(const Duration(days: 1)) ?? now.add(const Duration(days: 1))));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: isStart ? now : (_startDate?.add(const Duration(days: 1)) ?? now.add(const Duration(days: 1))),
      lastDate: now.add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.primary,
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && !_endDate!.isAfter(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _book() async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pilih tanggal mulai dan selesai terlebih dahulu.', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
          backgroundColor: AppTheme.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _loading = true);

    final result = await RentalService.createRental(
      carId: widget.car.id,
      startDate: Formatter.apiDate(_startDate!),
      endDate: Formatter.apiDate(_endDate!),
      notes: _notesCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result['success'] == true) {
      _showSuccessDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Pemesanan gagal', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: AppTheme.success, size: 40),
              ),
              const SizedBox(height: 20),
              Text(
                'Pemesanan Berhasil!',
                style: GoogleFonts.urbanist(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.primary),
              ),
              const SizedBox(height: 10),
              Text(
                'Pesanan Anda sedang menunggu konfirmasi dari admin. Cek status di halaman Pesanan.',
                textAlign: TextAlign.center,
                style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w500, height: 1.5),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Lihat Pesanan',
                onPressed: () {
                  Navigator.pop(context); // close dialog
                  Navigator.pop(context); // back to detail
                  Navigator.pop(context); // back to home
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.car;
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Buat Pesanan'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Car summary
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
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.directions_car, size: 36, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(car.name, style: GoogleFonts.urbanist(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                        Text(car.brand, style: GoogleFonts.urbanist(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(
                          '${Formatter.currency(car.pricePerDay)} / hari',
                          style: GoogleFonts.urbanist(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.accent),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Date selection
            Text('Pilih Tanggal', style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primary)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _datePicker('Tanggal Mulai', _startDate, () => _pickDate(true))),
                const SizedBox(width: 12),
                Expanded(child: _datePicker('Tanggal Selesai', _endDate, () => _pickDate(false))),
              ],
            ),

            if (_totalDays > 0) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Durasi Sewa', style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
                        Text('$_totalDays hari', style: GoogleFonts.urbanist(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Total Harga', style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(
                          Formatter.currency(_totalPrice),
                          style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.accent),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),
            Text('Catatan (opsional)', style: GoogleFonts.urbanist(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.primary)),
            const SizedBox(height: 10),
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'Tambahkan catatan untuk pesanan Anda...',
                hintStyle: GoogleFonts.urbanist(color: AppTheme.textSecondary),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.accent, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 32),
            AppButton(
              label: 'Konfirmasi Pesanan',
              icon: Icons.check_circle_outline,
              onPressed: _book,
              isLoading: _loading,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _datePicker(String label, DateTime? date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: date != null ? AppTheme.accent : AppTheme.border, width: date != null ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 16, color: date != null ? AppTheme.accent : AppTheme.textSecondary),
                const SizedBox(width: 6),
                Text(
                  date != null ? Formatter.shortDate(date) : 'Pilih',
                  style: GoogleFonts.urbanist(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: date != null ? AppTheme.primary : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
