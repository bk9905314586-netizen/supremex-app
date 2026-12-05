import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class MatchResultScreen extends StatelessWidget {
  final Map<String, dynamic> matchData;
  const MatchResultScreen({super.key, required this.matchData});

  @override
  Widget build(BuildContext context) {
    final title = matchData['title']?.toString() ?? 'BATTLE OF WARRIORS | SOLO';
    final matchNumber = matchData['matchNumber']?.toString() ?? '148398';
    final schedule = matchData['schedule']?.toString() ?? '04/12/2026 09:00 pm';
    final prizePool = matchData['prizePool']?.toString() ?? '290(%)';
    final perKill = matchData['perKill']?.toString() ?? '6(%)';
    final entryFee = matchData['entryFee']?.toString() ?? '7';

    // Results list from Firebase (or default sample matching Screenshot 23)
    final rawResults = matchData['resultsList'];
    final List> results = [];
    if (rawResults is List) {
      for (final item in rawResults) {
        if (item is Map) results.add(Map<String, dynamic>.from(item));
      }
    } else if (rawResults is Map) {
      rawResults.forEach((_, v) {
        if (v is Map) results.add(Map<String, dynamic>.from(v));
      });
    }

    if (results.isEmpty) {
      results.addAll([
        {'rank': '1', 'name': 'Lucky_9127', 'kills': '5', 'winning': '30.00'},
        {'rank': '2', 'name': 'FairiDo3845Y', 'kills': '4', 'winning': '24'},
        {'rank': '3', 'name': '❖ARYAN_YT?^', 'kills': '3', 'winning': '18'},
      ]);
    }

    final winner = results.first;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Match Result')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner with Reload Badge
            Stack(
              alignment: Alignment.topCenter,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: safeNetworkImage(
                    matchData['banner']?.toString(),
                    fallbackAsset: 'assets/images/default_banner.png',
                    width: double.infinity,
                    height: 165,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.refresh, color: Colors.black54, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Orange Title
            Text(
              '$title - Match #$matchNumber',
              style: const TextStyle(
                color: AppColors.accentOrange,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),

            // White Info Pills
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _pill('Organised on $schedule'),
                _pill('Winning Prize : $prizePool'),
                _pill('Per Kill : $perKill'),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Entry Fee : ', style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700)),
                      const Icon(Icons.monetization_on, color: Colors.amber, size: 17),
                      Text('  $entryFee', style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Winner Table Card
            _tableCard(
              headerTitle: 'Winner',
              rows: [winner],
            ),
            const SizedBox(height: 16),

            // Full Match Result Table Card
            _tableCard(
              headerTitle: 'Match Result',
              rows: results,
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5)),
      child: Text(
        text,
        style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _tableCard({required String headerTitle, required List> rows}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 11),
            color: AppColors.appBarBg,
            child: Center(
              child: Text(
                headerTitle,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          Container(
            color: const Color(0xFF333333),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            child: Row(
              children: const [
                SizedBox(width: 36, child: Text('#', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700))),
                Expanded(child: Text('Player Name', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700))),
                SizedBox(width: 60, child: Text('Kills', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15))),
                SizedBox(width: 80, child: Text('Winning', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15))),
              ],
            ),
          ),
          Container(
            color: Colors.white,
            child: Column(
              children: rows.map((r) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.black12)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 36,
                        child: Text(
                          r['rank']?.toString() ?? '1',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          r['name']?.toString() ?? '',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      SizedBox(
                        width: 60,
                        child: Text(
                          r['kills']?.toString() ?? '0',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          r['winning']?.toString() ?? '0',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
