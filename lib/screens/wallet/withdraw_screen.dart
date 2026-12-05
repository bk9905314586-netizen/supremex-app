import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';
import 'transactions_screen.dart';

class WithdrawMoneyScreen extends StatefulWidget {
  final String uid;
  final double winningBalance;

  const WithdrawMoneyScreen({super.key, required this.uid, required this.winningBalance});

  @override
  State<WithdrawMoneyScreen> createState() => _WithdrawMoneyScreenState();
}

class _WithdrawMoneyScreenState extends State<WithdrawMoneyScreen> {
  final _targetCtrl = TextEditingController();
  final _amtCtrl = TextEditingController();
  String _method = 'UPI ID';
  bool _loading = false;

  Future<void> _submitWithdraw() async {
    final target = _targetCtrl.text.trim();
    final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0;

    if (target.isEmpty) {
      showAppToast(context, 'Enter $_method details');
      return;
    }
    if (amt <= 0 || amt > widget.winningBalance) {
      showAppToast(context, 'Insufficient Winning Balance');
      return;
    }

    setState(() => _loading = true);
    final newWin = widget.winningBalance - amt;
    await dbRef.child('users/${widget.uid}').update({'winning': newWin});

    final txRef = dbRef.child('transactions/${widget.uid}').push();
    final txId = txRef.key!;
    final payload = {'txId': txId, 'uid': widget.uid, 'type': 'Withdraw', 'amount': amt, 'method': _method, 'details': target, 'status': 'Pending', 'date': formatDateNow()};

    await txRef.set(payload);
    await dbRef.child('admin_withdrawals/$txId').set(payload);

    if (!mounted) return;
    setState(() => _loading = false);
    showAppToast(context, 'Withdrawal Request Submitted');
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => TransactionsHistoryScreen(uid: widget.uid)));
  }

  @override
  Widget build(BuildContext context) {
    final topHeader = _method == 'UPI ID' ? 'Withdraw to UPI ID' : (_method == 'Fampay' ? 'Withdraw to Fampay' : 'Withdraw Redeem Code');
    final fieldHint = _method == 'UPI ID' ? 'UPI Id' : (_method == 'Fampay' ? 'Fampay UPI / Number' : 'Email Address for Redeem Code');

    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('Withdraw Money', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                Text(topHeader, style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.bold)),
                const SizedBox(height: 22),
                TextField(
                  controller: _targetCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(hintText: fieldHint, hintStyle: const TextStyle(color: Colors.white54, fontSize: 14), enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54)), focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: kAccentOrange))),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _amtCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    prefixIcon: Padding(padding: EdgeInsets.only(right: 8, top: 12, bottom: 12), child: GoldCoinIcon(size: 18)),
                    prefixIconConstraints: BoxConstraints(minWidth: 26, minHeight: 20),
                    hintText: 'Amount',
                    hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: kAccentOrange)),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(padding: EdgeInsets.only(top: 4), child: Text('Withdraw to', style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          _radioOption('UPI ID', 'UPI ID'),
                          const SizedBox(height: 10),
                          _radioOption('Redeem Code', 'Google Play Redeem\nCode ( 20% Commission\nCut )'),
                          const SizedBox(height: 10),
                          _radioOption('Fampay', 'Fampay'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    onPressed: _loading ? null : _submitWithdraw,
                    child: const Text('WITHDRAW MONEY', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 28),
                const Text('You can only withdraw win money.', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          if (_loading) const SupremeLoaderOverlay(),
        ],
      ),
    );
  }

  Widget _radioOption(String val, String label) {
    final selected = _method == val;
    return GestureDetector(
      onTap: () => setState(() => _method = val),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 18,
            height: 18,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kAccentOrange, width: 1.8)),
            child: selected ? Center(child: Container(width: 9, height: 9, decoration: const BoxDecoration(shape: BoxShape.circle, color: kAccentOrange))) : null,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
