import 'package:flutter/material.dart';

import '../../../auth/presentation/pages/login_page.dart';
import '../../../chat/presentation/pages/matches_list_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import 'discovery_page.dart';

class MainNavigationPage extends StatefulWidget {
  final bool showTutorial;
  final bool isGuest;

  const MainNavigationPage({
    super.key,
    this.showTutorial = false,
    this.isGuest = false,
  });

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;
  int _chatRefreshTrigger = 0;

  void _goToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DiscoveryPage(
        initialShowTutorial: widget.showTutorial,
        isGuest: widget.isGuest,
      ),
      if (!widget.isGuest) ...[
        MatchesListPage(key: ValueKey(_chatRefreshTrigger)),
        const ProfilePage(),
      ],
    ];

    return Scaffold(
      body: widget.isGuest
          ? pages[0]
          : IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF4D6D).withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (widget.isGuest && index != 0) {
              _goToLogin();
              return;
            }
            setState(() {
              _currentIndex = index;
              if (index == 1) {
                _chatRefreshTrigger++;
              }
            });
          },
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xFFFF4D6D),
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.local_fire_department_outlined),
              activeIcon: Icon(Icons.local_fire_department_rounded),
              label: 'Discover',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              activeIcon: Icon(Icons.chat_bubble_rounded),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
