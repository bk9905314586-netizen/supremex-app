import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';

class MatchDetailScreen extends StatefulWidget {
  final Map<String, dynamic> matchData;
  const MatchDetailScreen({super.key, required this.matchData});

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool joining = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> _joinMatch() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final gameNameCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: const Text('Enter In-Game Name (IGN)', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: gameNameCtrl,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Exact Free Fire Name',
            hintStyle: TextStyle(color: Colors.white54),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPurple),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm Join', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true || gameNameCtrl.text.trim().isEmpty) return;

    setState(() => joining = true);
    try {
      final matchId = widget.matchData['id'];
      final fee = double.tryParse(widget.matchData['entryFee']?.toString() ?? '0') ?? 0;
      final userRef = FirebaseDatabase.instance.ref('users/$uid');
      final snap = await userRef.get();
      final userMap = snap.value as Map? ?? {};
      final dep = double.tryParse(userMap['depositBalance']?.toString() ?? '0') ?? 0;
      final win = double.tryParse(userMap['winningBalance']?.toString() ?? '0') ?? 0;

      if ((dep + win) < fee) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Insufficient Balance! Pehle Add Money karein.')),
          );
        }
        return;
      }

      // Deduct entry fee from deposit first, then winning
      double newDep = dep;
      double newWin = win;
      if (dep >= fee) {
        newDep -= fee;
      } else {
        final rem = fee - dep;
        newDep = 0;
        newWin -= rem;
      }

      await userRef.update({
        'depositBalance': newDep,
        'winningBalance': newWin,
      });

      await FirebaseDatabase.instance
          .ref('matches/$matchId/joinedMembers/$uid')
          .set(gameNameCtrl.text.trim());

      final currentJoined = int.tryParse(widget.matchData['joinedCount']?.toString() ?? '0') ?? 0;
      await FirebaseDatabase.instance
          .ref('matches/$matchId')
          .update({'joinedCount': currentJoined + 1});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Match Successfully Joined!')),
        );
      }
    } finally {
      if (mounted) setState(() => joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.matchData;
    final title = m['title']?.toString() ?? 'BATTLE OF WARRIORS | SOLO';
    final matchNumber = m['matchNumber']?.toString() ?? '148425';
    final teamType = m['teamType']?.toString() ?? 'Solo';
    final entryFee = m['entryFee']?.toString() ?? '7';
    final matchType = m['matchType']?.toString() ?? 'PAID';
    final mapDesc = m['map']?.toString() ?? 'JOIN FAST - GET FASTEST WITHDRAWAL - 100% SAFE';
    final schedule = m['schedule']?.toString() ?? '05/12/2026 09:00 am';
    final prizePool = m['prizePool']?.toString() ?? '290(%)';
    final perKill = m['perKill']?.toString() ?? '6(%)';
    final rules = m['rules']?.toString() ??
        'Mandatory Match Recording: Record matches; failure to comply will result in penalties.\n\nIMPORTANT NOTICES :-\n\n■ Blacklisted Game-ID: Blacklisted Game-IDs require recording proofs for prizes.';

    final joinedMap = m['joinedMembers'] is Map ? Map<String, dynamic>.from(m['joinedMembers']) : {};
    final joinedList = joinedMap.values.map((e) => e.toString()).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(title, maxLines: 2, style: const TextStyle(fontSize: 16)),
      ),
      body: Column(
        children: [
          // Top Banner
          safeNetworkImage(
            m['banner']?.toString(),
            fallbackAsset: 'assets/images/default_banner.png',
            width: double.infinity,
            height: 165,
          ),
          // Tabs: DESCRIPTION | JOINED MEMBER
          TabBar(
            controller: _tabController,
            indicatorColor: Colors.transparent,
            labelColor: AppColors.accentOrange,
            unselectedLabelColor: Colors.white,
            labelStyle: const TextStyle(fontFamily: 'Rajdhani', fontSize: 15, fontWeight: FontWeight.w700),
            tabs: const [
              Tab(text: 'DESCRIPTION'),
              Tab(text: 'JOINED MEMBER'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: DESCRIPTION (Screenshots 20 & 21)
                SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$title - Match #$matchNumber',
                        style: const TextStyle(
                          color: AppColors.accentOrange,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _whiteChip('Team : $teamType'),
                          _whiteChipWithCoin('Entry Fee ', entryFee),
                          _whiteChip('Match Type : $matchType'),
                          _whiteChip('Map :   $mapDesc'),
                          _whiteChip('Match Schedule : $schedule'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Price Details',
                        style: TextStyle(color: AppColors.accentOrange, fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _whiteChip('Winning Prize : $prizePool'),
                          _whiteChip('Per Kill : $perKill'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'About this Match',
                        style: TextStyle(color: AppColors.accentOrange, fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      // White Rules & Regulations Card (Screenshots 20 & 21)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(
                              child: Text(
                                'Rules and Regulations',
                                style: TextStyle(color: Colors.black, fontSize: 21, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Joining Instructions :-',
                              style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              rules,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Tab 2: JOINED MEMBER (Screenshot 22)
                joinedList.isEmpty
                    ? const Center(
                        child: Text('No Members Joined Yet.', style: TextStyle(color: Colors.white70, fontSize: 16)),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: joinedList.length,
                        separatorBuilder: (_, __) => const Divider(color: Colors.white24),
                        itemBuilder: (context, idx) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Text(
                                  '${idx + 1}.',
                                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(width: 22),
                                Text(
                                  joinedList[idx],
                                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SizedBox(
        height: 52,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryPurple,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
          onPressed: joining ? null : _joinMatch,
          child: Text(
            joining ? 'JOINING...' : 'JOIN NOW',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  Widget _whiteChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5)),
      child: Text(
        text,
        style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _whiteChipWithCoin(String prefix, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(prefix, style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700)),
          const Icon(Icons.monetization_on, color: Colors.amber, size: 17),
          Text(' : $value', style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
