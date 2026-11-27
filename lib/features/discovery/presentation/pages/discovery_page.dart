import 'package:flutter/material.dart';

import '../../domain/entities/candidate_profile.dart';

class DiscoveryPage extends StatefulWidget {
  final bool initialShowTutorial;

  const DiscoveryPage({super.key, this.initialShowTutorial = false});

  @override
  State<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<DiscoveryPage> {
  final List<CandidateProfile> _initialCandidates = const [
    CandidateProfile(
      id: '1',
      name: 'Nadia Putri',
      age: 22,
      city: 'Surabaya',
      distance: '2 km darimu',
      bio: 'Suka kopi susu gula aren, jalan sore, dan ngobrolin film indie.',
      interests: ['Kopi ☕', 'Film 🎬', 'Traveling ✈️'],
      cardColor: Color(0xFFFF758F),
      isMutualLike: true,
    ),
    CandidateProfile(
      id: '2',
      name: 'Clarissa Wijaya',
      age: 21,
      city: 'Sidoarjo',
      distance: '5 km darimu',
      bio: 'Mahasiswi desain yang hobi cari kuliner hidden gem di akhir pekan.',
      interests: ['Kuliner 🍜', 'Seni 🎨', 'Fotografi 📷'],
      cardColor: Color(0xFFFF8FA3),
      isMutualLike: false,
    ),
    CandidateProfile(
      id: '3',
      name: 'Alya Rahma',
      age: 23,
      city: 'Surabaya',
      distance: '3 km darimu',
      bio: 'Pecinta kucing, buku fiksi, dan playlist musik akustik malam hari.',
      interests: ['Buku 📚', 'Musik 🎵', 'Kopi ☕'],
      cardColor: Color(0xFFFF4D6D),
      isMutualLike: true,
    ),
  ];

  late List<CandidateProfile> _candidates;
  double _dragDx = 0.0;
  bool _isDragging = false;
  late bool _showTutorial;

  @override
  void initState() {
    super.initState();
    _candidates = List.from(_initialCandidates);
    _showTutorial = widget.initialShowTutorial;
  }

  void _resetCandidates() {
    setState(() {
      _candidates = List.from(_initialCandidates);
      _dragDx = 0.0;
    });
  }

  void _onPanStart(DragStartDetails details) {
    setState(() => _isDragging = true);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragDx += details.delta.dx;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() => _isDragging = false);
    if (_dragDx > 100) {
      _swipeRight();
    } else if (_dragDx < -100) {
      _swipeLeft();
    } else {
      setState(() => _dragDx = 0.0);
    }
  }

  void _swipeLeft() {
    if (_candidates.isEmpty) return;
    setState(() {
      _candidates.removeAt(0);
      _dragDx = 0.0;
    });
  }

  void _swipeRight() {
    if (_candidates.isEmpty) return;
    final likedUser = _candidates.first;
    setState(() {
      _candidates.removeAt(0);
      _dragDx = 0.0;
    });

    if (likedUser.isMutualLike) {
      _showMatchDialog(likedUser);
    }
  }

  void _showMatchDialog(CandidateProfile matchedUser) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Color(0xFFFFE5EC)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.favorite_rounded,
                color: Color(0xFFFF4D6D),
                size: 56,
              ),
              const SizedBox(height: 12),
              const Text(
                "It's a Match!",
                style: TextStyle(
                  fontFamily: 'Pacifico',
                  fontSize: 32,
                  color: Color(0xFFFF4D6D),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kamu dan ${matchedUser.name} saling menyukai!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3142),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF4D6D),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Kirim Pesan Sekarang',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Lanjut Cari Teman',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // LAYER UTAMA HALAMAN DISCOVERY
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.55, 1.0],
              colors: [Colors.white, Color(0xFFFFE5EC), Color(0xFFFFCCD5)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header Logo Rata Kiri + Tombol Bantuan (?) di Kanan
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.favorite_rounded,
                            color: Color(0xFFFF4D6D),
                            size: 28,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'MyJodoh',
                            style: TextStyle(
                              fontFamily: 'Pacifico',
                              fontSize: 26,
                              color: Color(0xFFFF4D6D),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => setState(() => _showTutorial = true),
                        tooltip: 'Cara Penggunaan',
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFF4D6D)
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          child: const Icon(
                            Icons.question_mark_rounded,
                            size: 18,
                            color: Color(0xFFFF4D6D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Area Kartu Swipe Lurus Kanan-Kiri
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: _candidates.isEmpty
                        ? _buildEmptyState()
                        : Stack(
                            alignment: Alignment.center,
                            children: [
                              if (_candidates.length > 1)
                                Transform.scale(
                                  scale: 0.95,
                                  child: _buildProfileCard(
                                    _candidates[1],
                                    false,
                                  ),
                                ),
                              GestureDetector(
                                onPanStart: _onPanStart,
                                onPanUpdate: _onPanUpdate,
                                onPanEnd: _onPanEnd,
                                child: AnimatedContainer(
                                  duration: _isDragging
                                      ? Duration.zero
                                      : const Duration(milliseconds: 220),
                                  curve: Curves.easeOut,
                                  transform: Matrix4.translationValues(
                                    _dragDx,
                                    0,
                                    0,
                                  ),
                                  child: _buildProfileCard(
                                    _candidates[0],
                                    true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                // Tombol Aksi di Bawah dengan Keterangan Jelas
                Padding(
                  padding: const EdgeInsets.only(bottom: 16, top: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildActionButton(
                        icon: Icons.close_rounded,
                        label: 'Lewati',
                        color: Colors.grey.shade700,
                        size: 60,
                        iconSize: 30,
                        onTap: _swipeLeft,
                      ),
                      const SizedBox(width: 44),
                      _buildActionButton(
                        icon: Icons.favorite_rounded,
                        label: 'Suka',
                        color: const Color(0xFFFF4D6D),
                        size: 64,
                        iconSize: 32,
                        onTap: _swipeRight,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // LAYER TUTORIAL OVERLAY GELAP (ALA TUTORIAL GAME)
        if (_showTutorial) _buildTutorialOverlay(),
      ],
    );
  }

  Widget _buildTutorialOverlay() {
    return Positioned.fill(
      child: AbsorbPointer(
        absorbing: false,
        child: Material(
          color: Colors.black.withValues(alpha: 0.80),
          child: SafeArea(
            child: Stack(
              children: [
                // TOMBOL X TEGAS DI KANAN ATAS (SATU-SATUNYA CARA MENUTUP)
                Positioned(
                  top: 16,
                  right: 20,
                  child: GestureDetector(
                    onTap: () => setState(() => _showTutorial = false),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFF4D6D),
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF2D3142),
                        size: 28,
                      ),
                    ),
                  ),
                ),

                // KONTEN PETUNJUK GANTUNG DI TENAH LAYAR
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF4D6D),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'CARA MENCARI TEMAN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Petunjuk Kiri vs Kanan Berdampingan
                        Row(
                          children: [
                            // Geser Kiri
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.35),
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.arrow_back_rounded,
                                        color: Colors.redAccent,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'GESER KIRI',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Untuk melewati\nprofil ini',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Geser Kanan
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF4D6D)
                                      .withValues(alpha: 0.28),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFFF758F),
                                    width: 1.8,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFF4D6D),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'GESER KANAN',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Jika kamu suka &\ntertarik kenalan',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.favorite_rounded,
                                color: Color(0xFFFF758F),
                                size: 22,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Jika kalian saling geser kanan, kalian akan langsung Match & bisa mulai chat!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Tekan tombol X di pojok kanan atas untuk mulai',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(CandidateProfile profile, bool isTopCard) {
    final likeOpacity = isTopCard ? (_dragDx / 90).clamp(0.0, 1.0) : 0.0;
    final nopeOpacity = isTopCard ? (-_dragDx / 90).clamp(0.0, 1.0) : 0.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    profile.cardColor.withValues(alpha: 0.75),
                    profile.cardColor,
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.person_rounded,
                  size: 150,
                  color: Colors.white.withValues(alpha: 0.45),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.45, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.82),
                  ],
                ),
              ),
            ),
            if (likeOpacity > 0)
              Positioned(
                top: 28,
                left: 22,
                child: Opacity(
                  opacity: likeOpacity,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite, color: Colors.white, size: 22),
                        SizedBox(width: 6),
                        Text(
                          'SUKA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (nopeOpacity > 0)
              Positioned(
                top: 28,
                right: 22,
                child: Opacity(
                  opacity: nopeOpacity,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.close, color: Colors.white, size: 22),
                        SizedBox(width: 6),
                        Text(
                          'LEWATI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${profile.age}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFFFFCCD5),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${profile.city} • ${profile.distance}',
                        style: const TextStyle(
                          color: Color(0xFFFFCCD5),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    profile.bio,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: profile.interests.map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required double size,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: iconSize),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.favorite_border_rounded,
          size: 72,
          color: Color(0xFFFF4D6D),
        ),
        const SizedBox(height: 16),
        const Text(
          'Semua profil sudah dilihat!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D3142),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Cek kembali nanti untuk menemukan teman barumu',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 22),
        ElevatedButton.icon(
          onPressed: _resetCandidates,
          icon: const Icon(Icons.refresh_rounded, size: 20),
          label: const Text(
            'Muat Ulang Profil',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF4D6D),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}
