import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_page.dart';
import 'register_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> onboardingData = [
    {
      "title": "Sewa Mobil\nImpian Anda",
      "subtitle": "Temukan berbagai pilihan mobil terbaik dengan harga yang sangat terjangkau dan transparan.",
      "image": "assets/images/1.png",
    },
    {
      "title": "Perjalanan Aman\n& Berasuransi",
      "subtitle": "Nikmati layanan prioritas dengan asuransi penuh untuk setiap unit yang Anda sewa.",
      "image": "assets/images/2.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F172A), // Deep Navy
              Colors.white,      // Putih
            ],
            stops: [0.35, 0.75],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: onboardingData.length,
                itemBuilder: (context, index) => _buildPageContent(index, size),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 50),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDots(),
                  const SizedBox(height: 30),
                  _buildMainButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(int index, Size size) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(height: size.height * 0.1), // Jarak atas sedikit dikurangi biar mobil naik
        
        // Area Gambar Mobil (Diperbesar)
        Expanded(
          flex: 5,
          child: Transform.scale(
            scale: 1.15, // PERBESAR MOBIL DI SINI (15%)
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5), // Padding tipis agar lebar maksimal
              alignment: Alignment.center,
              child: Image.asset(
                onboardingData[index]["image"]!,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        
        // Area Teks
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 35),
            child: Column(
              children: [
                const SizedBox(height: 20), // Jarak aman dari ban mobil ke teks
                Text(
                  onboardingData[index]["title"]!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.urbanist(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF0F172A),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  onboardingData[index]["subtitle"]!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.urbanist(
                    fontSize: 15,
                    color: Colors.black.withOpacity(0.65),
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        onboardingData.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: _currentPage == index ? 28 : 8,
          decoration: BoxDecoration(
            color: _currentPage == index 
                ? const Color(0xFF0F172A) 
                : const Color(0xFFCBD5E1),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildMainButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: () {
          if (_currentPage == onboardingData.length - 1) {
            _showAuthSheet();
          } else {
            _pageController.nextPage(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutQuart,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          shadowColor: const Color(0xFF0F172A).withOpacity(0.3),
        ),
        child: Text(
          _currentPage == onboardingData.length - 1 ? "MULAI SEKARANG" : "LANJUTKAN",
          style: GoogleFonts.urbanist(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: Colors.white,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  void _showAuthSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(30, 40, 30, 50),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50, height: 5,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
            ),
            const SizedBox(height: 30),
            Text(
              "Mulai Perjalanan Anda",
              style: GoogleFonts.urbanist(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 30),
            _sheetButton("Masuk ke Akun", const Color(0xFF0F172A), Colors.white, () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (c) => const LoginPage()));
            }),
            const SizedBox(height: 15),
            _sheetButton("Daftar Akun Baru", Colors.white, const Color(0xFF0F172A), () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterPage()));
            }, isOutlined: true),
          ],
        ),
      ),
    );
  }

  Widget _sheetButton(String text, Color bg, Color textCol, VoidCallback onTap, {bool isOutlined = false}) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: textCol,
          elevation: 0,
          side: isOutlined ? const BorderSide(color: Color(0xFF0F172A), width: 2) : BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(
          text,
          style: GoogleFonts.urbanist(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
    );
  }
}