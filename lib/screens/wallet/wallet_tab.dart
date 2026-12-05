import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iconsax/iconsax.dart';
import '../../core/app_colors.dart';
import '../home/main_nav_screen.dart';
import 'add_money_screen.dart';
import 'withdraw_screen.dart';
import 'transactions_screen.dart';

class WalletTabScreen extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> userData;
  final Map<String, dynamic> appSettings;
  final VoidCallback onSupportTap;

  const WalletTabScreen({super.key, required this.uid, required this.userData, required this.appSettings, required this.onSupportTap});

  @override
  State<WalletTabScreen> createState() => _WalletTabScreenState();
}

class _WalletTabScreenState extends State<WalletTabScreen> with SingleTickerProviderStateMixin {
  int _tutorialStep = 0;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.90, end: 1.12).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _checkTutorial();
  }

  Future<void> _checkTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('wallet_tutorial_seen') ?? false;
    if (!seen && mounted) setState(() => _tutorialStep = 1);
  }

  Future<void> _advanceTutorial() async {
    if (_tutorialStep == 1) {
      setState(() => _tutorialStep = 2);
    } else if (_tutorialStep == 2) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('wallet_tutorial_seen', true);
      if (mounted) setState(() => _tutorialStep = 0);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deposited = double.tryParse((widget.userData['deposited'] ?? 0).toString()) ?? 0.0;
    final winning = double.tryParse((widget.userData['winning'] ?? 0).toString()) ?? 0.0;
    final earnings = (widget.userData['earnings'] ?? 0).toString();
    final payouts = (widget.userData['payouts'] ?? 0).toString();
    final total = deposited + winning;

    return Stack(
      children: [
        Column(
          children: [
            SupremeTopBar(userData: widget.userData, appSettings: widget.appSettings, onWalletTap: () {}, onSupportTap: widget.onSupportTap),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  children: [
                    _walletRow(label: 'Total Balance', value: total.toStringAsFixed(2), btnText: 'Transactions', onBtnTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionsHistoryScreen(uid: widget.uid)))),
                    const Divider(color: Colors.white12, height: 22),
                    _walletRow(label: 'Deposited', value: deposited.toStringAsFixed(2), btnText: 'Add Coins', onBtnTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddMoneyScreen(uid: widget.uid, appSettings: widget.appSettings)))),
                    const Divider(color: Colors.white12, height: 22),
                    _walletRow(label: 'Winning', value: winning.toStringAsFixed(2), btnText: 'Withdraw', onBtnTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WithdrawMoneyScreen(uid: widget.uid, winningBalance: winning)))),
                    const Divider(color: Colors.white12, height: 22),
                    _walletRow(label: 'Earnings', value: earnings),
                    const Divider(color: Colors.white12, height: 22),
                    _walletRow(label: 'Payouts', value: payouts),
                    const SizedBox(height: 16),
                    const Text('Only winnings can be redeemed.', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 2),
                    const Text('Fast Withdrawals, Processed Within 24 Hours!', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (_tutorialStep > 0)
          GestureDetector(
            onTap: _advanceTutorial,
            child: Container(
              color: Colors.black.withOpacity(0.76),
              child: Stack(
                children: [
                  Positioned(
                    right: 16,
                    top: _tutorialStep == 1 ? 128 : 196,
                    child: ScaleTransition(
                      scale: _pulseAnim,
                      child: Container(
                        width: 158,
                        height: 158,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: kAccentPurple.withOpacity(0.32)),
                        child: Center(
                          child: Container(
                            width: 126,
                            height: 36,
                            decoration: BoxDecoration(color: kBoxPurple, borderRadius: BorderRadius.circular(10)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Iconsax.wallet_25, color: Colors.white, size: 15),
                                const SizedBox(width: 6),
                                Text(_tutorialStep == 1 ? 'Add Coins' : 'Withdraw', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    top: 395,
                    child: Text(_tutorialStep == 1 ? 'Tap here to add points in wallet' : 'Tap here to withdraw points from wallet', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _walletRow({required String label, required String value, String? btnText, VoidCallback? onBtnTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
            const SizedBox(height: 3),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
          ],
        ),
        if (btnText != null)
          SizedBox(
            width: 126,
            height: 35,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kBoxPurple, padding: const EdgeInsets.symmetric(horizontal: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: onBtnTap,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Iconsax.wallet_25, color: Colors.white, size: 14),
                  const SizedBox(width: 6),
                  Text(btnText, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
