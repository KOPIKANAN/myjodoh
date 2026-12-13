import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:myjodoh/features/auth/presentation/pages/complete_profile_page.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../data/datasources/auth_remote_datasource.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authDatasource = AuthRemoteDatasource();
  bool _isLoading = false;
  bool _agreedToTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titlePadding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        actionsPadding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
        title: const Row(
          children: [
            Icon(Icons.verified_user_rounded, color: Color(0xFFFF4D6D)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Syarat, Ketentuan & Kebijakan Privasi Data',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D3142),
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 360,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Terakhir diperbarui: Desember 2026 • Berlaku untuk seluruh Pengguna Terdaftar Aplikasi MyJodoh\n',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                  ),
                ),
                const Text(
                  'DENGAN MEMBUAT AKUN, MENGAKSES, ATAU MENGGUNAKAN LAYANAN APLIKASI MYJODOH ("PLATFORM"), ANDA ("PENGGUNA") MENYATAKAN TELAH MEMBACA, MEMAHAMI, DAN MENYETUJUI SELURUH KETENTUAN HUKUM YANG TERCANTUM DALAM DOKUMEN PERJANJIAN INI TANPA PAKSAAN DARI PIHAK MANA PUN.\n\n'
                  'PASAL 1 — DEFINISI DAN RUANG LINGKUP PERSETUJUAN\n'
                  '1.1. "Data Pribadi" mencakup namun tidak terbatas pada nama lengkap, nama pengguna (@username), alamat surat elektronik (email), kata sandi terenkripsi, usia, jenis kelamin, domisili geografis, biografi singkat, preferensi minat, foto profil, foto galeri, serta riwayat interaksi dan percakapan di dalam Platform.\n'
                  '1.2. Persetujuan ini merupakan perjanjian yang sah dan mengikat secara hukum antara Pengguna dan Pengelola Platform MyJodoh sehubungan dengan penyetoran, penyimpanan, pemrosesan, serta pengelolaan Data Pribadi ke dalam infrastruktur basis data (database) resmi milik Platform.\n\n'
                  'PASAL 2 — PENYETORAN DAN PENYIMPANAN DATA KE DALAM DATABASE\n'
                  '2.1. Pengguna secara sadar, sukarela, dan eksplisit memberikan izin kepada Platform untuk mengumpulkan, mencatat, dan menyimpan seluruh informasi profil yang diinputkan saat proses pendaftaran maupun pembaruan profil ke dalam server database MyJodoh.\n'
                  '2.2. Kata sandi (password) Pengguna disimpan menggunakan algoritma kriptografi satu arah (hashing) sehingga tidak dapat dibaca dalam bentuk teks biasa oleh administrator maupun pihak internal mana pun.\n'
                  '2.3. Berkas media berupa foto profil dan maksimal 3 (tiga) foto galeri disimpan pada direktori penyimpanan server terdedikasi dan secara otomatis akan ditimpa atau dihapus secara permanen apabila Pengguna mengganti foto lama atau melebihi batas kuota penyimpanan yang ditetapkan.\n\n'
                  'PASAL 3 — JAMINAN KERAHASIAAN DAN LARANGAN PENYALAHGUNAAN DATA\n'
                  '3.1. Pengelola Platform menjamin secara penuh bahwa seluruh Data Pribadi yang disetorkan oleh Pengguna HANYA digunakan semata-mata untuk kepentingan operasional fitur inti aplikasi, yaitu pencocokan profil (discovery & matchmaking), komunikasi pesan instan (chat), komunitas, serta verifikasi autentikasi akun.\n'
                  '3.2. Platform TIDAK AKAN PERNAH menjual, menyewakan, memperdagangkan, membocorkan, atau memindahtangankan Data Pribadi Pengguna kepada pihak ketiga, broker data, agensi periklanan eksternal, maupun entitas komersial mana pun untuk tujuan yang menyimpang atau tidak wajar ("aneh-aneh").\n'
                  '3.3. Data Pengguna tidak akan digunakan untuk aktivitas penipuan, spam otomatis, pencurian identitas, manipulasi transaksi finansial, ataupun pemrofilan ilegal di luar ekosistem aplikasi MyJodoh.\n\n'
                  'PASAL 4 — KEWAJIBAN DAN ETIKA PENGGUNA\n'
                  '4.1. Pengguna bertanggung jawab penuh atas keaslian dan kebenaran data yang dimasukkan serta berjanji tidak menggunakan identitas palsu milik orang lain tanpa izin.\n'
                  '4.2. Pengguna dilarang mengunggah foto atau mengirimkan pesan yang mengandung unsur pornografi, ujaran kebencian, pelecehan, penipuan, maupun konten yang melanggar norma hukum yang berlaku di wilayah Negara Kesatuan Republik Indonesia.\n\n'
                  'PASAL 5 — HAK KENDALI DAN PENGHAPUSAN DATA OLEH PENGGUNA\n'
                  '5.1. Pengguna memiliki kendali penuh untuk mengubah informasi profil, mengganti foto, menghapus satu per satu gelembung pesan yang dikirimkan, maupun menghapus seluruh riwayat obrolan kapan saja melalui fitur yang tersedia di dalam aplikasi.\n\n'
                  'PASAL 6 — PENUTUP\n'
                  '6.1. Dengan menekan tombol "Saya Mengerti & Setuju" atau mencentang kotak persetujuan pada halaman pendaftaran, Pengguna mengakui bahwa seluruh poin di atas telah disetujui secara sadar demi kenyamanan dan keamanan bersama.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Color(0xFF4F5D75),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Tutup',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _agreedToTerms = true);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4D6D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Saya Mengerti & Setuju',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Centang persetujuan Syarat & Ketentuan terlebih dahulu ya!',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFFFF4D6D),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final cleanUsername = _usernameController.text
          .replaceAll('@', '')
          .trim()
          .toLowerCase();

      await _authDatasource.register(
        name: _nameController.text.trim(),
        username: cleanUsername,
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              CompleteProfilePage(initialUsername: cleanUsername),
        ),
      );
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

  @override
  Widget build(BuildContext context) {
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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_rounded,
                          size: 38,
                          color: Color(0xFFFF4D6D),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'MyJodoh',
                          style: TextStyle(
                            fontFamily: 'Pacifico',
                            fontSize: 32,
                            color: Color(0xFFFF4D6D),
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Buat Akun Baru',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Lengkapi data dirimu untuk memulai perjalanan cinta baru',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 32),
                    CustomTextField(
                      controller: _nameController,
                      label: 'Nama Lengkap',
                      hint: 'Masukkan nama panggilanmu',
                      prefixIcon: Icons.person_outline,
                      validator: (val) =>
                          Validators.validateRequired(val, 'Nama'),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _usernameController,
                      label: 'Username (@)',
                      hint: 'contoh: rey_21',
                      prefixIcon: Icons.alternate_email_rounded,
                      validator: (val) =>
                          Validators.validateRequired(val, 'Username'),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'nama@email.com',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      validator: Validators.validateEmail,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Minimal 6 karakter',
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      validator: Validators.validatePassword,
                    ),
                    const SizedBox(height: 16),

                    // CHECKBOX SYARAT & KETENTUAN (TERMS & CONDITIONS)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _agreedToTerms,
                            activeColor: const Color(0xFFFF4D6D),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            side: BorderSide(
                              color: Colors.grey.shade500,
                              width: 1.5,
                            ),
                            onChanged: (val) {
                              setState(() => _agreedToTerms = val ?? false);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: Colors.grey.shade700,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Saya telah membaca dan menyetujui ',
                                ),
                                TextSpan(
                                  text: 'Syarat & Ketentuan serta Kebijakan Privasi',
                                  style: const TextStyle(
                                    color: Color(0xFFFF4D6D),
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = _showTermsDialog,
                                ),
                                const TextSpan(
                                  text: ' terkait penyimpanan data diri ke dalam database.',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Daftar',
                      isLoading: _isLoading,
                      onPressed: _handleRegister,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Sudah punya akun? ',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            'Masuk',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFFFF4D6D),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
