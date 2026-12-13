import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../auth/data/datasources/auth_remote_datasource.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../data/datasources/profile_remote_datasource.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _userName = 'Memuat...';
  String _username = '';
  String? _photoUrl;
  bool _isUploadingPhoto = false;
  bool _isUploadingGallery = false;
  List<String> _galleryPhotos = [];
  String _gender = '-';
  String _city = '-';
  int _ageNum = 20;
  String _age = '-';
  String _job = 'Mahasiswa / Profesional';
  String _lookingFor = 'Hubungan Serius';
  String _bio = '-';
  List<String> _selectedTags = [];

  final _profileDatasource = ProfileRemoteDatasource();
  final _authDatasource = AuthRemoteDatasource();
  final _picker = ImagePicker();

  final List<String> _allInterests = [
    'Kopi',
    'Traveling',
    'Musik',
    'Kuliner',
    'Olahraga',
    'Film',
    'Buku',
    'Fotografi',
    'Game',
    'Seni',
    'Teknologi',
    'Fashion',
  ];

  @override
  void initState() {
    super.initState();
    _loadMyProfile();
  }

  Future<void> _loadMyProfile() async {
    try {
      final data = await _profileDatasource.getMyProfile();
      if (!mounted) return;
      final rawUsername = (data['username'] ?? '').toString().replaceAll(
        '@',
        '',
      );
      setState(() {
        _userName = data['name'] ?? 'Pengguna MyJodoh';
        _username = rawUsername;
        _photoUrl = data['photo_url']?.toString();
        _galleryPhotos = List<String>.from(data['gallery'] ?? []);
        _gender = data['gender'] ?? 'Belum diatur';
        _ageNum = data['age'] ?? 20;
        _age = data['age'] != null ? '${data['age']} tahun' : '-';
        _city = data['city'] ?? '-';
        _job = data['job'] ?? 'Mahasiswa / Profesional';
        _lookingFor = data['looking_for'] ?? 'Hubungan Serius';
        _bio = data['bio'] ?? '-';
        _selectedTags = List<String>.from(data['interests'] ?? []);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    if (_isUploadingPhoto) return;

    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (picked == null) return;

      setState(() => _isUploadingPhoto = true);

      final bytes = await picked.readAsBytes();
      final filename = picked.name.isNotEmpty ? picked.name : 'profile.jpg';

      final newUrl = await _profileDatasource.uploadProfilePhoto(
        bytes: bytes,
        filename: filename,
      );

      if (!mounted) return;
      setState(() {
        _photoUrl = newUrl;
        _isUploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFFFF4D6D),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingPhoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  Future<void> _pickAndUploadGalleryPhoto() async {
    if (_isUploadingGallery) return;

    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 82,
      );
      if (picked == null) return;

      final wasFull = _galleryPhotos.length >= 3;
      setState(() => _isUploadingGallery = true);

      final bytes = await picked.readAsBytes();
      final filename = picked.name.isNotEmpty ? picked.name : 'gallery.jpg';

      final updatedList = await _profileDatasource.uploadGalleryPhoto(
        bytes: bytes,
        filename: filename,
      );

      if (!mounted) return;
      setState(() {
        _galleryPhotos = updatedList;
        _isUploadingGallery = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasFull
                ? 'Foto baru ditambahkan & foto paling lama otomatis diganti!'
                : 'Foto berhasil ditambahkan ke Galeri!',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFFF4D6D),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingGallery = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsPage()),
    );
  }

  void _showEditInfoSheet() {
    final nameCtrl = TextEditingController(text: _userName);
    final usernameCtrl = TextEditingController(text: _username);
    final ageCtrl = TextEditingController(text: _ageNum.toString());
    final cityCtrl = TextEditingController(text: _city == '-' ? '' : _city);
    final jobCtrl = TextEditingController(text: _job);
    final bioCtrl = TextEditingController(text: _bio == '-' ? '' : _bio);
    String tempLookingFor = _lookingFor;
    final tempInterests = Set<String>.from(_selectedTags);
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 22,
            right: 22,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ubah Info Profil',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D3142),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: usernameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    hintText: 'contoh: rey_21',
                    prefixText: '@',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ageCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Usia',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: cityCtrl,
                        decoration: InputDecoration(
                          labelText: 'Kota Domisili',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: jobCtrl,
                  decoration: InputDecoration(
                    labelText: 'Pekerjaan / Pendidikan',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue:
                      [
                        'Hubungan Serius',
                        'Teman Ngobrol',
                        'Pasangan Menikah',
                        'Lihat Nanti',
                      ].contains(tempLookingFor)
                      ? tempLookingFor
                      : 'Hubungan Serius',
                  decoration: InputDecoration(
                    labelText: 'Tujuan Mencari Pasangan',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Hubungan Serius',
                      child: Text('Hubungan Serius'),
                    ),
                    DropdownMenuItem(
                      value: 'Pasangan Menikah',
                      child: Text('Pasangan Menikah'),
                    ),
                    DropdownMenuItem(
                      value: 'Teman Ngobrol',
                      child: Text('Teman Ngobrol'),
                    ),
                    DropdownMenuItem(
                      value: 'Lihat Nanti',
                      child: Text('Lihat Nanti'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setModalState(() => tempLookingFor = val);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bioCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Bio Singkat',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Minat & Hobi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2D3142),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _allInterests.map((tag) {
                    final selected = tempInterests.contains(tag);
                    return FilterChip(
                      label: Text(tag),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: const Color(0xFFFF4D6D),
                      backgroundColor: const Color(0xFFFFF0F3),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : const Color(0xFFFF4D6D),
                      ),
                      onSelected: (val) {
                        setModalState(() {
                          if (val) {
                            tempInterests.add(tag);
                          } else {
                            tempInterests.remove(tag);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final updatedName = nameCtrl.text.trim();
                          final updatedUsername = usernameCtrl.text
                              .replaceAll('@', '')
                              .trim()
                              .toLowerCase();
                          final updatedAge =
                              int.tryParse(ageCtrl.text.trim()) ?? _ageNum;
                          final updatedCity = cityCtrl.text.trim();
                          final updatedJob = jobCtrl.text.trim();
                          final updatedBio = bioCtrl.text.trim();
                          final updatedTags = tempInterests.toList();

                          setModalState(() => isSaving = true);
                          try {
                            await _profileDatasource.updateProfile(
                              name: updatedName,
                              username: updatedUsername,
                              age: updatedAge,
                              city: updatedCity,
                              bio: updatedBio,
                              interests: updatedTags,
                            );
                            if (!mounted) return;
                            setState(() {
                              _userName = updatedName;
                              if (updatedUsername.isNotEmpty) {
                                _username = updatedUsername;
                              }
                              _ageNum = updatedAge;
                              _age = '$updatedAge tahun';
                              _city = updatedCity;
                              _job = updatedJob.isEmpty
                                  ? 'Mahasiswa / Profesional'
                                  : updatedJob;
                              _lookingFor = tempLookingFor;
                              _bio = updatedBio;
                              _selectedTags = updatedTags;
                            });
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profil berhasil diperbarui!'),
                                backgroundColor: Color(0xFFFF4D6D),
                              ),
                            );
                          } catch (e) {
                            setModalState(() => isSaving = false);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceAll('Exception: ', ''),
                                ),
                                backgroundColor: Colors.red.shade600,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF4D6D),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    isSaving ? 'Menyimpan...' : 'Simpan Perubahan',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
            onPressed: () async {
              await _authDatasource.logout();
              if (!context.mounted) return;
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

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photoUrl != null && _photoUrl!.isNotEmpty;

    return Container(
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
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          // 1. FOTO PROFIL BULAT DI TENGAH + BADGE VERIFIKASI
                          GestureDetector(
                            onTap: _pickAndUploadPhoto,
                            child: Stack(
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
                                            .withValues(alpha: 0.2),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: CircleAvatar(
                                    radius: 48,
                                    backgroundColor: const Color(0xFFFF758F),
                                    backgroundImage: hasPhoto
                                        ? NetworkImage(_photoUrl!)
                                        : null,
                                    child: _isUploadingPhoto
                                        ? const CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 3,
                                          )
                                        : (!hasPhoto
                                              ? const Icon(
                                                  Icons.person_rounded,
                                                  size: 54,
                                                  color: Colors.white,
                                                )
                                              : null),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFF4D6D),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // 2. NAMA PENGGUNA, @USERNAME & STATUS AKTIF
                          Text(
                            _userName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2D3142),
                            ),
                          ),
                          if (_username.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: '@$_username'),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Username @$_username disalin!',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: const Color(0xFFFF4D6D),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFFFCCD5),
                                  ),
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
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2EC4B6),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Aktif • $_city',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // 3. TAG MINAT KECIL
                          if (_selectedTags.isNotEmpty)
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

                          // 4. TIGA TOMBOL AKSI SEJAJAR
                          Row(
                            children: [
                              Expanded(
                                child: _buildQuickActionButton(
                                  icon: Icons.add_a_photo_rounded,
                                  label: _isUploadingPhoto
                                      ? 'Mengunggah...'
                                      : 'Pasang Foto',
                                  onTap: _pickAndUploadPhoto,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildQuickActionButton(
                                  icon: Icons.edit_rounded,
                                  label: 'Ubah Info',
                                  onTap: _showEditInfoSheet,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildQuickActionButton(
                                  icon: Icons.settings_rounded,
                                  label: 'Pengaturan',
                                  onTap: _openSettings,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // 5. KARTU TENTANG SAYA (BIO & IDENTITAS LENGKAP)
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
                                const Text(
                                  'Tentang Saya',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFFF4D6D),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildInfoRow(
                                  icon: Icons.alternate_email_rounded,
                                  label: 'Username',
                                  value: _username.isNotEmpty
                                      ? '@$_username'
                                      : '-',
                                ),
                                const Divider(
                                  height: 20,
                                  color: Color(0xFFFFF0F3),
                                ),
                                _buildInfoRow(
                                  icon: Icons.format_quote_rounded,
                                  label: 'Bio',
                                  value: _bio,
                                ),
                                const Divider(
                                  height: 20,
                                  color: Color(0xFFFFF0F3),
                                ),
                                _buildInfoRow(
                                  icon: Icons.location_on_outlined,
                                  label: 'Domisili',
                                  value: _city,
                                ),
                                const Divider(
                                  height: 20,
                                  color: Color(0xFFFFF0F3),
                                ),
                                _buildInfoRow(
                                  icon: Icons.cake_outlined,
                                  label: 'Usia & Gender',
                                  value: '$_age • $_gender',
                                ),
                                const Divider(
                                  height: 20,
                                  color: Color(0xFFFFF0F3),
                                ),
                                _buildInfoRow(
                                  icon: Icons.work_outline_rounded,
                                  label: 'Pekerjaan / Pendidikan',
                                  value: _job,
                                ),
                                const Divider(
                                  height: 20,
                                  color: Color(0xFFFFF0F3),
                                ),
                                _buildInfoRow(
                                  icon: Icons.favorite_border_rounded,
                                  label: 'Mencari',
                                  value: _lookingFor,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // 6. KARTU GALERI FOTO SAYA (MAKS 3 FOTO, URUT KIRI KE KANAN, FIFO)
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Galeri Foto',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFFFF4D6D),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Maks. 3 Foto (${_galleryPhotos.length}/3)',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: _isUploadingGallery
                                          ? null
                                          : _pickAndUploadGalleryPhoto,
                                      icon: _isUploadingGallery
                                          ? const SizedBox(
                                              width: 14,
                                              height: 14,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.add_photo_alternate_rounded,
                                              size: 16,
                                            ),
                                      label: Text(
                                        _isUploadingGallery
                                            ? 'Mengunggah...'
                                            : 'Tambah Foto',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFFF4D6D,
                                        ),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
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
                                        child: Container(
                                          height: 105,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF0F3),
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFFFFB3C1),
                                              style: BorderStyle.solid,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              13,
                                            ),
                                            child: hasSlotPhoto
                                                ? Stack(
                                                    fit: StackFit.expand,
                                                    children: [
                                                      Image.network(
                                                        slotUrl!,
                                                        fit: BoxFit.cover,
                                                      ),
                                                      Positioned(
                                                        bottom: 5,
                                                        left: 6,
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 6,
                                                                vertical: 2,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: Colors.black
                                                                .withValues(
                                                                  alpha: 0.55,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  8,
                                                                ),
                                                          ),
                                                          child: Text(
                                                            'Foto ${index + 1}',
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 9.5,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                : Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        Icons.image_outlined,
                                                        color:
                                                            const Color(
                                                              0xFFFF4D6D,
                                                            ).withValues(
                                                              alpha: 0.6,
                                                            ),
                                                        size: 24,
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        'Foto ${index + 1}',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              const Color(
                                                                0xFFFF4D6D,
                                                              ).withValues(
                                                                alpha: 0.7,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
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
                        ],
                      ),

                      // 7. TOMBOL LOG OUT DI BAGIAN PALING BAWAH
                      Padding(
                        padding: const EdgeInsets.only(top: 24, bottom: 12),
                        child: SizedBox(
                          width: 200,
                          child: ElevatedButton.icon(
                            onPressed: _showLogoutDialog,
                            icon: const Icon(Icons.logout_rounded, size: 19),
                            label: const Text(
                              'Log out',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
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
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF4D6D).withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFFF4D6D), size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2D3142),
              ),
            ),
          ],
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
