import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'sewa_page.dart';
import 'kembalikan_page.dart';
import 'riwayat_page.dart';
import 'about_page.dart';
import 'manage_ps_page.dart';
import 'admin_login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _navigateToLogin(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminLoginPage()),
    );
    if (result == true) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminHomePage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> bannerImages = [
      'assets/banner.jpg',
      'assets/banner2.jpg',
      'assets/banner3.jpg',
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'RENTAL PS PRO',
          style: GoogleFonts.orbitron(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.manage_accounts_outlined, color: Colors.white),
            tooltip: "Login Admin",
            onPressed: () => _navigateToLogin(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: FlutterCarousel(
                      options: CarouselOptions(
                        height: 200.0,
                        autoPlay: true,
                        autoPlayInterval: const Duration(seconds: 3),
                        autoPlayAnimationDuration: const Duration(milliseconds: 800),
                        enableInfiniteScroll: true,
                        enlargeCenterPage: true,
                        viewportFraction: 0.9,
                      ),
                      items: bannerImages.map((imagePath) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(imagePath, fit: BoxFit.cover),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.6),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              )
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nikmati Hiburan Terbaik! 🎮',
                          style: GoogleFonts.orbitron(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sewa PS3, PS4, PS5 dengan mudah dan cepat.',
                          style: GoogleFonts.roboto(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1,
                      children: [
                        _menuTile(context, Icons.videogame_asset_rounded, 'Sewa PS', Colors.indigo, const SewaPage()),
                        _menuTile(context, Icons.assignment_return, 'Kembalikan', Colors.orange, const KembalikanPage()),
                        _menuTile(context, Icons.info_outline, 'Tentang Kami', Colors.teal, const AboutPage()),
                        _menuTile(context, Icons.star_rate_rounded, 'Rekomendasi Game', Colors.pinkAccent, _comingSoonPage(context)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [Colors.purple, Colors.deepPurple],
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Promo Minggu Ini!',
                                style: GoogleFonts.roboto(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Diskon 20% untuk penyewaan 2 hari!',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                          const Icon(Icons.local_offer, color: Colors.white, size: 32),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String title, Color color, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.roboto(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            )
          ],
        ),
      ),
    );
  }

  Widget _comingSoonPage(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitur Dalam Pengembangan'),
      ),
      body: const Center(
        child: Text('Fitur ini akan hadir segera!', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple[900],
        title: const Text('Admin Panel', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAdminSummaryCard(),

            const SizedBox(height: 24),

            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _adminMenuCard(
                  context,
                  icon: Icons.settings_remote,
                  title: 'Kelola PS',
                  color: Colors.indigoAccent,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagePsPage()));
                  },
                ),
                _adminMenuCard(
                  context,
                  icon: Icons.history,
                  title: 'Riwayat Transaksi',
                  color: Colors.greenAccent,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatPage()));
                  },
                ),
                _adminMenuCard(
                  context,
                  icon: Icons.person_off,
                  title: 'Logout',
                  color: Colors.redAccent,
                  onTap: () {
                    Navigator.pop(context); // Simulasi logout
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Anda telah logout")),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withAlpha((0.3 * 255).toInt()),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text("👋 Selamat Datang, Admin!",
              style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text("Kelola data dan pantau aktivitas rental PS langsung dari dashboard ini.",
              style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _adminMenuCard(BuildContext context,
      {required IconData icon,
        required String title,
        required Color color,
        required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1F1F1F),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha((0.4 * 255).toInt()),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
