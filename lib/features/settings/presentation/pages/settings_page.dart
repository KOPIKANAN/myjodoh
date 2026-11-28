import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // State Preferensi Pencarian
  double _maxDistance = 15;
  RangeValues _ageRange = const RangeValues(19, 26);
  String _showMe = 'Semua';

  // State Toggle Notifikasi & Privasi
  bool _notifMatch = true;
  bool _notifChat = true;
  bool _showOnlineStatus = true;
  bool _pauseAccount = false;

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Akun Permanen?',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D3142),
          ),
        ),
        content: const Text(
          'Semua riwayat match, obrolan, dan data profilmu akan dihapus secara permanen.',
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
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Permintaan hapus akun diproses'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: const Color(0xFFFF4D6D),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: const Color(0xFF2D3142),
        centerTitle: true,
        title: const Text(
          'Pengaturan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D3142),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.55, 1.0],
            colors: [Colors.white, Color(0xFFFFE5EC), Color(0xFFFFCCD5)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SEKSI 1: PREFERENSI PENCARIAN
              _buildSectionTitle('Preferensi Pencarian'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Jarak Maksimal
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Jarak Maksimal',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                        Text(
                          '${_maxDistance.round()} km',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFF4D6D),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _maxDistance,
                      min: 1,
                      max: 100,
                      activeColor: const Color(0xFFFF4D6D),
                      inactiveColor: const Color(0xFFFFCCD5),
                      onChanged: (val) => setState(() => _maxDistance = val),
                    ),

                    const Divider(height: 20),

                    // Rentang Usia
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Rentang Usia',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                        Text(
                          '${_ageRange.start.round()} - ${_ageRange.end.round()} thn',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFF4D6D),
                          ),
                        ),
                      ],
                    ),
                    RangeSlider(
                      values: _ageRange,
                      min: 18,
                      max: 50,
                      activeColor: const Color(0xFFFF4D6D),
                      inactiveColor: const Color(0xFFFFCCD5),
                      onChanged: (values) => setState(() => _ageRange = values),
                    ),

                    const Divider(height: 20),

                    // Tampilkan Saya Untuk
                    const Text(
                      'Tampilkan Profil',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: ['Pria', 'Wanita', 'Semua'].map((option) {
                        final isSelected = _showMe == option;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _showMe = option),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFFF4D6D)
                                    : const Color(0xFFFFF0F3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF2D3142),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // SEKSI 2: NOTIFIKASI
              _buildSectionTitle('Notifikasi'),
              Container(
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    _buildSwitchTile(
                      title: 'Match Baru',
                      subtitle: 'Beri tahu saat seseorang menyukaimu balik',
                      value: _notifMatch,
                      onChanged: (val) => setState(() => _notifMatch = val),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _buildSwitchTile(
                      title: 'Pesan Masuk',
                      subtitle: 'Notifikasi untuk obrolan pribadi & komunitas',
                      value: _notifChat,
                      onChanged: (val) => setState(() => _notifChat = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // SEKSI 3: PRIVASI & AKUN
              _buildSectionTitle('Privasi & Akun'),
              Container(
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    _buildSwitchTile(
                      title: 'Status Online',
                      subtitle: 'Tampilkan indikator aktif saat kamu online',
                      value: _showOnlineStatus,
                      onChanged: (val) =>
                          setState(() => _showOnlineStatus = val),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _buildSwitchTile(
                      title: 'Mode Jeda (Sembunyikan Profil)',
                      subtitle:
                          'Kartumu tidak akan muncul di Discover sementara',
                      value: _pauseAccount,
                      onChanged: (val) => setState(() => _pauseAccount = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // TOMBOL HAPUS AKUN
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: _showDeleteAccountDialog,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade600,
                    size: 20,
                  ),
                  label: Text(
                    'Hapus Akun',
                    style: TextStyle(
                      color: Colors.red.shade600,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // VERSI APLIKASI
              Center(
                child: Text(
                  'MyJodoh • Versi 1.0.0',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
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

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFFF4D6D).withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: Color(0xFF4F5D75),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeThumbColor: const Color(0xFFFF4D6D),
      activeTrackColor: const Color(0xFFFFB3C1),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2D3142),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
    );
  }
}
