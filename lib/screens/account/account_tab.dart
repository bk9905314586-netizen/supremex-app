import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import 'profile_screen.dart';
import 'my_matches_screen.dart';
import 'my_rewards_screen.dart';
import 'support_screen.dart';
import 'info_pages.dart';
import '../wallet/wallet_tab.dart';
import '../auth/language_screen.dart';

class AccountTab extends StatefulWidget {
  const AccountTab({super.key});

  @override
  State<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<AccountTab> {
  String username = 'vvbb';
  int matchesPlayed = 0;
  int totalKilled = 0;
  int amountWon = 0;
  bool pushEnabled = true;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseDatabase.instance.ref('users/$uid').onValue.listen((event) {
        final data = event.snapshot.value as Map?;
        if (data != null && mounted) {
          setState(() {
            username = data['username']?.toString() ?? 'vvbb';
            matchesPlayed = int.tryParse(data['matchesPlayed']?.toString() ?? '0') ?? 0;
            totalKilled = int.tryParse(data['totalKills']?.toString() ?? '0') ?? 0;
            amountWon = int.tryParse(data['amountWon']?.toString() ?? '0') ?? 0;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          // Circular Logo Avatar
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
            ),
            child: ClipOval(
              child: safeNetworkImage(
                '',
                fallbackAsset: 'assets/images/default_logo.png',
                width: 96,
                height: 96,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            username,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const Text(
            'Kyc Verified',
            style: TextStyle(color: AppColors.kycGreen, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),

          // Stats Box (Matches Played | Total Killed | Amount Won)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: _statCol('$matchesPlayed', 'Matches\nPlayed')),
                  const VerticalDivider(color: Colors.white54, width: 1),
                  Expanded(child: _statCol('$totalKilled', 'Total\nKilled')),
                  const VerticalDivider(color: Colors.white54, width: 1),
                  Expanded(child: _statCol('$amountWon', 'Amount\nWon', showCoin: true)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Menu Container
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                // Push Notification Switch Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications, color: Colors.white, size: 22),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'Push Notification',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Switch(
                        value: pushEnabled,
                        activeColor: const Color(0xFF2196F3),
                        onChanged: (v) => setState(() => pushEnabled = v),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white12, height: 1),
                _menuTile(Icons.account_circle, 'My Profile', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                }),
                _menuTile(Icons.account_balance_wallet, 'My Wallet', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('My Wallet')),
                        body: const WalletTab(),
                      ),
                    ),
                  );
                }),
                _menuTile(Icons.sports_esports, 'My Matches', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MyMatchesScreen()));
                }),
                _menuTile(Icons.shopping_bag, 'My Order', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SimpleEmptyScreen(title: 'My Order')));
                }),
                _menuTile(Icons.bar_chart_rounded, 'My Statistics', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SimpleEmptyScreen(title: 'My Statistics')));
                }),
                _menuTile(Icons.emoji_events, 'My Rewards', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MyRewardsScreen()));
                }),
                _menuTile(Icons.group_add, 'My Referrals', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SimpleEmptyScreen(title: 'My Referrals')));
                }),
                _menuTile(Icons.flag, 'Announcement', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementScreen()));
                }),
                _menuTile(Icons.help, 'App Tutorial', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SimpleEmptyScreen(title: 'App Tutorial')));
                }),
                _menuTile(Icons.info, 'About us', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutUsScreen()));
                }),
                _menuTile(Icons.headset_mic, 'Customer Support', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportScreen()));
                }),
                _menuTile(Icons.share, 'Share App', () {}),
                _menuTile(Icons.description, 'Terms & Conditions', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementScreen()));
                }),
                _menuTile(Icons.language, 'Change Language', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageScreen()));
                }),
                _menuTile(Icons.power_settings_new, 'Logout', () async {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, '/auth', (route) => false);
                  }
                }, isLast: true),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Version : 4 Footer Bar (Screenshot 9)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Center(
              child: Text(
                'Version : 4',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _statCol(String count, String label, {bool showCoin = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showCoin) ...[
              const Icon(Icons.monetization_on, color: Colors.amber, size: 18),
              const SizedBox(width: 5),
            ],
            Text(
              count,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700, height: 1.15),
        ),
      ],
    );
  }

  Widget _menuTile(IconData icon, String title, VoidCallback onTap, {bool isLast = false}) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Icon(icon, color: Colors.white, size: 22),
          title: Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          trailing: const Icon(Icons.chevron_right, color: Colors.white, size: 22),
        ),
        if (!isLast) const Divider(color: Colors.white12, height: 1),
      ],
    );
  }
}
