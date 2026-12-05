import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';

class EarnTab extends StatefulWidget {
  const EarnTab({super.key});

  @override
  State<EarnTab> createState() => _EarnTabState();
}

class _EarnTabState extends State<EarnTab> {
  List> earnBanners = [
    {'image': '', 'link': ''},
    {'image': '', 'link': ''},
    {'image': '', 'link': ''},
  ];

  @override
  void initState() {
    super.initState();
    FirebaseDatabase.instance.ref('earn_banners').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is Map && mounted) {
        final List> loaded = [];
        data.forEach((key, val) {
          if (val is Map) {
            loaded.add({
              'image': val['image']?.toString() ?? '',
              'link': val['link']?.toString() ?? '',
            });
          }
        });
        if (loaded.isNotEmpty) {
          setState(() => earnBanners = loaded);
        }
      }
    });
  }

  Future<void> _launch(String url) async {
    if (url.trim().isEmpty) return;
    final uri = Uri.tryParse(url.trim());
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: earnBanners.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final item = earnBanners[index];
        return GestureDetector(
          onTap: () => _launch(item['link'] ?? ''),
          child: Container(
            height: 175,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: safeNetworkImage(
                item['image'],
                fallbackAsset: 'assets/images/default_banner.png',
                width: double.infinity,
                height: 175,
              ),
            ),
          ),
        );
      },
    );
  }
}
