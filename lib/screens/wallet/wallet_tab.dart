import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/app_colors.dart';
import 'add_money_screen.dart';
import 'withdraw_screen.dart';
import 'transactions_screen.dart';

class WalletTab extends StatefulWidget {
  const WalletTab({super.key});

  @override
  State<WalletTab> createState() => _WalletTabState();
}

class _WalletTabState extends State<WalletTab> {
  double deposited = 0.0;
  double winning = 0.0;
  int earnings = 0;
  int payouts = 0;
  bool showTutorialOverlay = false;

  @override
  void initState() {
    super.initState();
    _checkFirstTimeHint();
    _listenWallet();
  }

  Future<void> _checkFirstTimeHint() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('seen_wallet_hint') ?? false;
    if (!seen && mounted) {
      setState(() => showTutorialOverlay = true);
    }
  }

  Future<void> _dismissHint() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_wallet_hint', true);
    if (mounted) setState(() => showTutorialOverlay = false);
  }

  void _listenWallet() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    FirebaseDatabase.instance.ref('users/$uid').onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null && mounted) {
        setState(() {
          deposited = double.tryParse(data['depositBalance']?.toString() ?? '0') ?? 0.0;
          winning = double.tryParse(data['winningBalance']?.toString() ?? '0') ?? 0.0;
          earnings = int.tryParse(data['earnings']?.toString() ?? '0') ?? 0;
          payouts = int.tryParse(data['payouts']?.toString() ?? '0') ?? 0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalBalance = deposited + winning;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF190636),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: Total Balance + Transactions
                _walletRow(
                  label: 'Total Balance',
                  value: totalBalance.toStringAsFixed(2),
                  buttonText: 'Transactions',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TransactionsScreen()),
                  ),
                ),
                const Divider(color: Colors.white30, height: 28),

                // Row 2: Deposited + Add Coins
                _walletRow(
                  label: 'Deposited',
                  value: deposited.toStringAsFixed(2),
                  buttonText: 'Add Coins',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddMoneyScreen()),
                  ),
                ),
                const Divider(color: Colors.white30, height: 28),

                // Row 3: Winning + Withdraw
                _walletRow(
                  label: 'Winning',
                  value: winning.toStringAsFixed(2),
                  buttonText: 'Withdraw',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WithdrawScreen()),
                  ),
                ),
                const Divider(color: Colors.white30, height: 28),

                // Row 4: Earnings
                const Text(
                  'Earnings',
                  style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '$earnings',
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const Divider(color: Colors.white30, height: 28),

                // Row 5: Payouts
                const Text(
                  'Payouts',
                  style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '$payouts',
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 24),

                // Footer Note (Screenshot 6)
                const Center(
                  child: Column(
                    children: [
                      Text(
                        'Only winnings can be redeemed.',
                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Fast Withdrawals, Processed Within 24 Hours!',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Screenshot 8: Interactive Spotlight Coachmark Overlay
        if (showTutorialOverlay)
          GestureDetector(
            onTap: _dismissHint,
            child: Container(
              color: Colors.black.withOpacity(0.75),
              width: double.infinity,
              height: double.infinity,
              child: Stack(
                children: [
                  Positioned(
                    top: 175,
                    right: 14,
                    child: Container(
                      width: 195,
                      height: 195,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryPurple.withOpacity(0.28),
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5E17EB),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.account_balance_wallet, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Withdraw',
                                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 85,
                    left: 16,
                    right: 16,
                    child: Text(
                      'Tap here to withdraw points from wallet',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _walletRow({
    required String label,
    required String value,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        SizedBox(
          width: 165,
          height: 40,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5E17EB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: onTap,
            icon: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 17),
            label: Text(
              buttonText,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
