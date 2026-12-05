import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';
import '../home/main_nav_screen.dart';

class EarnTabScreen extends StatelessWidget {
  final Map<String, dynamic> userData;
  final Map<String, dynamic> appSettings;
  final VoidCallback onWalletTap;
  final VoidCallback onSupportTap;

  const EarnTabScreen({super.key, required this.userData, required this.appSettings, required this.onWalletTap, required this.onSupportTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SupremeTopBar(userData: userData, appSettings: appSettings, showGlobe: true, onWalletTap: onWalletTap, onSupportTap: onSupportTap),
        Expanded(
          child: StreamBuilder<DatabaseEvent>(
            stream: dbRef.child('earn_banners').onValue,
            builder: (context, snapshot) {
              if (!snapshot.hasData || !snapshot.data!.snapshot.exists || snapshot.data!.snapshot.value == null) {
                return const Center(child: Text('No Earn Banners Added Yet.', style: TextStyle(color: Colors.white70, fontSize: 13.5)));
              }
              final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
              final list = raw.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final b = list[i];
                  return GestureDetector(
                    onTap: () async {
                      final link = (b['link'] ?? '').toString();
                      if (link.isNotEmpty) {
                        await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
                      } else {
                        showAppToast(context, 'Link not configured');
                      }
                    },
                    child: Container(
                      height: 158,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(14), border: Border.all(color: kCardBorder, width: 0.8)),
                      child: ClipRRect(borderRadius: BorderRadius.circular(13), child: safeNetworkImage((b['image'] ?? '').toString(), fit: BoxFit.cover)),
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
