import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';
import '../account/my_matches_screen.dart';
import 'match_detail_screen.dart';
import 'match_join_screen.dart';
import 'match_result_screen.dart';

class TournamentListScreen extends StatefulWidget {
  final String uid;
  final String cardKey;
  final String modeId;
  final String modeName;

  const TournamentListScreen({super.key, required this.uid, required this.cardKey, required this.modeId, required this.modeName});

  @override
  State<TournamentListScreen> createState() => _TournamentListScreenState();
}

class _TournamentListScreenState extends State<TournamentListScreen> {
  int _selectedTab = 1;

  @override
  Widget build(BuildContext context) {
    final statusFilter = _selectedTab == 0 ? 'ongoing' : (_selectedTab == 1 ? 'upcoming' : 'results');

    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(
        backgroundColor: kHeaderPurple,
        elevation: 0,
        title: Text(widget.modeName.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(38),
          child: Row(children: [_topTab('ONGOING', 0), _topTab('UPCOMING', 1), _topTab('RESULTS', 2)]),
        ),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('tournaments').onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SkeletonMatchLoader();
          }

          final List<Map<String, dynamic>> matches = [];
          if (snapshot.hasData && snapshot.data!.snapshot.exists && snapshot.data!.snapshot.value is Map) {
            final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
            raw.forEach((id, val) {
              if (val is Map) {
                final m = Map<String, dynamic>.from(val);
                m['id'] = id;
                if (m['cardKey'] == widget.cardKey && m['modeId'] == widget.modeId && (m['status'] ?? 'upcoming').toString().toLowerCase() == statusFilter) {
                  matches.add(m);
                }
              }
            });
          }

          if (matches.isEmpty) {
            return Center(
              child: Text(
                _selectedTab == 0 ? 'No Ongoing Match Found.' : (_selectedTab == 1 ? 'No Upcoming Match Found.' : 'No Match Result Found.'),
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: matches.length,
            itemBuilder: (_, i) => TournamentCardWidget(uid: widget.uid, match: matches[i], tabType: statusFilter, modeName: widget.modeName),
          );
        },
      ),
    );
  }

  Widget _topTab(String title, int index) {
    final active = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _selectedTab = index),
        child: Container(height: 38, alignment: Alignment.center, child: Text(title, style: TextStyle(color: active ? kAccentOrange : Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold))),
      ),
    );
  }
}

class TournamentCardWidget extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> match;
  final String tabType;
  final String modeName;

  const TournamentCardWidget({super.key, required this.uid, required this.match, required this.tabType, this.modeName = 'FULL MAP'});

  void _showPrizePoolPopup(BuildContext context) {
    final title = (match['title'] ?? 'Match').toString();
    final prizeDetails = (match['prizeBreakdown'] ?? 'TOP#1 => ₹${match['prizePool'] ?? 0}\nBOOYAH PRIZE GIVEN ON FULL SLOTS').toString();

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: const BoxDecoration(color: kHeaderPurple, borderRadius: BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14))),
                    child: Column(
                      children: [
                        const Text('PRIZE POOL', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Align(alignment: Alignment.centerLeft, child: Text(prizeDetails, style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w700, height: 1.45))),
                  ),
                ],
              ),
            ),
            Positioned(
              right: -6,
              top: -14,
              child: GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(width: 30, height: 30, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.close, color: Colors.black, size: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final banner = (match['bannerImage'] ?? '').toString();
    final teamType = (match['teamType'] ?? 'Solo').toString();
    final stripText = (match['stripText'] ?? 'JOIN FAST – GET FASTEST WITHDRAWAL – 100% SAFE').toString();
    final title = (match['title'] ?? 'Tournament Match').toString();
    final schedule = (match['schedule'] ?? '06/12/2026 09:00 am').toString();
    final prizePool = (match['prizePool'] ?? '0').toString();
    final perKill = (match['perKill'] ?? '0').toString();
    final entryFee = (match['entryFee'] ?? '0').toString();
    final maxSlots = int.tryParse((match['maxSlots'] ?? 48).toString()) ?? 48;

    final joinedMap = (match['joinedPlayers'] is Map) ? Map<String, dynamic>.from(match['joinedPlayers']) : <String, dynamic>{};
    final joinedCount = joinedMap.length;
    final isUserJoined = joinedMap.containsKey(uid);

    return GestureDetector(
      onTap: () {
        if (tabType == 'results') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => MatchResultDetailScreen(match: match)));
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (_) => MatchDetailScreen(uid: uid, matchId: match['id'], tabType: tabType, modeName: modeName)));
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: kCardPurple, borderRadius: BorderRadius.circular(10), border: Border.all(color: kCardBorder, width: 0.9)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(borderRadius: const BorderRadius.only(topLeft: Radius.circular(9), topRight: Radius.circular(9)), child: SizedBox(height: 132, width: double.infinity, child: safeNetworkImage(banner, fit: BoxFit.cover))),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: kAccentOrange, borderRadius: BorderRadius.circular(5)), child: Text(teamType, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 8),
                      Expanded(child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: kAccentOrange, borderRadius: BorderRadius.circular(5)), child: Text(stripText, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800)))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ClipOval(child: Image.asset(kDefaultLogoAsset, width: 32, height: 32, fit: BoxFit.cover)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w900))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.white12), bottom: BorderSide(color: Colors.white12))),
                    child: Row(
                      children: [
                        Expanded(child: Text(schedule.replaceFirst(' ', '\n'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                        Container(width: 1, height: 34, color: Colors.white12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showPrizePoolPopup(context),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('PRIZE\nPOOL\n₹$prizePool', textAlign: TextAlign.center, style: const TextStyle(color: kAccentOrange, fontSize: 11.5, fontWeight: FontWeight.w900, height: 1.15)),
                                const SizedBox(width: 3),
                                const Icon(Icons.keyboard_arrow_down, color: Colors.white54, size: 16),
                              ],
                            ),
                          ),
                        ),
                        Container(width: 1, height: 34, color: Colors.white12),
                        Expanded(child: Text('PER\nKILL\n₹$perKill', textAlign: TextAlign.center, style: const TextStyle(color: kAccentOrange, fontSize: 11.5, fontWeight: FontWeight.w900, height: 1.15))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (tabType == 'results')
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 34,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7))),
                              onPressed: () async {
                                final url = (match['watchUrl'] ?? '').toString();
                                if (url.isNotEmpty) {
                                  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                } else {
                                  showAppToast(context, 'Video link not added yet');
                                }
                              },
                              child: const Text('WATCH', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 34,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7))),
                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchResultDetailScreen(match: match))),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const GoldCoinIcon(size: 14),
                                  const SizedBox(width: 4),
                                  Text('$entryFee ${isUserJoined ? "JOINED" : "NOT JOINED"} >', style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$joinedCount/$maxSlots', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(value: maxSlots > 0 ? (joinedCount / maxSlots).clamp(0.0, 1.0) : 0, minHeight: 4, backgroundColor: Colors.white12, valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF42A5F5))),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          height: 34,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: tabType == 'ongoing' ? Colors.grey.shade800 : kAccentPurple, padding: const EdgeInsets.symmetric(horizontal: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7))),
                            onPressed: tabType == 'ongoing'
                                ? null
                                : () {
                                    if (isUserJoined) {
                                      showAppToast(context, 'You already joined this match');
                                    } else if (joinedCount >= maxSlots) {
                                      showAppToast(context, 'All Slots Full');
                                    } else {
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => SelectMatchPositionScreen(uid: uid, matchId: match['id'], modeName: modeName)));
                                    }
                                  },
                            child: Row(
                              children: [
                                const GoldCoinIcon(size: 14),
                                const SizedBox(width: 5),
                                Text(tabType == 'ongoing' ? (isUserJoined ? 'JOINED (LIVE)' : 'CLOSED') : (isUserJoined ? 'JOINED ✓' : '$entryFee JOIN >'), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
