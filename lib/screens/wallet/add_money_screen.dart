import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';
import 'transactions_screen.dart';

class AddMoneyScreen extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> appSettings;

  const AddMoneyScreen({super.key, required this.uid, required this.appSettings});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  final _amountCtrl = TextEditingController(text: '50');
  final _utrCtrl = TextEditingController();
  bool _submitting = false;

  Future<void> _submitDeposit() async {
    final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (amt <= 0) {
      showAppToast(context, 'Enter valid amount');
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kHeaderPurple,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Complete UPI Payment', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pay ₹${amt.toStringAsFixed(2)} to UPI ID:', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(color: kInputPurple, borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text((widget.appSettings['adminUpiId'] ?? 'supremex@upi').toString(), style: const TextStyle(color: kAccentOrange, fontSize: 13, fontWeight: FontWeight.bold))),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: (widget.appSettings['adminUpiId'] ?? 'supremex@upi').toString()));
                      showAppToast(context, 'UPI ID Copied');
                    },
                    child: const Icon(Icons.copy, color: Colors.white, size: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _utrCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Enter 12-digit UTR / Ref No.',
                hintStyle: const TextStyle(color: Colors.white54, fontSize: 12.5),
                filled: true,
                fillColor: kInputPurple,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white60))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kAccentOrange),
            onPressed: () async {
              final utr = _utrCtrl.text.trim();
              if (utr.isEmpty) {
                showAppToast(context, 'Enter UTR / Transaction ID');
                return;
              }
              Navigator.pop(ctx);
              setState(() => _submitting = true);

              final txRef = dbRef.child('transactions/${widget.uid}').push();
              final txId = txRef.key!;
              final payload = {'txId': txId, 'uid': widget.uid, 'type': 'Deposit', 'amount': amt, 'method': 'UPITranzact', 'utr': utr, 'status': 'Pending', 'date': formatDateNow()};

              await txRef.set(payload);
              await dbRef.child('admin_deposits/$txId').set(payload);

              if (!mounted) return;
              setState(() => _submitting = false);
              showAppToast(context, 'Deposit Submitted (Pending)');
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => TransactionsHistoryScreen(uid: widget.uid)));
            },
            child: const Text('SUBMIT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final amtDisplay = (double.tryParse(_amountCtrl.text.trim()) ?? 0).toStringAsFixed(2);
    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('Add Money', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select amount', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: ['100', '200', '500', '1000'].map((val) {
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _amountCtrl.text = val),
                        child: Container(
                          height: 44,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white70, width: 1)),
                          child: Center(child: Text(val, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Expanded(child: Divider(color: Colors.white54)),
                    Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('OR', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                    Expanded(child: Divider(color: Colors.white54)),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white70, width: 1)),
                  child: Center(
                    child: TextField(controller: _amountCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold), decoration: const InputDecoration(border: InputBorder.none, isDense: true)),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(width: 18, height: 18, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kAccentOrange, width: 1.8)), child: Center(child: Container(width: 9, height: 9, decoration: const BoxDecoration(shape: BoxShape.circle, color: kAccentOrange)))),
                    const SizedBox(width: 10),
                    const Text('UPITranzact', style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 22),
                Center(child: Text('You will pay ₹$amtDisplay', style: const TextStyle(color: kAccentOrange, fontSize: 13.5, fontWeight: FontWeight.bold))),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: kAccentOrange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    onPressed: _submitting ? null : _submitDeposit,
                    child: const Text('ADD MONEY', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          if (_submitting) const SupremeLoaderOverlay(),
        ],
      ),
    );
  }
}
