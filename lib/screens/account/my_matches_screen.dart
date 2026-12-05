import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import '../../core/firebase_service.dart';
import '../home/match_list_screen.dart';

class SkeletonMatchLoader extends StatefulWidget {
  const SkeletonMatchLoader({super.key});

  @override
  State<SkeletonMatchLoader> createState() => _SkeletonMatchLoaderState();
}

class _SkeletonMatchLoaderState extends State<SkeletonMatchLoader> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 0.95).animate(_ctrl),
      child: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: 3,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF3A3A3A), borderRadius: BorderRadius.circular(8)),
          child: Column(
            children: [
              Row(
                children: [
                  Container(width: 58, height: 58, color: Colors.black),
                  const SizedBox(width: 14),
                  Expanded(child: Column(children: [Container(height: 16, color: Colors.black), const SizedBox(height: 10), Container(height: 16, margin: const EdgeInsets.symmetric(horizontal: 18), color: Colors.black)])),
                ],
              ),
              const SizedBox(height: 16),
              Row(children: [Expanded(child: Container(height: 16, color: Colors.black)), const SizedBox(width: 12), Expanded(child: Container(height: 16, color: Colors.black)), const SizedBox(width: 12), Expanded(child: Container(height: 16, color: Colors.black))]),
              const SizedBox(height: 12),
              Row(children: [Expanded(child: Container(height: 16, color: Colors.black)), const SizedBox(width: 12), Expanded(child: Container(height: 16, color: Colors.black)), const SizedBox(width: 12), Expanded(child: Container(height: 16, color: Colors.black))]),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Column(children: [Container(height: 8, color: Colors.black), const SizedBox(height: 8), Container(height: 8, color: Colors.black)])),
                  const SizedBox(width: 14),
                  Container(width: 82, height: 34, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(6))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyMatchesScreen extends StatefulWidget {
  final String uid;
  final int initialTab;

  const MyMatchesScreen({super.key, required this.uid, this.initialTab = 1});

  @override
  State<MyMatchesScreen> createState() => _MyMatchesScreenState();
}

class _MyMatchesScreenState extends State<MyMatchesScreen> {
  late int _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final statusFilter = _tab == 0 ? 'ongoing' : (_tab == 1 ? 'upcoming' : 'results');

    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(
        backgroundColor: kHeaderPurple,
        elevation: 0,
        title: const Text('My Matches', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(38), child: Row(children: [_tabItem('ONGOING', 0), _tabItem('UPCOMING', 1), _tabItem('RESULTS', 2)])),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.child('tournaments').onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SkeletonMatchLoader();
          }

          final List<Map<String, dynamic>> joinedMatches = [];
          if (snapshot.hasData && snapshot.data!.snapshot.exists && snapshot.data!.snapshot.value is Map) {
            final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
            raw.forEach((id, val) {
              if (val is Map) {
                final m = Map<String, dynamic>.from(val);
                m['id'] = id;
                final players = m['joinedPlayers'] is Map ? Map<String, dynamic>.from(m['joinedPlayers']) : {};
                if (players.containsKey(widget.uid) && (m['status'] ?? 'upcoming').toString().toLowerCase() == statusFilter) joinedMatches.add(m);
              }
            });
          }

          if (joinedMatches.isEmpty) {
            return Center(child: Text(_tab == 0 ? 'No Ongoing Match Found.' : (_tab == 1 ? 'No Upcoming Match Found.' : 'No Results Match Found.'), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: joinedMatches.length,
            itemBuilder: (_, i) => TournamentCardWidget(uid: widget.uid, match: joinedMatches[i], tabType: statusFilter),
          );
        },
      ),
    );
  }

  Widget _tabItem(String label, int idx) {
    final active = _tab == idx;
    return Expanded(
      child: GestureDetector(onTap: () => setState(() => _tab = idx), child: Container(height: 38, alignment: Alignment.center, child: Text(label, style: TextStyle(color: active ? kAccentOrange : Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)))),
    );
  }
}
