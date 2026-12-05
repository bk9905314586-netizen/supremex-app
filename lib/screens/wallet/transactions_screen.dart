import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List> txList = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _listenTransactions();
  }

  void _listenTransactions() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => loading = false);
      return;
    }

    FirebaseDatabase.instance.ref('transactions/$uid').onValue.listen((event) {
      final data = event.snapshot.value;
      final List> loaded = [];
      if (data is Map) {
        data.forEach((key, val) {
          if (val is Map) {
            loaded.add(Map<String, dynamic>.from(val));
          }
        });
      }
      if (mounted) {
        setState(() {
          txList = loaded.reversed.toList();
          loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Transactions')),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
          : txList.isEmpty
              ? const SizedBox.shrink() // Blank black screen when empty, matching Screenshot 27
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: txList.length,
                  itemBuilder: (context, index) {
                    final tx = txList[index];
                    final isDeposit = tx['type'] == 'deposit';
                    final status = tx['status']?.toString() ?? 'Pending';
                    final redeemCode = tx['redeemCode']?.toString() ?? '';
                    final method = tx['method']?.toString() ?? '';

                    Color statusColor = AppColors.accentOrange;
                    if (status.toLowerCase() == 'success' || status.toLowerCase() == 'approved') {
                      statusColor = AppColors.kycGreen;
                    } else if (status.toLowerCase() == 'rejected') {
                      statusColor = Colors.redAccent;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isDeposit ? 'Deposit ($method)' : 'Withdraw ($method)',
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${isDeposit ? '+' : '-'} ₹${tx['amount']}',
                                style: TextStyle(
                                  color: isDeposit ? AppColors.kycGreen : Colors.redAccent,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                tx['date']?.toString() ?? '',
                                style: const TextStyle(color: Colors.white60, fontSize: 13),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: statusColor),
                                ),
                                child: Text(
                                  status.toUpperCase(),
                                  style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),

                          // Yahan Admin Panel se dala gaya Redeem Code show hoga!
                          if (redeemCode.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.accentOrange),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'GOOGLE PLAY REDEEM CODE:',
                                          style: TextStyle(color: AppColors.accentOrange, fontSize: 11, fontWeight: FontWeight.w700),
                                        ),
                                        const SizedBox(height: 2),
                                        SelectableText(
                                          redeemCode,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      Clipboard.setData(ClipboardData(text: redeemCode));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Redeem Code Copied!')),
                                      );
                                    },
                                    icon: const Icon(Icons.copy_rounded, color: Colors.white, size: 20),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
