import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Simulasi loading / pengecekan token selama 2 detik
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // TODO: Nanti di sini kita hubungkan ke AuthBloc/Provider untuk cek status login.
    // Untuk sementara, kita arahkan ke halaman Login dulu:
    // Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Warna background khas dating app (bisa disesuaikan dengan tema)
      backgroundColor: const Color(0xFFFF4D6D),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ganti Icon ini dengan Image.asset('assets/images/logo.png') jika sudah ada
            const Icon(Icons.favorite_rounded, size: 90, color: Colors.white),
            const SizedBox(height: 16),
            const Text(
              'MyJodoh',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 32),
            // Indikator loading kecil di bawah logo
            const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            ),
          ],
        ),
      ),
    );
  }
}
