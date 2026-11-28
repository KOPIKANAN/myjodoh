import 'package:flutter/material.dart';

import '../../../auth/presentation/pages/login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Data dummy sementara (nanti otomatis terisi dari MySQL / CompleteProfilePage)
  final String _userName = 'Raka Pratama';
  final List<String> _selectedTags = [
    'Kopi ☕',
    'Musik 🎵',
    'Traveling ✈️',
    'Film 🎬',
  ];

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Keluar Akun',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D3142),
          ),
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun MyJodoh?',
          style: TextStyle(color: Color(0xFF4F5D75)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Tutup dialog
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4D6D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Keluar',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(String featureName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Menu $featureName siap dihubungkan ke database'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFFFF4D6D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.55, 1.0],
          colors: [Colors.white, Color(0xFFFFE5EC), Color(0xFFFFCCD5)],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // 1. FOTO PROFIL BULAT DI TENGAH
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF4D6D)
                              .withValues(alpha: 0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const CircleAvatar(
                      radius: 48,
                      backgroundColor: Color(0xFFFF758F),
                      child: Icon(
                        Icons.person_rounded,
                        size: 54,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showComingSoon('Ubah Foto Profil'),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4D6D),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 2. NAMA PENGGUNA
              Text(
                _userName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D3142),
                ),
              ),

              const SizedBox(height: 10),

              // 3. TAG MINAT KECIL DENGAN POJOK LENGKUNG (ROUNDED PILL)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: _selectedTags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFFB3C1),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF4D6D)
                              .withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFF4D6D),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),

              // 4. DAFTAR MENU PROFIL MINIMALIS (SEPERTI REFERENSI)
              _buildMenuItem(
                icon: Icons.person_rounded,
                iconColor: const Color(0xFF2EC4B6),
                iconBgColor: const Color(0xFFE0F7F5),
                title: 'Data Pribadi',
                onTap: () => _showComingSoon('Data Pribadi'),
              ),
              const SizedBox(height: 12),
              _buildMenuItem(
                icon: Icons.tune_rounded,
                iconColor: const Color(0xFFFF9F1C),
                iconBgColor: const Color(0xFFFFF3E0),
                title: 'Preferensi Pencarian',
                onTap: () => _showComingSoon('Preferensi Pencarian'),
              ),
              const SizedBox(height: 12),
              _buildMenuItem(
                icon: Icons.notifications_rounded,
                iconColor: const Color(0xFFFF4D6D),
                iconBgColor: const Color(0xFFFFE5EC),
                title: 'Notifikasi',
                onTap: () => _showComingSoon('Notifikasi'),
              ),
              const SizedBox(height: 12),
              _buildMenuItem(
                icon: Icons.shield_rounded,
                iconColor: const Color(0xFF4361EE),
                iconBgColor: const Color(0xFFE8EDFF),
                title: 'Keamanan & Privasi',
                onTap: () => _showComingSoon('Keamanan & Privasi'),
              ),

              const SizedBox(height: 28),

              // 5. TOMBOL LOG OUT ROUNDED LEMBUT DI BAWAH
              SizedBox(
                width: 180,
                child: ElevatedButton.icon(
                  onPressed: _showLogoutDialog,
                  icon: const Icon(Icons.logout_rounded, size: 19),
                  label: const Text(
                    'Log out',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFE5EC),
                    foregroundColor: const Color(0xFFFF4D6D),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(
                        color: Color(0xFFFFB3C1),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF4D6D).withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D3142),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
