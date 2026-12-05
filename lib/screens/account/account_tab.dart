import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax/iconsax.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../auth/language_screen.dart';
import '../auth/welcome_screen.dart';
import '../home/main_nav_screen.dart';
import '../wallet/transactions_screen.dart';
import 'profile_screen.dart';
import 'my_matches_screen.dart';
import 'my_rewards_screen.dart';
import 'info_pages.dart';

class AccountTabScreen extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> userData;
  final Map<String, dynamic> appSettings;
  final VoidCallback onWalletTap;
  final VoidCallback onSupportTap;

  const AccountTabScreen({super.key, required this.uid, required this.userData, required this.appSettings, required this.onWalletTap, required this.onSupportTap});

  @override
  State<AccountTabScreen> createState() => _AccountTabScreenState();
}

class _AccountTabScreenState extends State<AccountTabScreen> {
  bool _pushNotif = true;

  @override
  Widget build(BuildContext context) {
    final username = (widget.userData['username'] ?? 'Player').toString();
    final avatarUrl = (widget.userData['avatarUrl'] ?? '').toString();
    final played = (widget.userData['matchesPlayed'] ?? 0).toString();
    final killed = (widget.userData['totalKilled'] ?? 0).toString();
    final won = (widget.userData['winning'] ?? 0).toString();

    return Column(
      children: [
        SupremeTopBar(userData: widget.userData, appSettings: widget.appSettings, showGlobe: true, onWalletTap: widget.onWalletTap, onSupportTap: widget.onSupportTap),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(
              children: [
                Container(width: 82, height: 82, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2.2)), child: ClipOval(child: safeNetworkImage(avatarUrl))),
                const SizedBox(height: 8),
                Text(username, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                const Text('Kyc Verified', style: TextStyle(color: Color(0xFF4CAF50), fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    children: [
                      Expanded(child: _statCol(played, 'Matches\nPlayed')),
                      Container(width: 1, height: 38, color: Colors.white30),
                      Expanded(child: _statCol(killed, 'Total\nKilled')),
                      Container(width: 1, height: 38, color: Colors.white30),
                      Expanded(
                        child: Column(
                          children: [
                            Row(mainAxisAlignment: MainAxisAlignment.center, children: [const GoldCoinIcon(size: 14), const SizedBox(width: 4), Text(won, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))]),
                            const SizedBox(height: 3),
                            const Text('Amount\nWon', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Column(
                    children: [
                      Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        color: kCardPurple,
                        child: Row(
                          children: [
                            const Icon(Icons.notifications, color: Colors.white, size: 19),
                            const SizedBox(width: 14),
                            const Expanded(child: Text('Push Notification', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold))),
                            Switch(value: _pushNotif, activeColor: const Color(0xFF2196F3), onChanged: (v) => setState(() => _pushNotif = v)),
                          ],
                        ),
                      ),
                      _menuItem(Icons.account_circle, 'My Profile', () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyProfileScreen(uid: widget.uid, userData: widget.userData)))),
                      _menuItem(Iconsax.wallet_25, 'My Wallet', widget.onWalletTap),
                      _menuItem(Icons.sports_esports, 'My Matches', () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyMatchesScreen(uid: widget.uid, initialTab: 1)))),
                      _menuItem(Icons.shopping_cart, 'My Order', () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionsHistoryScreen(uid: widget.uid)))),
                      _menuItem(Icons.bar_chart_rounded, 'My Statistics', () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyMatchesScreen(uid: widget.uid, initialTab: 2)))),
                      _menuItem(Icons.card_giftcard, 'My Rewards', () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyRewardsScreen(uid: widget.uid)))),
                      _menuItem(Icons.groups_rounded, 'My Referrals', () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyReferralsScreen(uid: widget.uid)))),
                      _menuItem(Icons.flag_rounded, 'Announcement', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementScreen()))),
                      _menuItem(Icons.help_rounded, 'App Tutorial', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppTutorialScreen()))),
                      _menuItem(Icons.info_rounded, 'About us', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutUsScreen()))),
                      _menuItem(Iconsax.headphone5, 'Customer Support', widget.onSupportTap),
                      _menuItem(Icons.share, 'Share App', () => showAppToast(context, 'Share your username as Promo Code!')),
                      _menuItem(Icons.assignment_rounded, 'Terms & Conditions', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsConditionsScreen()))),
                      _menuItem(Icons.language, 'Change Language', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageSelectionScreen(fromSettings: true)))),
                      _menuItem(Icons.power_settings_new_rounded, 'Logout', () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.remove('user_uid');
                        if (!mounted) return;
                        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const OnboardingSliderScreen()), (_) => false);
                      }, isLast: true),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 7), color: kCardPurple, child: const Center(child: Text('Version : 4', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)))),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCol(String numVal, String label) {
    return Column(children: [Text(numVal, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)), const SizedBox(height: 3), Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold))]);
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap, {bool isLast = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 45,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: kCardPurple, border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFF0B021A), width: 1.5))),
        child: Row(children: [Icon(icon, color: Colors.white, size: 19), const SizedBox(width: 14), Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold))), const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 20)]),
      ),
    );
  }
}
