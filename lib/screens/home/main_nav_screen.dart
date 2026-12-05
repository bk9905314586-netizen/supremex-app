import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import 'home_tab.dart';
import '../wallet/wallet_tab.dart';
import '../wallet/add_money_screen.dart';
import '../earn_rank/earn_tab.dart';
import '../earn_rank/rank_tab.dart';
import '../account/account_tab.dart';
import '../account/support_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 2; // Default Home Tab (Center)

  String appName = 'SUPREME X';
  String appLogoUrl = '';
  String username = 'vvbb';
  double totalBalance = 0.0;

  @override
  void initState() {
    super.initState();
    _listenConfigAndUser();
  }

  void _listenConfigAndUser() {
    // Admin Panel App Branding Listener
    FirebaseDatabase.instance.ref('app_config').onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null && mounted) {
        setState(() {
          appName = data['appName']?.toString() ?? 'SUPREME X';
          appLogoUrl = data['appLogo']?.toString() ?? '';
        });
      }
    });

    // User Data & Wallet Balance Listener
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseDatabase.instance.ref('users/$uid').onValue.listen((event) {
        final data = event.snapshot.value as Map?;
        if (data != null && mounted) {
          setState(() {
            username = data['username']?.toString() ?? 'Player';
            final dep = double.tryParse(data['depositBalance']?.toString() ?? '0') ?? 0;
            final win = double.tryParse(data['winningBalance']?.toString() ?? '0') ?? 0;
            totalBalance = dep + win;
          });
        }
      });
    }
  }

  void switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const EarnTab(),
      const RankTab(),
      HomeTab(onSwitchTab: switchTab),
      const WalletTab(),
      const AccountTab(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: AppColors.background,
            child: Row(
              children: [
                // Circular Avatar / Admin App Logo
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryPurple, width: 1.5),
                  ),
                  child: ClipOval(
                    child: safeNetworkImage(
                      appLogoUrl,
                      fallbackAsset: 'assets/images/default_logo.png',
                      width: 42,
                      height: 42,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Username & Admin App Name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Support Headset Icon
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SupportScreen()),
                    );
                  },
                  icon: const Icon(
                    Icons.headset_mic_rounded,
                    color: Color(0xFF4A148C),
                    size: 28,
                  ),
                ),
                // Wallet Balance Pill (0.00 | +)
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddMoneyScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5E17EB),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance_wallet, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          totalBalance.toStringAsFixed(2),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text('|', style: TextStyle(color: Colors.white54, fontSize: 16)),
                        ),
                        const Icon(Icons.add, color: Colors.white, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        height: 68,
        decoration: BoxDecoration(
          color: const Color(0xFF170533),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
          border: Border(
            top: BorderSide(color: AppColors.primaryPurple.withOpacity(0.5), width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(0, Icons.percent_rounded, 'Earn'),
            _navItem(1, Icons.leaderboard_rounded, 'Rank'),
            _navItem(2, Icons.home_rounded, 'Home'),
            _navItem(3, Icons.account_balance_wallet_rounded, 'Wallet'),
            _navItem(4, Icons.manage_accounts_rounded, 'Account'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: active ? Colors.white : Colors.white54,
              size: active ? 28 : 25,
            ),
            if (active) ...[
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
