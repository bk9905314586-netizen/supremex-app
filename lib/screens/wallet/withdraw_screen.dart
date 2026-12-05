import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../../core/app_colors.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final TextEditingController detailsCtrl = TextEditingController();
  final TextEditingController amountCtrl = TextEditingController();

  // 0 = UPI ID, 1 = Google Play Redeem Code, 2 = Fampay
  int selectedMethod = 0;
  bool loading = false;

  String get _methodName {
    if (selectedMethod == 1) return 'Google Play Redeem Code';
    if (selectedMethod == 2) return 'Fampay';
    return 'UPI ID';
  }

  String get _inputHint {
    if (selectedMethod == 1) return 'Email / Phone for Redeem Code';
    if (selectedMethod == 2) return 'Fampay UPI / Number';
    return 'UPI Id';
  }

  Future<void> _submitWithdraw() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
    if (amt <= 0 || detailsCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Details aur Amount dono enter karein')),
      );
      return;
    }

    setState(() => loading = true);
    try {
      final userRef = FirebaseDatabase.instance.ref('users/$uid');
      final snap = await userRef.get();
      final userData = snap.value as Map? ?? {};
      final winBal = double.tryParse(userData['winningBalance']?.toString() ?? '0') ?? 0;

      if (winBal < amt) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Insufficient Winning Balance! Sirf winning coins withdraw ho sakte hain.')),
          );
        }
        return;
      }

      // Deduct winning balance immediately
      await userRef.update({'winningBalance': winBal - amt});

      final txRef = FirebaseDatabase.instance.ref('transactions/$uid').push();
      final txId = txRef.key!;
      final now = DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now());

      final withdrawData = {
        'id': txId,
        'uid': uid,
        'username': userData['username']?.toString() ?? 'Player',
        'type': 'withdraw',
        'method': _methodName,
        'accountDetails': detailsCtrl.text.trim(),
        'amount': amt,
        'status': 'Pending',
        'redeemCode': '', // Admin Panel se jab aap code dalenge toh yahan update hoga
        'date': now,
      };

      await txRef.set(withdrawData);
      await FirebaseDatabase.instance.ref('admin_withdrawals/$txId').set(withdrawData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Withdraw Request Submitted! Transactions page mein status aur Redeem Code check karein.')),
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Withdraw Money')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              'Withdraw to $_methodName',
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 26),

            // Underline Input 1: UPI ID / Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: TextField(
                controller: detailsCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  hintText: _inputHint,
                  hintStyle: const TextStyle(color: Colors.white60, fontSize: 16),
                  enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                  focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primaryPurple)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Underline Input 2: Coin Icon + Amount
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.monetization_on, color: Colors.amber, size: 22),
                  prefixIconConstraints: BoxConstraints(minWidth: 32),
                  hintText: 'Amount',
                  hintStyle: TextStyle(color: Colors.white60, fontSize: 16),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primaryPurple)),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Withdraw to Radio Options (Exact Screenshot 26 Layout)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'Withdraw to',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      children: [
                        _radioOption(0, 'UPI ID'),
                        const SizedBox(height: 14),
                        _radioOption(1, 'Google Play Redeem\nCode ( 20% Commission\nCut )'),
                        const SizedBox(height: 14),
                        _radioOption(2, 'Fampay'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),

            // WITHDRAW MONEY Purple Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: loading ? null : _submitWithdraw,
                  child: Text(
                    loading ? 'PROCESSING...' : 'WITHDRAW MONEY',
                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            const Text(
              'You can only withdraw win money.',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _radioOption(int index, String label) {
    final selected = selectedMethod == index;
    return GestureDetector(
      onTap: () => setState(() => selectedMethod = index),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accentOrange, width: 2),
            ),
            child: selected
                ? Center(
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accentOrange,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}
