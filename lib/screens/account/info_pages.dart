import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';

class AnnouncementScreen extends StatelessWidget {
  const AnnouncementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('Announcement', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('announcements').onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.snapshot.exists || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('No Announcements Yet.', style: TextStyle(color: Colors.white70, fontSize: 13.5)));
          }
          final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
          final list = raw.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final item = list[i];
              return Column(
                children: [
                  Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.8)), child: Text((item['title'] ?? 'ANNOUNCEMENT').toString(), style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 8),
                  Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.8)), child: Text((item['body'] ?? '').toString(), style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.38))),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('Terms & Conditions', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('terms_conditions').onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.snapshot.exists || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('No Terms Added Yet.', style: TextStyle(color: Colors.white70, fontSize: 13.5)));
          }
          final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
          final list = raw.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final item = list[i];
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.8)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text((item['title'] ?? 'TERMS').toString(), style: const TextStyle(color: kAccentOrange, fontSize: 12.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text((item['body'] ?? '').toString(), style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.38)),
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

class AppTutorialScreen extends StatelessWidget {
  const AppTutorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('App Tutorial', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('tutorials').onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.snapshot.exists || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('No Tutorials Added Yet.', style: TextStyle(color: Colors.white70, fontSize: 13.5)));
          }
          final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
          final list = raw.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final item = list[i];
              return GestureDetector(
                onTap: () async {
                  final link = (item['link'] ?? '').toString();
                  if (link.isNotEmpty) {
                    await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
                  } else {
                    showAppToast(context, 'Video link not available');
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.8)),
                  child: Row(
                    children: [
                      Container(width: 42, height: 42, decoration: BoxDecoration(color: kBoxPurple, borderRadius: BorderRadius.circular(8)), child: const Center(child: FaIcon(FontAwesomeIcons.youtube, color: Colors.white, size: 20))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text((item['title'] ?? 'Tutorial').toString(), style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)), const SizedBox(height: 3), Text((item['details'] ?? '').toString(), style: const TextStyle(color: Colors.white70, fontSize: 11.5))])),
                      const Icon(Icons.open_in_new_rounded, color: kAccentOrange, size: 18),
                    ],
                  ),
                ),
              );
            },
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
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('About Us', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('app_settings/aboutUsText').onValue,
        builder: (context, snapshot) {
          final text = (snapshot.data?.snapshot.value ?? 'Welcome to Supreme X Esports Platform.').toString();
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.8)), child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.45))),
          );
        },
      ),
    );
  }
}
