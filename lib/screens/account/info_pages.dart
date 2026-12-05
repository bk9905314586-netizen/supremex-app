import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';

class AnnouncementScreen extends StatelessWidget {
  const AnnouncementScreen({super.key});

  final String defaultRules = '''SUPREMEX — TERMS & CONDITIONS

• Only 1 valid game name allowed.
• Multiple names not accepted.
• Daily match limit: 20 (LW / CS). Exceed = penalty.
• POV required when asked. No POV = permanent ban.
• Same Game ID on multiple accounts is strictly prohibited.
• Coin issue? Contact support within 12 hours only.
• Withdrawal: 6-24 hours.
• One ID = One UPI only.
• Any rule break may result in permanent account ban.

By joining matches, you agree to all Supreme X rules.

- Team Supreme X''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Announcement')),
      body: StreamBuilder(
        stream: FirebaseDatabase.instance.ref('app_config/announcement').onValue,
        builder: (context, snapshot) {
          final text = snapshot.data?.snapshot.value?.toString() ?? defaultRules;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(12)),
                  child: const Text(
                    'SUPREMEX — TERMS & CONDITION',
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(14)),
                  child: Text(
                    text,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, height: 1.35),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('About us')),
      body: const Padding(
        padding: EdgeInsets.all(18),
        child: Text(
          'SUPREMEX E-SPORT APPLICATION',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}

class SimpleEmptyScreen extends StatelessWidget {
  final String title;
  const SimpleEmptyScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: const SizedBox.shrink(),
    );
  }
}
