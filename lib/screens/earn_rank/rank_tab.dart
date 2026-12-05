import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';
import '../home/main_nav_screen.dart';

class LeaderboardTabScreen extends StatelessWidget {
  final Map<String, dynamic> userData;
  final Map<String, dynamic> appSettings;
  final VoidCallback onWalletTap;
  final VoidCallback onSupportTap;

  const LeaderboardTabScreen({super.key, required this.userData, required this.appSettings, required this.onWalletTap, required this.onSupportTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SupremeTopBar(userData: userData, appSettings: appSettings, showGlobe: true, onWalletTap: onWalletTap, onSupportTap: onSupportTap),
        Expanded(
          child: StreamBuilder<DatabaseEvent>(
            stream: dbRef.child('users').onValue,
            builder: (context, snapshot) {
              if (!snapshot.hasData || !snapshot.data!.snapshot.exists || snapshot.data!.snapshot.value == null) {
                return const Center(child: Text('No Players Yet.', style: TextStyle(color: Colors.white70)));
              }
              final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
              final players = raw.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();
              players.sort((a, b) {
                final wa = double.tryParse((a['winning'] ?? 0).toString()) ?? 0;
                final wb = double.tryParse((b['winning'] ?? 0).toString()) ?? 0;
                return wb.compareTo(wa);
              });

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: players.length,
                itemBuilder: (_, i) {
                  final p = players[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.8)),
                    child: Row(
                      children: [
                        SizedBox(width: 26, child: Text('#${i + 1}', style: const TextStyle(color: kAccentOrange, fontSize: 13, fontWeight: FontWeight.w900))),
                        Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white24)), child: ClipOval(child: safeNetworkImage((p['avatarUrl'] ?? '').toString()))),
                        const SizedBox(width: 10),
                        Expanded(child: Text((p['username'] ?? 'Player').toString(), style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold))),
                        const GoldCoinIcon(size: 15),
                        const SizedBox(width: 4),
                        Text('${p['winning'] ?? 0}', style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
