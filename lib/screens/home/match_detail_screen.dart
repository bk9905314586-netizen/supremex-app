import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';
import 'match_join_screen.dart';

class MatchDetailScreen extends StatefulWidget {
  final String uid;
  final String matchId;
  final String tabType;
  final String modeName;

  const MatchDetailScreen({super.key, required this.uid, required this.matchId, required this.tabType, this.modeName = 'FULL MAP'});

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  int _tab = 0;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  DateTime? _parseSchedule(String raw) {
    try {
      final parts = raw.trim().split(' ');
      if (parts.length < 2) return null;
      final d = parts[0].split('/');
      final t = parts[1].split(':');
      int hour = int.parse(t[0]);
      final min = int.parse(t[1]);
      if (parts.length >= 3) {
        final ampm = parts[2].toLowerCase();
        if (ampm == 'pm' && hour < 12) hour += 12;
        if (ampm == 'am' && hour == 12) hour = 0;
      }
      return DateTime(int.parse(d[2]), int.parse(d[1]), int.parse(d[0]), hour, min);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: dbRef.child('tournaments/${widget.matchId}').onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.snapshot.exists) {
          return const Scaffold(backgroundColor: kBgBlack, body: Center(child: CircularProgressIndicator(color: kAccentPurple)));
        }

        final match = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
        final title = (match['title'] ?? 'Match Details').toString();
        final banner = (match['bannerImage'] ?? '').toString();
        final teamType = (match['teamType'] ?? 'Solo').toString();
        final entryFee = (match['entryFee'] ?? '0').toString();
        final matchType = (match['matchType'] ?? 'PAID').toString();
        final mapName = (match['mapName'] ?? 'BERMUDA').toString();
        final schedule = (match['schedule'] ?? '').toString();
        final prizePool = (match['prizePool'] ?? '0').toString();
        final perKill = (match['perKill'] ?? '0').toString();
        final rules = (match['rules'] ?? 'No rules specified.').toString();
        final roomId = (match['roomId'] ?? '').toString();
        final roomPass = (match['roomPass'] ?? '').toString();
        final status = (match['status'] ?? widget.tabType).toString().toLowerCase();

        final joinedMap = (match['joinedPlayers'] is Map) ? Map<String, dynamic>.from(match['joinedPlayers']) : <String, dynamic>{};
        final isJoined = joinedMap.containsKey(widget.uid);

        final matchDateTime = _parseSchedule(schedule);
        Duration? diff = matchDateTime?.difference(_now);
        final bool within5Min = diff != null && diff.inSeconds > 0 && diff.inSeconds <= 300;
        final bool timeReached = diff != null && diff.inSeconds <= 0;

        return Scaffold(
          backgroundColor: kBgBlack,
          appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: Text(title, maxLines: 2, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold))),
          body: Column(
            children: [
              SizedBox(height: 136, width: double.infinity, child: safeNetworkImage(banner, fit: BoxFit.cover)),
              Container(
                color: kBgBlack,
                height: 38,
                child: Row(
                  children: [
                    Expanded(child: GestureDetector(onTap: () => setState(() => _tab = 0), child: Center(child: Text('DESCRIPTION', style: TextStyle(color: _tab == 0 ? kAccentOrange : Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold))))),
                    Expanded(child: GestureDetector(onTap: () => setState(() => _tab = 1), child: Center(child: Text('JOINED MEMBER', style: TextStyle(color: _tab == 1 ? kAccentOrange : Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold))))),
                  ],
                ),
              ),
              Expanded(
                child: _tab == 0
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (status == 'ongoing' || within5Min || roomId.isNotEmpty)
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kAccentOrange, width: 1.2)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('ROOM ID & PASSWORD', style: TextStyle(color: kAccentOrange, fontSize: 12, fontWeight: FontWeight.w900)),
                                    const SizedBox(height: 6),
                                    if (!isJoined)
                                      const Text('Join this match to view Room ID & Password.', style: TextStyle(color: Colors.white70, fontSize: 12))
                                    else if (within5Min && roomId.isEmpty)
                                      Text('Room ID & Pass releasing in ${diff!.inMinutes.toString().padLeft(2, '0')}:${(diff.inSeconds % 60).toString().padLeft(2, '0')}', style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold))
                                    else if (roomId.isNotEmpty && (timeReached || status == 'ongoing'))
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('Room ID: $roomId', style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)),
                                              const SizedBox(height: 3),
                                              Text('Password: $roomPass', style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple),
                                            onPressed: () {
                                              Clipboard.setData(ClipboardData(text: 'ID: $roomId | Pass: $roomPass'));
                                              showAppToast(context, 'Room ID & Pass Copied');
                                            },
                                            child: const Text('COPY', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                          ),
                                        ],
                                      )
                                    else
                                      const Text('Room ID & Password will appear 5 minutes before match time.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  ],
                                ),
                              ),
                            Text(title, style: const TextStyle(color: kAccentOrange, fontSize: 14, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [_whitePill('Team : $teamType'), _whitePill('Entry Fee : ', trailingCoin: entryFee), _whitePill('Match Type : $matchType'), _whitePill('Map : $mapName'), _whitePill('Match Schedule : $schedule')],
                            ),
                            const SizedBox(height: 12),
                            const Text('Price Details', style: TextStyle(color: kAccentOrange, fontSize: 14, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Wrap(spacing: 8, runSpacing: 8, children: [_whitePill('Winning Prize : $prizePool'), _whitePill('Per Kill : $perKill')]),
                            const SizedBox(height: 12),
                            const Text('About this Match', style: TextStyle(color: kAccentOrange, fontSize: 14, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Center(child: Text('Rules and Regulations', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w900))),
                                  const SizedBox(height: 10),
                                  Text(rules, style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w600, height: 1.4)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: joinedMap.length,
                        separatorBuilder: (_, __) => const Divider(color: Colors.white24),
                        itemBuilder: (_, idx) {
                          final p = Map<String, dynamic>.from(joinedMap.values.elementAt(idx) as Map);
                          final slot = p['slotNumber'] ?? (idx + 1);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text('#$slot.    ${p['ign'] ?? p['username'] ?? 'Player'}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                          );
                        },
                      ),
              ),
              if (status == 'upcoming')
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: isJoined ? Colors.grey.shade800 : kAccentPurple, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero)),
                    onPressed: isJoined ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => SelectMatchPositionScreen(uid: widget.uid, matchId: widget.matchId, modeName: widget.modeName))),
                    child: Text(isJoined ? 'ALREADY JOINED' : 'JOIN NOW', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _whitePill(String text, {String? trailingCoin}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
          if (trailingCoin != null) ...[const GoldCoinIcon(size: 14), Text(' : $trailingCoin', style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold))]
        ],
      ),
    );
  }
}
