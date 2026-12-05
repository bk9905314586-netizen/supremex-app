import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import 'match_detail_screen.dart';

class MatchListScreen extends StatefulWidget {
  final String modeId;
  final String modeName;

  const MatchListScreen({
    super.key,
    required this.modeId,
    required this.modeName,
  });

  @override
  State<MatchListScreen> createState() => _MatchListScreenState();
}

class _MatchListScreenState extends State<MatchListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List> allMatches = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1); // Default UPCOMING
    _listenMatches();
  }

  void _listenMatches() {
    FirebaseDatabase.instance
        .ref('matches')
        .orderByChild('modeId')
        .equalTo(widget.modeId)
        .onValue
        .listen((event) {
      final data = event.snapshot.value;
      final List> loaded = [];
      if (data is Map) {
        data.forEach((key, val) {
          if (val is Map) {
            final map = Map<String, dynamic>.from(val);
            map['id'] = key.toString();
            loaded.add(map);
          }
        });
      }
      if (mounted) {
        setState(() => allMatches = loaded);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.modeName),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.transparent,
          labelColor: AppColors.accentOrange,
          unselectedLabelColor: Colors.white,
          labelStyle: const TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          tabs: const [
            Tab(text: 'ONGOING'),
            Tab(text: 'UPCOMING'),
            Tab(text: 'RESULTS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMatchList('ongoing'),
          _buildMatchList('upcoming'),
          _buildMatchList('results'),
        ],
      ),
    );
  }

  Widget _buildMatchList(String status) {
    final filtered = allMatches
        .where((m) => (m['status']?.toString().toLowerCase() ?? 'upcoming') == status)
        .toList();

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          'No ${status.toUpperCase()} Matches Found.',
          style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final match = filtered[index];
        return _matchCard(match, isResult: status == 'results');
      },
    );
  }

  Widget _matchCard(Map<String, dynamic> match, {required bool isResult}) {
    final title = match['title']?.toString() ?? 'BATTLE OF WARRIORS | SOLO';
    final matchNumber = match['matchNumber']?.toString() ?? '148425';
    final teamType = match['teamType']?.toString() ?? 'Solo';
    final banner = match['banner']?.toString() ?? '';
    final mapName = match['map']?.toString() ?? 'JOIN FAST - GET FASTEST WITHDRAWAL - 100% SAFE';
    final schedule = match['schedule']?.toString() ?? '05/12/2026 09:00 am';
    final prizePool = match['prizePool']?.toString() ?? '290';
    final perKill = match['perKill']?.toString() ?? '6';
    final entryFee = match['entryFee']?.toString() ?? '7';
    final joined = int.tryParse(match['joinedCount']?.toString() ?? '5') ?? 5;
    final total = int.tryParse(match['totalSlots']?.toString() ?? '48') ?? 48;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MatchDetailScreen(matchData: match),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          color: const Color(0xFF160430),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Match Banner Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
              child: safeNetworkImage(
                banner,
                fallbackAsset: 'assets/images/default_banner.png',
                width: double.infinity,
                height: 165,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Solo Badge + Orange Strip
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD84315),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          teamType,
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.bannerOrange,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            mapName,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Circular Logo + Match Title
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primaryPurple, width: 1.5),
                        ),
                        child: ClipOval(
                          child: safeNetworkImage(
                            '',
                            fallbackAsset: 'assets/images/default_logo.png',
                            width: 44,
                            height: 44,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '$title - Match #$matchNumber',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: Colors.white24, height: 1),

                  // Date/Time | Prize Pool | Per Kill Grid
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              schedule.replaceFirst(' ', '\n'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isResult ? const Color(0xFFFF6E6E) : Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        if (!isResult) const VerticalDivider(color: Colors.white24, width: 1),
                        Expanded(
                          flex: 4,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Column(
                              children: [
                                const Text(
                                  'PRIZE POOL',
                                  style: TextStyle(color: AppColors.accentOrange, fontSize: 13, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  isResult ? '$prizePool(%)' : '₹$prizePool',
                                  style: const TextStyle(color: AppColors.accentOrange, fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!isResult) const VerticalDivider(color: Colors.white24, width: 1),
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Column(
                              children: [
                                const Text(
                                  'PER KILL',
                                  style: TextStyle(color: AppColors.accentOrange, fontSize: 13, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  isResult ? '$perKill(%)' : '₹$perKill',
                                  style: const TextStyle(color: AppColors.accentOrange, fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.white24, height: 1),
                  const SizedBox(height: 12),

                  // Bottom Row: Slots Bar + JOIN button OR WATCH + NOT JOINED (Screenshot 18 vs 19)
                  if (!isResult)
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$joined/$total',
                                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: total > 0 ? (joined / total).clamp(0.0, 1.0) : 0,
                                  minHeight: 6,
                                  backgroundColor: const Color(0xFF3E1832),
                                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF42A5F5)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryPurple,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => MatchDetailScreen(matchData: match)),
                            );
                          },
                          child: Row(
                            children: [
                              const Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                '$entryFee JOIN >',
                                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryPurple,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {},
                            child: const Text(
                              'WATCH',
                              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 6,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryPurple,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => MatchDetailScreen(matchData: match)),
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  '$entryFee NOT JOINED >',
                                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                                ),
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
