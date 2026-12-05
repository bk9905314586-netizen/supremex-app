import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';
import 'match_list_screen.dart';

class ModeGridScreen extends StatelessWidget {
  final String uid;
  final String cardKey;
  final String screenTitle;

  const ModeGridScreen({super.key, required this.uid, required this.cardKey, required this.screenTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: Text(screenTitle, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('exclusive_cards/$cardKey/modes').onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: kAccentPurple));
          }
          if (!snapshot.hasData || !snapshot.data!.snapshot.exists || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('No Game Modes Added Yet.', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)));
          }

          final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
          final entries = raw.entries.toList();

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 12, childAspectRatio: 0.78),
            itemCount: entries.length,
            itemBuilder: (_, i) {
              final modeId = entries[i].key;
              final modeData = Map<String, dynamic>.from(entries[i].value as Map);
              final name = (modeData['name'] ?? 'MODE').toString();
              final img = (modeData['image'] ?? '').toString();

              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TournamentListScreen(uid: uid, cardKey: cardKey, modeId: modeId, modeName: name))),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.8)),
                        child: ClipRRect(borderRadius: BorderRadius.circular(9), child: safeNetworkImage(img, fit: BoxFit.cover)),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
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
