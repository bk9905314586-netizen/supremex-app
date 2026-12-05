import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';

class RankTab extends StatefulWidget {
  const RankTab({super.key});

  @override
  State<RankTab> createState() => _RankTabState();
}

class _RankTabState extends State<RankTab> {
  int selectedPeriod = 0; // 0 = Weekly, 1 = Monthly, 2 = Fulltime
  List> topPlayers = [];

  @override
  void initState() {
    super.initState();
    _listenLeaderboard();
  }

  void _listenLeaderboard() {
    FirebaseDatabase.instance.ref('users').onValue.listen((event) {
      final data = event.snapshot.value;
      final List> list = [];
      if (data is Map) {
        data.forEach((key, val) {
          if (val is Map) {
            list.add(Map<String, dynamic>.from(val));
          }
        });
      }
      list.sort((a, b) {
        final wA = num.tryParse(a['amountWon']?.toString() ?? '0') ?? 0;
        final wB = num.tryParse(b['amountWon']?.toString() ?? '0') ?? 0;
        return wB.compareTo(wA);
      });
      if (mounted) setState(() => topPlayers = list);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p1 = topPlayers.isNotEmpty ? topPlayers[0] : {'username': '--', 'amountWon': 0};
    final p2 = topPlayers.length > 1 ? topPlayers[1] : {'username': '--', 'amountWon': 0};
    final p3 = topPlayers.length > 2 ? topPlayers[2] : {'username': '--', 'amountWon': 0};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          // Top Dark Purple Podium Container
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF170533),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(36),
                bottomRight: Radius.circular(36),
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _podiumAvatar(p2, crownColor: const Color(0xFFB0BEC5), radius: 36), // 2nd Silver
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: _podiumAvatar(p1, crownColor: const Color(0xFFFFD600), radius: 44), // 1st Gold
                ),
                _podiumAvatar(p3, crownColor: const Color(0xFFCD7F32), radius: 36), // 3rd Bronze
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Weekly | Monthly | Fulltime Filter Row
          Row(
            children: [
              Expanded(child: _periodBtn(0, 'Weekly')),
              const SizedBox(width: 10),
              Expanded(child: _periodBtn(1, 'Monthly')),
              const SizedBox(width: 10),
              Expanded(child: _periodBtn(2, 'Fulltime')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _podiumAvatar(Map<String, dynamic> user, {required Color crownColor, required double radius}) {
    final name = user['username']?.toString() ?? '--';
    final win = user['amountWon']?.toString() ?? '0';
    return Column(
      children: [
        Icon(Icons.emoji_events_rounded, color: crownColor, size: radius == 44 ? 34 : 26),
        const SizedBox(height: 4),
        CircleAvatar(
          radius: radius,
          backgroundColor: const Color(0xFFD7CCC8),
          child: ClipOval(
            child: safeNetworkImage(
              user['avatar']?.toString(),
              fallbackAsset: 'assets/images/default_logo.png',
              width: radius * 1.9,
              height: radius * 1.9,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        Text(
          'WIN - $win',
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _periodBtn(int idx, String label) {
    final active = selectedPeriod == idx;
    return GestureDetector(
      onTap: () => setState(() => selectedPeriod = idx),
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.cardDark : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? Colors.white70 : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
