import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('Contact Us', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            const Text('Choose Support Type', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Expanded(
              child: StreamBuilder<DatabaseEvent>(
                stream: dbRef.child('support_cards').onValue,
                builder: (context, snapshot) {
                  if (!snapshot.hasData || !snapshot.data!.snapshot.exists || snapshot.data!.snapshot.value == null) {
                    return const Center(child: Text('No Support Options Added Yet.', style: TextStyle(color: Colors.white70, fontSize: 13.5)));
                  }
                  final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
                  final list = raw.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();

                  return GridView.builder(
                    itemCount: list.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 1.05),
                    itemBuilder: (_, i) {
                      final card = list[i];
                      final name = (card['name'] ?? 'SUPPORT').toString();
                      final img = (card['image'] ?? '').toString();
                      final link = (card['link'] ?? '').toString();

                      return GestureDetector(
                        onTap: () async {
                          if (link.isNotEmpty) {
                            await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
                          } else {
                            showAppToast(context, 'Support link not configured');
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF4D1D99), width: 1.2)),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black, border: Border.all(color: Colors.white70, width: 1.5)),
                                child: ClipOval(
                                  child: img.isNotEmpty
                                      ? safeNetworkImage(img, fit: BoxFit.cover)
                                      : Center(child: Text(name.split(' ').take(2).join('\n'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900))),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(name.toUpperCase(), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
