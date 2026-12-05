import 'dart:async';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';
import '../auth/language_screen.dart';
import '../earn_rank/earn_tab.dart';
import '../earn_rank/rank_tab.dart';
import '../wallet/wallet_tab.dart';
import '../account/account_tab.dart';
import '../account/support_screen.dart';
import 'home_tab.dart';

class SupremeTopBar extends StatelessWidget {
  final Map<String, dynamic> userData;
  final Map<String, dynamic> appSettings;
  final bool showGlobe;
  final VoidCallback onWalletTap;
  final VoidCallback onSupportTap;

  const SupremeTopBar({
    super.key,
    required this.userData,
    required this.appSettings,
    this.showGlobe = false,
    required this.onWalletTap,
    required this.onSupportTap,
  });

  @override
  Widget build(BuildContext context) {
    final username = (userData['username'] ?? 'Player').toString();
    final appName = (appSettings['appName'] ?? 'SUPREME X').toString();
    final avatarUrl = (userData['avatarUrl'] ?? '').toString();
    final deposited = double.tryParse((userData['deposited'] ?? 0).toString()) ?? 0.0;
    final winning = double.tryParse((userData['winning'] ?? 0).toString()) ?? 0.0;
    final total = deposited + winning;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white24, width: 1.2)),
            child: ClipOval(child: safeNetworkImage(avatarUrl)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(username, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)),
                Text(appName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          if (showGlobe)
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageSelectionScreen(fromSettings: true))),
              child: const Padding(padding: EdgeInsets.only(right: 10), child: Icon(Icons.language_rounded, color: Color(0xFF4A1FB8), size: 22)),
            ),
          GestureDetector(
            onTap: onSupportTap,
            child: const Padding(padding: EdgeInsets.only(right: 10), child: Icon(Iconsax.headphone5, color: Color(0xFF4A1FB8), size: 22)),
          ),
          GestureDetector(
            onTap: onWalletTap,
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(color: kBoxPurple, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  const Icon(Iconsax.wallet_25, color: Colors.white, size: 15),
                  const SizedBox(width: 6),
                  Text(total.toStringAsFixed(2), style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: SizedBox(height: 14, child: VerticalDivider(color: Colors.white38, width: 1))),
                  const Icon(Icons.add, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MainDashboard extends StatefulWidget {
  final String uid;
  const MainDashboard({super.key, required this.uid});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _tabIndex = 2;
  Map<String, dynamic> _userData = {};
  Map<String, dynamic> _appSettings = {};
  StreamSubscription? _userSub;
  StreamSubscription? _settingsSub;

  @override
  void initState() {
    super.initState();
    _userSub = dbRef.child('users/${widget.uid}').onValue.listen((event) {
      if (event.snapshot.exists && event.snapshot.value is Map && mounted) {
        setState(() => _userData = Map<String, dynamic>.from(event.snapshot.value as Map));
      }
    });
    _settingsSub = dbRef.child('app_settings').onValue.listen((event) {
      if (event.snapshot.exists && event.snapshot.value is Map && mounted) {
        setState(() => _appSettings = Map<String, dynamic>.from(event.snapshot.value as Map));
      }
    });
  }

  @override
  void dispose() {
    _userSub?.cancel();
    _settingsSub?.cancel();
    super.dispose();
  }

  void _openSupport() => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactUsScreen()));

  @override
  Widget build(BuildContext context) {
    final pages = [
      EarnTabScreen(userData: _userData, appSettings: _appSettings, onWalletTap: () => setState(() => _tabIndex = 3), onSupportTap: _openSupport),
      LeaderboardTabScreen(userData: _userData, appSettings: _appSettings, onWalletTap: () => setState(() => _tabIndex = 3), onSupportTap: _openSupport),
      HomeTabScreen(uid: widget.uid, userData: _userData, appSettings: _appSettings, onWalletTap: () => setState(() => _tabIndex = 3), onSupportTap: _openSupport),
      WalletTabScreen(uid: widget.uid, userData: _userData, appSettings: _appSettings, onSupportTap: _openSupport),
      AccountTabScreen(uid: widget.uid, userData: _userData, appSettings: _appSettings, onWalletTap: () => setState(() => _tabIndex = 3), onSupportTap: _openSupport),
    ];

    return Scaffold(
      backgroundColor: kBgBlack,
      body: SafeArea(child: pages[_tabIndex]),
      bottomNavigationBar: Container(
        height: 58,
        decoration: const BoxDecoration(
          color: kHeaderPurple,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(0, FontAwesomeIcons.percent, 'Earn', isFa: true),
            _navItem(1, Iconsax.ranking_15, 'Rank'),
            _navItem(2, Icons.home_rounded, 'Home'),
            _navItem(3, Iconsax.wallet_25, 'Wallet'),
            _navItem(4, Icons.manage_accounts_rounded, 'Account'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData icon, String label, {bool isFa = false}) {
    final selected = _tabIndex == idx;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _tabIndex = idx),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            isFa ? FaIcon(icon, size: 19, color: selected ? Colors.white : Colors.white54) : Icon(icon, size: 22, color: selected ? Colors.white : Colors.white54),
            if (selected) ...[
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
            ]
          ],
        ),
      ),
    );
  }
}
