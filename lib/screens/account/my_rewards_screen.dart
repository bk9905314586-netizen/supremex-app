import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';

class MyRewardsScreen extends StatelessWidget {
  final String uid;
  const MyRewardsScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('My Rewards', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('rewards/$uid').onValue,
        builder: (context, snapshot) {
          final List<Map<String, dynamic>> list = [];
          double totalEarn = 0;
          if (snapshot.hasData && snapshot.data!.snapshot.exists && snapshot.data!.snapshot.value is Map) {
            final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
            raw.forEach((_, v) {
              if (v is Map) {
                final item = Map<String, dynamic>.from(v);
                list.add(item);
                totalEarn += double.tryParse((item['earnings'] ?? 0).toString()) ?? 0;
              }
            });
          }

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _summaryCard('MY REWARDS SUMMARY', 'Rewards', '${list.length}', totalEarn.toStringAsFixed(0)),
                const SizedBox(height: 16),
                _tableCard(headerTitle: 'MY REWARDS LIST', col1: 'Date', col2: 'Rewards', col3: 'Earnings', emptyText: 'No Rewards Yet.', rows: list.map((e) => [(e['date'] ?? '').toString(), (e['title'] ?? 'Reward').toString(), (e['earnings'] ?? 0).toString()]).toList()),
              ],
            ),
          );
        },
      ),
    );
  }
}

class MyReferralsScreen extends StatelessWidget {
  final String uid;
  const MyReferralsScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('My Referrals', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('referrals/$uid').onValue,
        builder: (context, snapshot) {
          final List<Map<String, dynamic>> list = [];
          double totalEarn = 0;
          if (snapshot.hasData && snapshot.data!.snapshot.exists && snapshot.data!.snapshot.value is Map) {
            final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
            raw.forEach((_, v) {
              if (v is Map) {
                final item = Map<String, dynamic>.from(v);
                list.add(item);
                totalEarn += double.tryParse((item['reward'] ?? 0).toString()) ?? 0;
              }
            });
          }

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _summaryCard('MY REFERRALS SUMMARY', 'Referrals', '${list.length}', totalEarn.toStringAsFixed(0)),
                const SizedBox(height: 16),
                _tableCard(headerTitle: 'MY REFERRALS LIST', col1: 'Date', col2: 'Player Name', col3: 'Status', emptyText: 'No Referrals Found.', rows: list.map((e) => [(e['date'] ?? '').toString(), (e['playerName'] ?? 'Player').toString(), (e['status'] ?? 'Joined').toString()]).toList()),
              ],
            ),
          );
        },
      ),
    );
  }
}

Widget _summaryCard(String title, String leftLabel, String leftVal, String rightVal) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: Column(
      children: [
        Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 10), color: kHeaderPurple, child: Center(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)))),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(child: Column(children: [Text(leftLabel, style: const TextStyle(color: Colors.black87, fontSize: 12.5, fontWeight: FontWeight.bold)), const SizedBox(height: 3), Text(leftVal, style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.bold))])),
              Expanded(child: Column(children: [const Text('Earnings', style: TextStyle(color: Colors.black87, fontSize: 12.5, fontWeight: FontWeight.bold)), const SizedBox(height: 3), Row(mainAxisAlignment: MainAxisAlignment.center, children: [const GoldCoinIcon(size: 16), const SizedBox(width: 5), Text(rightVal, style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.bold))])])),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _tableCard({required String headerTitle, required String col1, required String col2, required String col3, required String emptyText, required List<List<String>> rows}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: Column(
      children: [
        Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 10), color: kHeaderPurple, child: Center(child: Text(headerTitle, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          color: kTableHeaderGrey,
          child: Row(children: [Expanded(child: Text(col1, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold))), Expanded(child: Text(col2, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold))), Expanded(child: Text(col3, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)))]),
        ),
        Container(
          width: double.infinity,
          color: Colors.white,
          child: rows.isEmpty
              ? Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Center(child: Text(emptyText, style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.bold))))
              : Column(
                  children: rows
                      .map((r) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.black12))),
                            child: Row(children: [Expanded(child: Text(r[0], style: const TextStyle(color: Colors.black87, fontSize: 12))), Expanded(child: Text(r[1], textAlign: TextAlign.center, style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold))), Expanded(child: Text(r[2], textAlign: TextAlign.right, style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold)))]),
                          ))
                      .toList(),
                ),
        ),
      ],
    ),
  );
}
