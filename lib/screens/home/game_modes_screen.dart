import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import 'match_list_screen.dart';

class GameModesScreen extends StatefulWidget {
  final String parentCardId;
  final String parentTitle;

  const GameModesScreen({
    super.key,
    required this.parentCardId,
    required this.parentTitle,
  });

  @override
  State<GameModesScreen> createState() => _GameModesScreenState();
}

class _GameModesScreenState extends State<GameModesScreen> {
  List> modes = [
    {'id': 'full_map', 'name': 'FULL MAP', 'image': ''},
    {'id': 'survival', 'name': 'SURVIVAL', 'image': ''},
    {'id': 'full_map_2', 'name': 'FULL MAP 2', 'image': ''},
    {'id': 'lw_1v1', 'name': 'LONE WOLF 1V1', 'image': ''},
    {'id': 'lw_2v2', 'name': 'LONE WOLF 2V2', 'image': ''},
    {'id': 'lw_low', 'name': 'LW LOW ENTRY', 'image': ''},
    {'id': 'cs_1v1', 'name': 'CLASH SQUAD 1V1', 'image': ''},
    {'id': 'cs_2v2', 'name': 'CLASH SQUAD', 'image': ''},
    {'id': 'cs_low', 'name': 'CS LOW ENTRY', 'image': ''},
  ];

  @override
  void initState() {
    super.initState();
    _listenModes();
  }

  void _listenModes() {
    FirebaseDatabase.instance
        .ref('game_modes/${widget.parentCardId}')
        .onValue
        .listen((event) {
      final data = event.snapshot.value;
      if (data is Map && mounted) {
        final List> loaded = [];
        data.forEach((key, val) {
          if (val is Map) {
            loaded.add({
              'id': key.toString(),
              'name': val['name']?.toString() ?? 'MODE',
              'image': val['image']?.toString() ?? '',
            });
          }
        });
        if (loaded.isNotEmpty) {
          setState(() => modes = loaded);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Supreme X'),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          childAspectRatio: 0.78,
        ),
        itemCount: modes.length,
        itemBuilder: (context, index) {
          final mode = modes[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MatchListScreen(
                    modeId: mode['id']!,
                    modeName: mode['name']!,
                  ),
                ),
              );
            },
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder, width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: safeNetworkImage(
                        mode['image'],
                        fallbackAsset: 'assets/images/default_logo.png',
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  mode['name']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
