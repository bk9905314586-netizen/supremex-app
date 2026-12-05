import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';
import 'game_modes_screen.dart';
import '../account/my_matches_screen.dart';
import '../account/support_screen.dart';
import '../account/info_pages.dart';

class HomeTab extends StatefulWidget {
  final Function(int) onSwitchTab;
  const HomeTab({super.key, required this.onSwitchTab});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String noticeText = 'SUPREMEX — TERMS & CONDITIONS';
  String whatsappUrl = 'https://whatsapp.com';
  String youtubeUrl = 'https://youtube.com';
  String instagramUrl = 'https://instagram.com';
  String telegramUrl = 'https://t.me';

  // Admin-controlled Sliders
  List> sliders = [
    {'image': '', 'link': ''},
  ];

  // Fixed 2 Exclusive Cards (Always visible, Admin changes image/title, fallback default image)
  Map<String, String> card1 = {
    'id': 'card1',
    'title': 'FREE FIRE MAX',
    'image': '',
  };
  Map<String, String> card2 = {
    'id': 'card2',
    'title': 'FREE MATCH',
    'image': '',
  };

  @override
  void initState() {
    super.initState();
    _listenHomeData();
  }

  void _listenHomeData() {
    FirebaseDatabase.instance.ref('app_config').onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null && mounted) {
        setState(() {
          noticeText = data['noticeText']?.toString() ?? 'SUPREMEX — TERMS & CONDITIONS';
          whatsappUrl = data['whatsappUrl']?.toString() ?? 'https://whatsapp.com';
          youtubeUrl = data['youtubeUrl']?.toString() ?? 'https://youtube.com';
          instagramUrl = data['instagramUrl']?.toString() ?? 'https://instagram.com';
          telegramUrl = data['telegramUrl']?.toString() ?? 'https://t.me';
        });
      }
    });

    // Listen Sliders from Admin Panel
    FirebaseDatabase.instance.ref('sliders').onValue.listen((event) {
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
          setState(() => sliders = loaded);
        }
      }
    });

    // Listen Fixed 2 Cards from Admin Panel
    FirebaseDatabase.instance.ref('exclusive_cards').onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null && mounted) {
        setState(() {
          if (data['card1'] is Map) {
            card1['title'] = data['card1']['title']?.toString() ?? 'FREE FIRE MAX';
            card1['image'] = data['card1']['image']?.toString() ?? '';
          }
          if (data['card2'] is Map) {
            card2['title'] = data['card2']['title']?.toString() ?? 'FREE MATCH';
            card2['image'] = data['card2']['image']?.toString() ?? '';
          }
        });
      }
    });
  }

  Future<void> _openUrl(String url) async {
    if (url.trim().isEmpty) return;
    final uri = Uri.tryParse(url.trim());
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Announcement Marquee Pill
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AnnouncementScreen()),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.campaign_rounded, color: Colors.redAccent, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      noticeText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // IMPORTANT Updates and Alerts Header
          Row(
            children: const [
              Text(
                'IMPORTANT',
                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
              ),
              SizedBox(width: 6),
              Icon(Icons.error, color: Colors.red, size: 18),
            ],
          ),
          const Text(
            'Updates and Alerts',
            style: TextStyle(color: Colors.white60, fontSize: 13),
          ),
          const SizedBox(height: 12),

          // Tutorial / Promo Carousel Slider (Clickable + Admin Controlled)
          SizedBox(
            height: 165,
            child: PageView.builder(
              controller: PageController(viewportFraction: 0.94),
              itemCount: sliders.length,
              itemBuilder: (context, idx) {
                final item = sliders[idx];
                return GestureDetector(
                  onTap: () => _openUrl(item['link'] ?? ''),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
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
                        height: 165,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // 4 Quick Action Buttons (Support, WhatsApp, YouTube, My Wallet)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _quickTile(Icons.headset_mic_outlined, 'Support', () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportScreen()));
              }),
              _quickTile(Icons.chat_bubble_outline_rounded, 'WhatsApp', () => _openUrl(whatsappUrl)),
              _quickTile(Icons.ondemand_video_rounded, 'YouTube', () => _openUrl(youtubeUrl)),
              _quickTile(Icons.account_balance_wallet_outlined, 'My Wallet', () => widget.onSwitchTab(3)),
            ],
          ),
          const SizedBox(height: 20),

          // EXCLUSIVE LIVE Header
          Row(
            children: [
              const Text(
                'EXCLUSIVE',
                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFB71C1C),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'LIVE',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const Text(
            'Big Winnings For All',
            style: TextStyle(color: Colors.white60, fontSize: 13),
          ),
          const SizedBox(height: 12),

          // FIXED 2 EXCLUSIVE CARDS (Always present, Admin image + default fallback, opens Nested Modes)
          Row(
            children: [
              Expanded(child: _exclusiveCard(card1)),
              const SizedBox(width: 12),
              Expanded(child: _exclusiveCard(card2)),
            ],
          ),
          const SizedBox(height: 22),

          // MY CONTESTS Header
          Row(
            children: const [
              Text(
                'MY CONTESTS',
                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
              ),
              SizedBox(width: 6),
              Icon(Icons.check_circle, color: Colors.red, size: 18),
            ],
          ),
          const Text(
            'Your Tournaments Journey',
            style: TextStyle(color: Colors.white60, fontSize: 13),
          ),
          const SizedBox(height: 12),

          // 3 Contest Cards (Upcoming, Ongoing, Completed)
          Row(
            children: [
              Expanded(child: _contestTile(Icons.history_rounded, 'Upcoming', 1)),
              const SizedBox(width: 10),
              Expanded(child: _contestTile(Icons.sensors_rounded, 'Ongoing', 0)),
              const SizedBox(width: 10),
              Expanded(child: _contestTile(Icons.check_circle_outline_rounded, 'Completed', 2)),
            ],
          ),
          const SizedBox(height: 18),

          // Share & Share on WhatsApp Buttons (Screenshot 5)
          Row(
            children: [
              Expanded(
                flex: 4,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D0C5E),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _openUrl(telegramUrl),
                  icon: const Icon(Icons.share, color: Colors.white, size: 18),
                  label: const Text('Share', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whatsappGreen,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _openUrl(whatsappUrl),
                  icon: const Icon(Icons.chat, color: Colors.white, size: 18),
                  label: const Text('Share on Whatsapp', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bottom Social Icons (Instagram, Telegram, WhatsApp)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _socialCircle(const Color(0xFFE1306C), Icons.camera_alt_outlined, () => _openUrl(instagramUrl)),
              const SizedBox(width: 16),
              _socialCircle(const Color(0xFF0088CC), Icons.send_rounded, () => _openUrl(telegramUrl)),
              const SizedBox(width: 16),
              _socialCircle(const Color(0xFF25D366), Icons.call, () => _openUrl(whatsappUrl)),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _quickTile(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: const Color(0xFF5514B4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 34),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _exclusiveCard(Map<String, String> card) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GameModesScreen(
              parentCardId: card['id']!,
              parentTitle: card['title']!,
            ),
          ),
        );
      },
      child: SizedBox(
        height: 188,
        child: Stack(
          children: [
            // Main Card Image
            Positioned(
              top: 14,
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: safeNetworkImage(
                  card['image'],
                  fallbackAsset: 'assets/images/default_logo.png',
                  width: double.infinity,
                  height: 174,
                ),
              ),
            ),
            // Top Blue "FairPlay : ON" Pill
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.fairPlayBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.check_circle, color: Color(0xFF4ADE80), size: 14),
                    SizedBox(width: 5),
                    Text(
                      'FairPlay : ON',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom Right White "PLAY ▶" Pill
            Positioned(
              bottom: 10,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'PLAY',
                      style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(width: 3),
                    Icon(Icons.play_arrow, color: Colors.black, size: 14),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contestTile(IconData icon, String title, int initialTab) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MyMatchesScreen(initialTab: initialTab)),
        );
      },
      child: Container(
        height: 118,
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 42),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialCircle(Color bg, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
