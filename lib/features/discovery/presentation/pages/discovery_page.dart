import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/entities/candidate_profile.dart';

class DiscoveryPage extends StatefulWidget {
  const DiscoveryPage({super.key});

  @override
  State<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<DiscoveryPage> {
  final List<CandidateProfile> _candidates = [
    const CandidateProfile(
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
    const CandidateProfile(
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
    const CandidateProfile(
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

  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  void _onPanStart(DragStartDetails details) {
    setState(() => _isDragging = true);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() => _isDragging = false);
    if (_dragOffset.dx > 110) {
      _swipeRight();
    } else if (_dragOffset.dx < -110) {
      _swipeLeft();
    } else {
      setState(() => _dragOffset = Offset.zero);
    }
  }

  void _swipeLeft() {
    if (_candidates.isEmpty) return;
    setState(() {
      _candidates.removeAt(0);
      _dragOffset = Offset.zero;
    });
  }

  void _swipeRight() {
    if (_candidates.isEmpty) return;
    final likedUser = _candidates.first;
    setState(() {
      _candidates.removeAt(0);
      _dragOffset = Offset.zero;
    });

    if (likedUser.isMutualLike) {
      _showMatchDialog(likedUser);
    }
  }

  void _showMatchDialog(CandidateProfile matchedUser) {
    showDialog(
      context: context,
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
                  'Lanjut Cari Pasangan',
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
        child: Column(
          children: [
            // Header Logo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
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
            ),

            // Area Tumpukan Kartu Swipe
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
                              scale: 0.94,
                              child: _buildProfileCard(_candidates[1], false),
                            ),
                          GestureDetector(
                            onPanStart: _onPanStart,
                            onPanUpdate: _onPanUpdate,
                            onPanEnd: _onPanEnd,
                            child: AnimatedContainer(
                              duration: _isDragging
                                  ? Duration.zero
                                  : const Duration(milliseconds: 250),
                              transform: Matrix4.identity()
                                ..translateByDouble(
                                  _dragOffset.dx,
                                  _dragOffset.dy,
                                  0,
                                  1,
                                )
                                ..rotateZ(_dragOffset.dx * 0.0008 * pi),
                              child: _buildProfileCard(_candidates[0], true),
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            // Tombol Aksi Pass & Like di Bawah
            Padding(
              padding: const EdgeInsets.only(bottom: 20, top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildActionButton(
                    icon: Icons.close_rounded,
                    color: Colors.grey.shade600,
                    size: 62,
                    iconSize: 32,
                    onTap: _swipeLeft,
                  ),
                  const SizedBox(width: 32),
                  _buildActionButton(
                    icon: Icons.favorite_rounded,
                    color: const Color(0xFFFF4D6D),
                    size: 68,
                    iconSize: 34,
                    onTap: _swipeRight,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(CandidateProfile profile, bool isTopCard) {
    final likeOpacity = isTopCard
        ? (_dragOffset.dx / 100).clamp(0.0, 1.0)
        : 0.0;
    final nopeOpacity = isTopCard
        ? (-_dragOffset.dx / 100).clamp(0.0, 1.0)
        : 0.0;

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
            // Background Foto / Ilustrasi Profil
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

            // Overlay Gradasi Hitam di Bawah agar Teks Terbaca Jelas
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

            // Stempel LIKE saat geser kanan
            if (likeOpacity > 0)
              Positioned(
                top: 32,
                left: 24,
                child: Opacity(
                  opacity: likeOpacity,
                  child: Transform.rotate(
                    angle: -0.25,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.greenAccent, width: 3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'LIKE',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Stempel NOPE saat geser kiri
            if (nopeOpacity > 0)
              Positioned(
                top: 32,
                right: 24,
                child: Opacity(
                  opacity: nopeOpacity,
                  child: Transform.rotate(
                    angle: 0.25,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.redAccent, width: 3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'NOPE',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Informasi Nama, Umur, Kota, Bio & Minat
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
    required Color color,
    required double size,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
          'Cek kembali nanti untuk menemukan jodoh barumu',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
