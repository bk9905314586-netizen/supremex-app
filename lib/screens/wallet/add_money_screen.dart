import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../../core/app_colors.dart';

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  final TextEditingController amountCtrl = TextEditingController();
  final TextEditingController utrCtrl = TextEditingController();
  final List<int> presets = [10, 20, 50, 100, 200];
  String adminUpiId = 'supremex@upi';
  bool loading = false;

  @override
  void initState() {
    super.initState();
    FirebaseDatabase.instance.ref('app_config/adminUpi').onValue.listen((e) {
      if (e.snapshot.value != null && mounted) {
        setState(() => adminUpiId = e.snapshot.value.toString());
      }
    });
  }

  Future<void> _submitDeposit() async {
    final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
    if (amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Valid amount enter karein')),
      );
      return;
    }

    // Ask UTR / Transaction ID after UPI payment
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Pay via UPI & Enter UTR', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('UPI ID: $adminUpiId', style: const TextStyle(color: AppColors.accentOrange, fontSize: 16, fontWeight: FontWeight.w700)),
            Text('Amount: ₹${amt.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 15)),
            const SizedBox(height: 12),
            TextField(
              controller: utrCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: '12-digit UTR / Ref Number',
                hintStyle: TextStyle(color: Colors.white54),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPurple),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Submit Request', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => loading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
      final txRef = FirebaseDatabase.instance.ref('transactions/$uid').push();
      final txId = txRef.key!;
      final now = DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now());

      final txData = {
        'id': txId,
        'uid': uid,
        'type': 'deposit',
        'method': 'UPITranzact',
        'amount': amt,
        'utr': utrCtrl.text.trim().isEmpty ? 'PENDING_UTR' : utrCtrl.text.trim(),
        'status': 'Pending',
        'date': now,
      };

      // Save in user's transactions AND global admin deposits node
      await txRef.set(txData);
      await FirebaseDatabase.instance.ref('admin_deposits/$txId').set(txData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Deposit Request Sent! Admin approval ke baad coins add honge.')),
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
      appBar: AppBar(title: const Text('Add Money')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select amount',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),

            // Horizontal Preset Chips (10, 20, 50, 100, 200)
            SizedBox(
              height: 58,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: presets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, idx) {
                  final val = presets[idx];
                  return GestureDetector(
                    onTap: () => setState(() => amountCtrl.text = val.toString()),
                    child: Container(
                      width: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white70, width: 1.2),
                      ),
                      child: Text(
                        '$val',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // OR Divider
            Row(
              children: const [
                Expanded(child: Divider(color: Colors.white54)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Text('OR', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                Expanded(child: Divider(color: Colors.white54)),
              ],
            ),
            const SizedBox(height: 22),

            // Custom Amount Outlined Box
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'amount',
                hintStyle: const TextStyle(color: Colors.white60, fontSize: 18),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.white70, width: 1.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.primaryPurple, width: 1.8),
                ),
              ),
            ),
            const SizedBox(height: 26),

            // UPITranzact Radio Row
            Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accentOrange, width: 2),
                  ),
                  child: Center(
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accentOrange,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'UPITranzact',
                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ADD MONEY Purple Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: loading ? null : _submitDeposit,
                child: Text(
                  loading ? 'SUBMITTING...' : 'ADD MONEY',
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
