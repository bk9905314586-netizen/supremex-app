import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';

class MatchResultDetailScreen extends StatelessWidget {
  final Map<String, dynamic> match;
  const MatchResultDetailScreen({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final title = (match['title'] ?? 'Match Result').toString();
    final banner = (match['bannerImage'] ?? '').toString();
    final schedule = (match['schedule'] ?? '').toString();
    final prizePool = (match['prizePool'] ?? '0').toString();
    final perKill = (match['perKill'] ?? '0').toString();
    final entryFee = (match['entryFee'] ?? '0').toString();

    final List<Map<String, dynamic>> winners = [];
    if (match['winners'] is List) {
      for (var w in (match['winners'] as List)) {
        if (w is Map) winners.add(Map<String, dynamic>.from(w));
      }
    }

    final List<Map<String, dynamic>> results = [];
    if (match['results'] is List) {
      for (var r in (match['results'] as List)) {
        if (r is Map) results.add(Map<String, dynamic>.from(r));
      }
    }

    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('Match Result', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(height: 132, width: double.infinity, child: safeNetworkImage(banner, fit: BoxFit.cover))),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: kAccentOrange, fontSize: 13.5, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: [_pill('Organised on $schedule'), _pill('Winning Prize : $prizePool'), _pill('Per Kill : $perKill'), _pill('Entry Fee : ', coin: entryFee)]),
            const SizedBox(height: 12),
            _resultTableCard('Winner', winners),
            const SizedBox(height: 12),
            _resultTableCard('Match Result', results),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text, {String? coin}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
          if (coin != null) ...[const GoldCoinIcon(size: 14), Text(' $coin', style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold))]
        ],
      ),
    );
  }

  Widget _resultTableCard(String headerTitle, List<Map<String, dynamic>> rows) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 9), color: kHeaderPurple, child: Center(child: Text(headerTitle, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: kTableHeaderGrey,
            child: const Row(
              children: [
                SizedBox(width: 28, child: Text('#', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                Expanded(child: Text('Player Name', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                SizedBox(width: 50, child: Text('Kills', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                SizedBox(width: 65, child: Text('Winning', textAlign: TextAlign.right, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
              ],
            ),
          ),
          Container(
            color: Colors.white,
            child: rows.isEmpty
                ? const Padding(padding: EdgeInsets.all(14), child: Center(child: Text('No Data Yet.', style: TextStyle(color: Colors.black87, fontSize: 12.5, fontWeight: FontWeight.bold))))
                : Column(
                    children: List.generate(rows.length, (i) {
                      final r = rows[i];
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.black12))),
                        child: Row(
                          children: [
                            SizedBox(width: 28, child: Text('${i + 1}', style: const TextStyle(color: Colors.black87, fontSize: 12.5, fontWeight: FontWeight.bold))),
                            Expanded(child: Text((r['playerName'] ?? 'Player').toString(), textAlign: TextAlign.center, style: const TextStyle(color: Colors.black87, fontSize: 12.5, fontWeight: FontWeight.bold))),
                            SizedBox(width: 50, child: Text('${r['kills'] ?? 0}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.black87, fontSize: 12.5, fontWeight: FontWeight.bold))),
                            SizedBox(width: 65, child: Text('${r['winning'] ?? 0}', textAlign: TextAlign.right, style: const TextStyle(color: Colors.black87, fontSize: 12.5, fontWeight: FontWeight.bold))),
                          ],
                        ),
                      );
                    }),
                  ),
          ),
        ],
      ),
    );
  }
}
