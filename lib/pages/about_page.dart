import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Tentang Kami', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Rental PS Pro',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            const Text(
              'Pusat penyewaan PlayStation terpercaya dan berkualitas. '
                  'Dapatkan pengalaman bermain terbaik dari PS3 hingga PS5.',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 30),

            const Divider(color: Colors.white30),
            _sectionTitle('📍 Alamat'),
            _sectionContent('Jl. Gamer Sejati No. 99, Jakarta'),

            _sectionTitle('⏰ Jam Operasional'),
            _sectionContent('Senin - Minggu, 09.00 - 23.00'),

            _sectionTitle('📱 Kontak'),
            _sectionContent('WhatsApp: 0812-3456-7890\nInstagram: @rentalpspro'),

            const Divider(color: Colors.white30),
            const SizedBox(height: 16),

            _sectionTitle('⭐ Keunggulan Kami'),
            const SizedBox(height: 10),
            _featureItem(Icons.videogame_asset, 'Konsol Lengkap', 'Tersedia PS3, PS4, hingga PS5.'),
            _featureItem(Icons.security, 'Aman & Terpercaya', 'Peralatan terawat dan terpercaya.'),
            _featureItem(Icons.wifi, 'Tempat Nyaman', 'WiFi & Ruang ber-AC untuk kenyamanan.'),
            _featureItem(Icons.support_agent, 'Dukungan Cepat', 'Admin siap bantu 24 jam.'),

            const SizedBox(height: 32),
            const Text("Hubungi Kami", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () async {
                    final url = Uri.parse('https://wa.me/6281234567890');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    }
                  },
                  icon: const Icon(Icons.chat),
                  label: const Text('WhatsApp'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                  ),
                  onPressed: () async {
                    final url = Uri.parse('https://instagram.com/rentalpspro');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    }
                  },
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Instagram'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 6),
      child: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  Widget _sectionContent(String content) {
    return Text(content, style: const TextStyle(color: Colors.white70));
  }

  Widget _featureItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: Colors.indigoAccent),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54)),
    );
  }
}
