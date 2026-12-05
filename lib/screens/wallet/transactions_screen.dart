import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';

class TransactionsHistoryScreen extends StatelessWidget {
  final String uid;
  const TransactionsHistoryScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('Transactions', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('transactions/$uid').onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: kAccentPurple));
          }
          if (!snapshot.hasData || !snapshot.data!.snapshot.exists || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('No Transactions Found.', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)));
          }

          final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
          final list = raw.values.map((e) => Map<String, dynamic>.from(e as Map)).toList().reversed.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final tx = list[i];
              final status = (tx['status'] ?? 'Pending').toString();
              final statusColor = status.toLowerCase() == 'approved' ? const Color(0xFF10B981) : (status.toLowerCase() == 'rejected' ? const Color(0xFFEF4444) : kAccentOrange);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.8)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${tx['type'] ?? 'Transaction'} (${tx['method'] ?? 'UPI'})', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text((tx['date'] ?? '').toString(), style: const TextStyle(color: Colors.white54, fontSize: 11)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(children: [const GoldCoinIcon(size: 14), const SizedBox(width: 4), Text('${tx['amount'] ?? 0}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900))]),
                        const SizedBox(height: 4),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: statusColor.withOpacity(0.2), borderRadius: BorderRadius.circular(6)), child: Text(status, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
