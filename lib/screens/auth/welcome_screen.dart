import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'signup_login_screen.dart';

class OnboardingSliderScreen extends StatefulWidget {
  const OnboardingSliderScreen({super.key});

  @override
  State<OnboardingSliderScreen> createState() => _OnboardingSliderScreenState();
}

class _OnboardingSliderScreenState extends State<OnboardingSliderScreen> {
  final PageController _pageCtrl = PageController();
  int _pageIndex = 0;
  Timer? _autoSlideTimer;

  final List<Map<String, dynamic>> _slides = [
    {'title': 'REFER & EARN', 'desc': 'Invite your friends to play their favorite game\nand get rewarded'},
    {'title': 'SELECT A GAME', 'desc': 'Join the contest of your favorite game and\nwin real money'},
    {'title': 'JOIN A MATCH', 'desc': 'Join content as per your gameplay like SOLO,\nDUO or SQUAD'},
  ];

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      final next = (_pageIndex + 1) % _slides.length;
      _pageCtrl.animateToPage(next, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  Widget _buildPhonePreviewMockup() {
    return Container(
      width: 245,
      height: 365,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF2D1B4E),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF5A3D8A), width: 3),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(color: const Color(0xFF15042C), borderRadius: BorderRadius.circular(22)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Welcome to,\nSign Up', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold, height: 1.15)),
            const SizedBox(height: 10),
            _mockPill('First Name'),
            _mockPill('Last Name'),
            _mockPill('Username'),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: const Text('🇮🇳 +91 ▾', style: TextStyle(color: Colors.black87, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 6),
                Expanded(child: _mockPill('Phone number', noMargin: true)),
              ],
            ),
            const SizedBox(height: 6),
            _mockPill('Email'),
            _mockPill('Password', trailing: 'Show'),
            _mockPill('Promo Code (Optional)', badge: 'APPLY'),
            const Spacer(),
            const Center(child: Text("By Registering, I agree to Supreme X's", style: TextStyle(color: Colors.white70, fontSize: 8))),
          ],
        ),
      ),
    );
  }

  Widget _mockPill(String hint, {String? trailing, String? badge, bool noMargin = false}) {
    return Container(
      margin: EdgeInsets.only(bottom: noMargin ? 0 : 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(child: Text(hint, style: const TextStyle(color: Colors.black54, fontSize: 9, fontWeight: FontWeight.w500))),
          if (trailing != null) Text(trailing, style: const TextStyle(color: kAccentPurple, fontSize: 9, fontWeight: FontWeight.bold)),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: kAccentOrange, borderRadius: BorderRadius.circular(8)),
              child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Center(child: _buildPhonePreviewMockup()),
              const SizedBox(height: 22),
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _pageIndex = i),
                  itemBuilder: (_, i) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_slides[i]['title']!, style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.4)),
                      const SizedBox(height: 6),
                      Text(_slides[i]['desc']!, style: const TextStyle(color: Colors.black87, fontSize: 13.5, height: 1.35)),
                    ],
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  _slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(right: 5),
                    width: _pageIndex == i ? 16 : 12,
                    height: 3.5,
                    decoration: BoxDecoration(color: _pageIndex == i ? kAccentOrange : const Color(0xFF1E1E2C), borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Don't have an account? Sign\nUp", style: TextStyle(color: Colors.black87, fontSize: 13)),
                        SizedBox(height: 4),
                        Text('REGISTER', style: TextStyle(color: kAccentOrange, fontSize: 16, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Already a user?', style: TextStyle(color: Colors.black87, fontSize: 13)),
                        SizedBox(height: 4),
                        Text('LOGIN', style: TextStyle(color: kAccentOrange, fontSize: 16, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
