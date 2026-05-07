import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'onboarding.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? _user;
  bool _loading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loggedIn = await AuthService.isLoggedIn();
    setState(() => _isLoggedIn = loggedIn);
    if (loggedIn) {
      final result = await AuthService.getProfile();
      if (mounted && result['success'] == true) {
        setState(() { _user = result['user']; _loading = false; });
      } else {
        final stored = await AuthService.getStoredUser();
        if (mounted) setState(() { _user = stored; _loading = false; });
      }
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Keluar', style: GoogleFonts.urbanist(fontWeight: FontWeight.w900)),
        content: Text('Apakah Anda yakin ingin keluar?', style: GoogleFonts.urbanist(fontWeight: FontWeight.w500)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w700)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Keluar', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          (_) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) return _buildLoginPrompt();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 220,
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white30, width: 2),
                              ),
                              child: Center(
                                child: Text(
                                  _user?.name.isNotEmpty == true ? _user!.name[0].toUpperCase() : 'U',
                                  style: GoogleFonts.urbanist(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _user?.name ?? '',
                              style: GoogleFonts.urbanist(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: _user?.isAdmin == true
                                    ? AppTheme.warning.withOpacity(0.2)
                                    : Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _user?.isAdmin == true ? AppTheme.warning : Colors.white30,
                                ),
                              ),
                              child: Text(
                                _user?.isAdmin == true ? '👑 Admin' : '👤 Pengguna',
                                style: GoogleFonts.urbanist(
                                  color: _user?.isAdmin == true ? AppTheme.warning : Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Informasi Akun', style: GoogleFonts.urbanist(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                        const SizedBox(height: 12),
                        _infoCard([
                          _profileRow(Icons.person_outline, 'Nama', _user?.name ?? '-'),
                          _profileRow(Icons.email_outlined, 'Email', _user?.email ?? '-'),
                          if (_user?.phone != null && _user!.phone!.isNotEmpty)
                            _profileRow(Icons.phone_outlined, 'Telepon', _user!.phone!),
                          if (_user?.address != null && _user!.address!.isNotEmpty)
                            _profileRow(Icons.location_on_outlined, 'Alamat', _user!.address!),
                        ]),
                        const SizedBox(height: 24),
                        Text('Pengaturan', style: GoogleFonts.urbanist(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                        const SizedBox(height: 12),
                        _menuCard([
                          _menuItem(Icons.notifications_outlined, 'Notifikasi', () {}),
                          _menuItem(Icons.help_outline, 'Bantuan', () {}),
                          _menuItem(Icons.info_outline, 'Tentang Aplikasi', () {}),
                        ]),
                        const SizedBox(height: 16),
                        _menuCard([
                          _menuItem(Icons.logout, 'Keluar', _logout, color: AppTheme.error),
                        ]),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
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
        children: children.map((w) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: w)).toList(),
      ),
    );
  }

  Widget _profileRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppTheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
              Text(value, style: GoogleFonts.urbanist(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: List.generate(children.length, (i) {
          return Column(
            children: [
              children[i],
              if (i < children.length - 1) const Divider(height: 1, indent: 56),
            ],
          );
        }),
      ),
    );
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap, {Color? color}) {
    final c = color ?? AppTheme.primary;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: c.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: c),
      ),
      title: Text(label, style: GoogleFonts.urbanist(fontWeight: FontWeight.w700, color: c, fontSize: 14)),
      trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary.withOpacity(0.5), size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _buildLoginPrompt() {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Profil'),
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
              Icon(Icons.person_outline, size: 72, color: AppTheme.textSecondary.withOpacity(0.3)),
              const SizedBox(height: 20),
              Text('Login Diperlukan', style: GoogleFonts.urbanist(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primary)),
              const SizedBox(height: 10),
              Text('Masuk untuk melihat profil Anda.', textAlign: TextAlign.center, style: GoogleFonts.urbanist(color: AppTheme.textSecondary)),
              const SizedBox(height: 28),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage())).then((_) => _load()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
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
