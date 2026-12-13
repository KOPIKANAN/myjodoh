import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../profile/data/datasources/profile_remote_datasource.dart';

class UserProfileDetailPage extends StatefulWidget {
  final int userId;
  final String initialName;
  final String initialCity;
  final String? initialPhotoUrl;

  const UserProfileDetailPage({
    super.key,
    required this.userId,
    required this.initialName,
    this.initialCity = '-',
    this.initialPhotoUrl,
  });

  @override
  State<UserProfileDetailPage> createState() => _UserProfileDetailPageState();
}

class _UserProfileDetailPageState extends State<UserProfileDetailPage> {
  final _profileDatasource = ProfileRemoteDatasource();

  late String _name;
  String _username = '';
  String? _photoUrl;
  String _city = '-';
  String _age = '-';
  String _gender = '-';
  String _bio = '-';
  List<String> _interests = [];
  List<String> _galleryPhotos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _name = widget.initialName;
    _city = widget.initialCity.isNotEmpty ? widget.initialCity : '-';
    _photoUrl = widget.initialPhotoUrl;
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final data = await _profileDatasource.getUserProfile(widget.userId);
      if (!mounted) return;
      setState(() {
        _name = data['name']?.toString() ?? widget.initialName;
        _username = (data['username'] ?? '').toString().replaceAll('@', '');
        _photoUrl = data['photo_url']?.toString() ?? widget.initialPhotoUrl;
        _city = (data['city']?.toString().isNotEmpty == true)
            ? data['city'].toString()
            : '-';
        _age = data['age'] != null ? '${data['age']} tahun' : '-';
        _gender = data['gender']?.toString() ?? '-';
        _bio = (data['bio']?.toString().isNotEmpty == true)
            ? data['bio'].toString()
            : 'Belum ada bio.';
        _interests = List<String>.from(data['interests'] ?? []);
        _galleryPhotos = List<String>.from(data['gallery'] ?? []);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  void _openPhotoPreview(String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: InteractiveViewer(
                child: Image.network(imageUrl, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photoUrl != null && _photoUrl!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF2D3142),
        title: const Text(
          'Profil Pengguna',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2D3142),
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.5, 1.0],
            colors: [Colors.white, Color(0xFFFFE5EC), Color(0xFFFFCCD5)],
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFFFF4D6D)),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    // FOTO PROFIL UTAMA
                    GestureDetector(
                      onTap: hasPhoto
                          ? () => _openPhotoPreview(_photoUrl!)
                          : null,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF4D6D)
                                  .withValues(alpha: 0.2),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 52,
                          backgroundColor: const Color(0xFFFF758F),
                          backgroundImage: hasPhoto
                              ? NetworkImage(_photoUrl!)
                              : null,
                          child: !hasPhoto
                              ? const Icon(
                                  Icons.person_rounded,
                                  size: 58,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // NAMA & @USERNAME
                    Text(
                      _name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    if (_username.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: '@$_username'));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Username @$_username disalin!'),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: const Color(0xFFFF4D6D),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFCCD5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '@$_username',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFFF4D6D),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.copy_rounded,
                                size: 13,
                                color: Color(0xFFFF4D6D),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 8),
                    Text(
                      'Domisili • $_city',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // TAG MINAT & HOBI
                    if (_interests.isNotEmpty)
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        runSpacing: 6,
                        children: _interests.map((tag) {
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
                              ),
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

                    const SizedBox(height: 18),

                    // KARTU INFO LENGKAP
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF4D6D)
                                .withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tentang $_name',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFF4D6D),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            icon: Icons.alternate_email_rounded,
                            label: 'Username',
                            value: _username.isNotEmpty ? '@$_username' : '-',
                          ),
                          const Divider(height: 20, color: Color(0xFFFFF0F3)),
                          _buildInfoRow(
                            icon: Icons.format_quote_rounded,
                            label: 'Bio',
                            value: _bio,
                          ),
                          const Divider(height: 20, color: Color(0xFFFFF0F3)),
                          _buildInfoRow(
                            icon: Icons.location_on_outlined,
                            label: 'Domisili',
                            value: _city,
                          ),
                          const Divider(height: 20, color: Color(0xFFFFF0F3)),
                          _buildInfoRow(
                            icon: Icons.cake_outlined,
                            label: 'Usia & Gender',
                            value: '$_age • $_gender',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // KARTU GALERI FOTO PENGGUNA (MAKS 3 FOTO)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF4D6D)
                                .withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Galeri Foto $_name',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFFF4D6D),
                                ),
                              ),
                              Text(
                                '${_galleryPhotos.length}/3 Foto',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: List.generate(3, (index) {
                              final hasSlotPhoto =
                                  index < _galleryPhotos.length;
                              final slotUrl = hasSlotPhoto
                                  ? _galleryPhotos[index]
                                  : null;

                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: index < 2 ? 10 : 0,
                                  ),
                                  child: GestureDetector(
                                    onTap: hasSlotPhoto
                                        ? () => _openPhotoPreview(slotUrl!)
                                        : null,
                                    child: Container(
                                      height: 105,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF0F3),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFFFFB3C1),
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(13),
                                        child: hasSlotPhoto
                                            ? Image.network(
                                                slotUrl!,
                                                fit: BoxFit.cover,
                                              )
                                            : Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.image_outlined,
                                                    color: const Color(
                                                      0xFFFF4D6D,
                                                    ).withValues(alpha: 0.45),
                                                    size: 24,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Foto ${index + 1}',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFFFF4D6D,
                                                      ).withValues(alpha: 0.6),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // TOMBOL KEMBALI KE CHAT
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.chat_bubble_rounded, size: 18),
                        label: const Text(
                          'Kembali ke Obrolan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4D6D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFFFF4D6D)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D3142),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
