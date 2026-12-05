import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../account/info_pages.dart';
import '../account/my_matches_screen.dart';
import 'game_modes_screen.dart';
import 'main_nav_screen.dart';

class HomeTabScreen extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> userData;
  final Map<String, dynamic> appSettings;
  final VoidCallback onWalletTap;
  final VoidCallback onSupportTap;

  const HomeTabScreen({
    super.key,
    required this.uid,
    required this.userData,
    required this.appSettings,
    required this.onWalletTap,
    required this.onSupportTap,
  });

  Future<void> _openUrl(BuildContext context, String? url) async {
    if (url == null || url.trim().isEmpty) {
      showAppToast(context, 'Link not configured yet');
      return;
    }
    final uri = Uri.tryParse(url.trim());
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final card1Title = (appSettings['card1Title'] ?? 'FREE FIRE MAX').toString();
    final card1Img = (appSettings['card1Image'] ?? '').toString();
    final card2Title = (appSettings['card2Title'] ?? 'FREE MATCH').toString();
    final card2Img = (appSettings['card2Image'] ?? '').toString();
    final bannerImg = (appSettings['homeBannerImage'] ?? '').toString();

    return Column(
      children: [
        SupremeTopBar(userData: userData, appSettings: appSettings, onWalletTap: onWalletTap, onSupportTap: onSupportTap),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsConditionsScreen())),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.8)),
                    child: const Row(
                      children: [
                        Icon(Icons.campaign_rounded, color: Color(0xFFE53935), size: 18),
                        SizedBox(width: 10),
                        Expanded(child: Text('SUPREMEX — TERMS & CONDITIONS', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold, letterSpacing: 0.4))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('IMPORTANT', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 5),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(color: Color(0xFFE53935), shape: BoxShape.circle),
                      child: const Center(child: Text('!', style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold))),
                    ),
                  ],
                ),
                const Text('Updates and Alerts', style: TextStyle(color: Colors.white54, fontSize: 10.5)),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppTutorialScreen())),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 112,
                      width: double.infinity,
                      color: kCardPurple,
                      child: bannerImg.isNotEmpty
                          ? safeNetworkImage(bannerImg, fit: BoxFit.cover)
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(kDefaultLogoAsset, fit: BoxFit.cover),
                                Container(color: Colors.black.withOpacity(0.45)),
                                const Center(child: Text('SUPREMEX APP\nFULL TUTORIAL', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFFFD54F), fontSize: 16, fontWeight: FontWeight.w900))),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _quickActionBox(label: 'Support', child: const Icon(Iconsax.headphone5, color: Colors.white, size: 24), onTap: onSupportTap),
                    _quickActionBox(label: 'WhatsApp', child: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 24), onTap: () => _openUrl(context, appSettings['whatsappUrl']?.toString())),
                    _quickActionBox(label: 'YouTube', child: const FaIcon(FontAwesomeIcons.youtube, color: Colors.white, size: 22), onTap: () => _openUrl(context, appSettings['youtubeUrl']?.toString())),
                    _quickActionBox(label: 'My Wallet', child: const Icon(Iconsax.wallet_25, color: Colors.white, size: 23), onTap: onWalletTap),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text('EXCLUSIVE', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(color: const Color(0xFFD32F2F), borderRadius: BorderRadius.circular(3)),
                      child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const Text('Big Winnings For All', style: TextStyle(color: Colors.white54, fontSize: 10.5)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _exclusiveCard(
                        title: card1Title,
                        imageUrl: card1Img,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ModeGridScreen(uid: uid, cardKey: 'card_1', screenTitle: appSettings['appName']?.toString() ?? 'Supreme X'))),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _exclusiveCard(
                        title: card2Title,
                        imageUrl: card2Img,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ModeGridScreen(uid: uid, cardKey: 'card_2', screenTitle: appSettings['appName']?.toString() ?? 'Supreme X'))),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('MY CONTESTS', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 5),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(color: Color(0xFFE53935), shape: BoxShape.circle),
                      child: const Center(child: Icon(Icons.check, color: Colors.white, size: 10)),
                    ),
                  ],
                ),
                const Text('Your Tournaments Journey', style: TextStyle(color: Colors.white54, fontSize: 10.5)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: _contestBox(context, 'Upcoming', Icons.history_rounded, 1)),
                    const SizedBox(width: 8),
                    Expanded(child: _contestBox(context, 'Ongoing', Icons.sensors_rounded, 0)),
                    const SizedBox(width: 8),
                    Expanded(child: _contestBox(context, 'Completed', Icons.check_circle_outline_rounded, 2)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: GestureDetector(
                        onTap: () => _openUrl(context, appSettings['shareUrl']?.toString()),
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(color: const Color(0xFF2B145C), borderRadius: BorderRadius.circular(8)),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.share, color: Colors.white, size: 15),
                              SizedBox(width: 6),
                              Text('Share', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: GestureDetector(
                        onTap: () => _openUrl(context, appSettings['whatsappShareUrl']?.toString() ?? appSettings['whatsappUrl']?.toString()),
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(color: const Color(0xFF169C4B), borderRadius: BorderRadius.circular(8)),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 16),
                              SizedBox(width: 6),
                              Text('Share on Whatsapp', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => _openUrl(context, appSettings['instagramUrl']?.toString()),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF833AB4), Color(0xFFFD1D1D), Color(0xFFFCAF45)])),
                        child: const Center(child: FaIcon(FontAwesomeIcons.instagram, color: Colors.white, size: 17)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    GestureDetector(
                      onTap: () => _openUrl(context, appSettings['telegramUrl']?.toString()),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF229ED9)),
                        child: const Center(child: FaIcon(FontAwesomeIcons.telegram, color: Colors.white, size: 17)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    GestureDetector(
                      onTap: () => _openUrl(context, appSettings['whatsappUrl']?.toString()),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF25D366), border: Border.all(color: Colors.white, width: 1.5)),
                        child: const Center(child: FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 17)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickActionBox({required String label, required Widget child, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(width: 58, height: 52, decoration: BoxDecoration(color: kBoxPurple, borderRadius: BorderRadius.circular(13)), child: Center(child: child)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _exclusiveCard({required String title, required String imageUrl, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.9)),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
              decoration: const BoxDecoration(color: Color(0xFF251842), borderRadius: BorderRadius.only(topLeft: Radius.circular(9), topRight: Radius.circular(9))),
              child: Row(
                children: [
                  Container(width: 13, height: 13, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 9)),
                  const SizedBox(width: 5),
                  const Text('FairPlay : ON', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            SizedBox(
              height: 122,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(9), bottomRight: Radius.circular(9)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    safeNetworkImage(imageUrl, fit: BoxFit.cover),
                    Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, Colors.black.withOpacity(0.75)], begin: Alignment.topCenter, end: Alignment.bottomCenter))),
                    Positioned(left: 7, bottom: 7, right: 58, child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, height: 1.05))),
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                        child: const Row(
                          children: [
                            Text('PLAY', style: TextStyle(color: Colors.black, fontSize: 8.5, fontWeight: FontWeight.w900)),
                            SizedBox(width: 2),
                            Icon(Icons.play_arrow_rounded, color: Colors.black, size: 11),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contestBox(BuildContext context, String label, IconData icon, int initialTab) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyMatchesScreen(uid: uid, initialTab: initialTab))),
      child: Container(
        height: 82,
        decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.9)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
