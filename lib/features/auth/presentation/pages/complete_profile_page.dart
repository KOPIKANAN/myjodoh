import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/utils/validators.dart';
import '../../../../../core/widgets/custom_button.dart';
import '../../../../../core/widgets/custom_textfield.dart';
import '../../../discovery/presentation/pages/main_navigation_page.dart';
import '../../../profile/data/datasources/profile_remote_datasource.dart';
import '../../data/datasources/auth_remote_datasource.dart';

class CompleteProfilePage extends StatefulWidget {
  final String? initialUsername;

  const CompleteProfilePage({super.key, this.initialUsername});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _cityController = TextEditingController();
  final _bioController = TextEditingController();
  final _authDatasource = AuthRemoteDatasource();
  final _profileDatasource = ProfileRemoteDatasource();
  final _picker = ImagePicker();

  bool _isLoading = false;
  bool _isUploadingPhoto = false;
  String? _photoUrl;

  String _selectedGender = 'Pria';
  DateTime? _birthDate;

  final List<String> _availableInterests = [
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
  final Set<String> _selectedInterests = {'Kopi', 'Traveling'};

  @override
  void initState() {
    super.initState();
    if (widget.initialUsername != null && widget.initialUsername!.isNotEmpty) {
      _usernameController.text = widget.initialUsername!.replaceAll('@', '');
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    super.dispose();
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
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingPhoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red.shade600,
        ),
      );
    }
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 21, now.month, now.day),
      firstDate: DateTime(1970),
      lastDate: DateTime(now.year - 17, now.month, now.day),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF4D6D),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2D3142),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  String _formatBirthDate() {
    if (_birthDate == null) return 'Pilih tanggal lahir';
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${_birthDate!.day} ${months[_birthDate!.month - 1]} ${_birthDate!.year}';
  }

  int _calculateAge() {
    if (_birthDate == null) return 20;
    final now = DateTime.now();
    int age = now.year - _birthDate!.year;
    if (now.month < _birthDate!.month ||
        (now.month == _birthDate!.month && now.day < _birthDate!.day)) {
      age--;
    }
    return age;
  }

  Future<void> _handleSaveProfile() async {
    if (_formKey.currentState!.validate()) {
      if (_birthDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih tanggal lahir kamu dulu ya!'),
            backgroundColor: Color(0xFFFF4D6D),
          ),
        );
        return;
      }

      if (_selectedInterests.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal 1 minat kamu ya!'),
            backgroundColor: Color(0xFFFF4D6D),
          ),
        );
        return;
      }

      setState(() => _isLoading = true);
      try {
        await _authDatasource.completeProfile(
          username: _usernameController.text
              .replaceAll('@', '')
              .trim()
              .toLowerCase(),
          age: _calculateAge(),
          gender: _selectedGender,
          city: _cityController.text.trim(),
          bio: _bioController.text.trim(),
          interests: _selectedInterests.toList(),
        );

        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const MainNavigationPage(showTutorial: true),
          ),
          (route) => false,
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red.shade600,
          ),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photoUrl != null && _photoUrl!.isNotEmpty;

    return Scaffold(
      body: Container(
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
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Lengkapi Profilmu',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Bantu orang lain mengenal dirimu lebih dekat',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 1. Foto Profil (Langsung Upload ke Backend)
                  Center(
                    child: GestureDetector(
                      onTap: _pickAndUploadPhoto,
                      child: Stack(
                        children: [
                          Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFFF4D6D),
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF4D6D)
                                      .withValues(alpha: 0.15),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: _isUploadingPhoto
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                        color: Color(0xFFFF4D6D),
                                        strokeWidth: 2.8,
                                      ),
                                    )
                                  : hasPhoto
                                  ? Image.network(
                                      _photoUrl!,
                                      fit: BoxFit.cover,
                                      width: 110,
                                      height: 110,
                                    )
                                  : Icon(
                                      Icons.person_rounded,
                                      size: 54,
                                      color: Colors.grey.shade400,
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF4D6D),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2. Username (@)
                  CustomTextField(
                    controller: _usernameController,
                    label: 'Username (@)',
                    hint: 'contoh: rey_21',
                    prefixIcon: Icons.alternate_email_rounded,
                    validator: (val) =>
                        Validators.validateRequired(val, 'Username'),
                  ),
                  const SizedBox(height: 18),

                  // 3. Pilihan Jenis Kelamin
                  const Text(
                    'Saya adalah',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _buildGenderOption('Pria', Icons.male)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildGenderOption('Wanita', Icons.female),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 4. Tanggal Lahir
                  const Text(
                    'Tanggal Lahir',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickBirthDate,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.grey.shade400,
                          width: 1.4,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cake_outlined,
                            color: Color(0xFFFF4D6D),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _formatBirthDate(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: _birthDate == null
                                  ? Colors.grey.shade600
                                  : const Color(0xFF2D3142),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 5. Kota Domisili
                  CustomTextField(
                    controller: _cityController,
                    label: 'Kota Domisili',
                    hint: 'Contoh: Surabaya',
                    prefixIcon: Icons.location_on_outlined,
                    validator: (val) =>
                        Validators.validateRequired(val, 'Kota'),
                  ),
                  const SizedBox(height: 16),

                  // 6. Bio Singkat
                  CustomTextField(
                    controller: _bioController,
                    label: 'Bio Singkat',
                    hint: 'Ceritakan sedikit tentang dirimu...',
                    prefixIcon: Icons.edit_note_rounded,
                    validator: (val) => Validators.validateRequired(val, 'Bio'),
                  ),
                  const SizedBox(height: 20),

                  // 7. Minat & Hobi
                  const Text(
                    'Minat & Hobi',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _availableInterests.map((interest) {
                      final isSelected = _selectedInterests.contains(interest);
                      return FilterChip(
                        label: Text(interest),
                        selected: isSelected,
                        showCheckmark: false,
                        backgroundColor: Colors.white,
                        selectedColor: const Color(0xFFFF4D6D),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF2D3142),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFFFF4D6D)
                                : Colors.grey.shade300,
                          ),
                        ),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedInterests.add(interest);
                            } else {
                              _selectedInterests.remove(interest);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 30),

                  CustomButton(
                    text: 'Mulai Cari Jodoh',
                    isLoading: _isLoading,
                    onPressed: _handleSaveProfile,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderOption(String label, IconData icon) {
    final isSelected = _selectedGender == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF4D6D) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF4D6D) : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFFFF4D6D),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : const Color(0xFF2D3142),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
