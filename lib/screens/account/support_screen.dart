import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  final List> items = const [
    {'badge': 'FULL\nMAP', 'title': 'FULL MAP/PER KILL'},
    {'badge': 'SURVIVAL', 'title': 'SURVIVAL'},
    {'badge': 'LONE\nWOLF', 'title': 'LONE WOLF'},
    {'badge': 'CLASH\nSQUAD', 'title': 'CLASH SQUAD'},
    {'badge': 'COINS\nQUERIES', 'title': 'ADD COINS / DEPOSIT\nQUERIES'},
    {'badge': 'WITHDRAW\nQUERIES', 'title': 'WITHDRAW QUERIES'},
  ];

  Future<void> _openSupport() async {
    final snap = await FirebaseDatabase.instance.ref('app_config/whatsappUrl').get();
    final url = snap.value?.toString() ?? 'https://whatsapp.com';
    final uri = Uri.tryParse(url);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Contact Us')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 6),
            const Text('Choose Support Type', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 18),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.05,
                ),
                itemCount: items.length,
                itemBuilder: (context, idx) {
                  final item = items[idx];
                  return GestureDetector(
                    onTap: _openSupport,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF170533),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder, width: 1.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.2),
                            ),
                            child: Text(
                              item['badge']!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item['title']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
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
