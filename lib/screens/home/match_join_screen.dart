import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';

class SelectMatchPositionScreen extends StatefulWidget {
  final String uid;
  final String matchId;
  final String modeName;

  const SelectMatchPositionScreen({super.key, required this.uid, required this.matchId, required this.modeName});

  @override
  State<SelectMatchPositionScreen> createState() => _SelectMatchPositionScreenState();
}

class _SelectMatchPositionScreenState extends State<SelectMatchPositionScreen> {
  int? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: dbRef.child('tournaments/${widget.matchId}').onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.snapshot.exists) {
          return const Scaffold(backgroundColor: kBgBlack, body: Center(child: CircularProgressIndicator(color: kAccentPurple)));
        }

        final match = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
        final title = (match['title'] ?? 'Select Position').toString();
        final maxSlots = int.tryParse((match['maxSlots'] ?? 48).toString()) ?? 48;

        final Set<int> bookedSlots = {};
        if (match['joinedPlayers'] is Map) {
          final players = Map<String, dynamic>.from(match['joinedPlayers'] as Map);
          for (var p in players.values) {
            if (p is Map && p['slotNumber'] != null) {
              final s = int.tryParse(p['slotNumber'].toString());
              if (s != null) bookedSlots.add(s);
            }
          }
        }

        if (_selectedSlot != null && bookedSlots.contains(_selectedSlot)) {
          _selectedSlot = null;
        }

        return Scaffold(
          backgroundColor: kBgBlack,
          appBar: AppBar(
            backgroundColor: kHeaderPurple,
            elevation: 0,
            title: Text(title, maxLines: 2, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(34),
              child: Padding(padding: EdgeInsets.only(bottom: 10), child: Text('Select Match Position', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 14, mainAxisSpacing: 18, childAspectRatio: 2.1),
                  itemCount: maxSlots,
                  itemBuilder: (_, idx) {
                    final slotNum = idx + 1;
                    final isBooked = bookedSlots.contains(slotNum);
                    final isSelected = _selectedSlot == slotNum;

                    return GestureDetector(
                      onTap: () {
                        if (isBooked) {
                          showAppToast(context, 'Slot #$slotNum already booked');
                        } else {
                          setState(() => _selectedSlot = slotNum);
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 24,
                            child: Text('$slotNum', textAlign: TextAlign.right, style: TextStyle(color: isBooked ? Colors.white38 : Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 21,
                            height: 21,
                            decoration: BoxDecoration(
                              color: isBooked ? Colors.grey.shade800 : (isSelected ? kAccentOrange : Colors.transparent),
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(color: isBooked ? Colors.grey.shade600 : kAccentOrange, width: 1.8),
                            ),
                            child: isBooked
                                ? const Icon(Icons.lock, color: Colors.white54, size: 13)
                                : (isSelected ? const Icon(Icons.check, color: Colors.black, size: 15) : null),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    onPressed: () {
                      if (_selectedSlot == null) {
                        showAppToast(context, 'Please select a slot number');
                        return;
                      }
                      Navigator.push(context, MaterialPageRoute(builder: (_) => JoiningMatchConfirmScreen(uid: widget.uid, matchId: widget.matchId, slotNumber: _selectedSlot!, modeName: widget.modeName)));
                    },
                    child: const Text('JOIN NOW', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class JoiningMatchConfirmScreen extends StatefulWidget {
  final String uid;
  final String matchId;
  final int slotNumber;
  final String modeName;

  const JoiningMatchConfirmScreen({super.key, required this.uid, required this.matchId, required this.slotNumber, required this.modeName});

  @override
  State<JoiningMatchConfirmScreen> createState() => _JoiningMatchConfirmScreenState();
}

class _JoiningMatchConfirmScreenState extends State<JoiningMatchConfirmScreen> {
  String _ignName = '';
  bool _joining = false;

  void _openAddInfoDialog() {
    final ctrl = TextEditingController(text: _ignName);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: kBgBlack,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.white12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: kHeaderPurple, borderRadius: BorderRadius.circular(6)),
                child: const Center(child: Text('Join Match', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: ctrl,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: '${widget.modeName.toUpperCase()}  Name',
                  hintStyle: const TextStyle(color: Colors.white70, fontSize: 14),
                  enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: kAccentOrange)),
                ),
              ),
              const SizedBox(height: 14),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Make sure you have entered correct\ninformation', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w500)),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD9534F), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('CANCEL', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                        onPressed: () {
                          if (ctrl.text.trim().isEmpty) {
                            showAppToast(context, 'Enter In-Game Name first');
                            return;
                          }
                          setState(() => _ignName = ctrl.text.trim());
                          Navigator.pop(ctx);
                        },
                        child: const Text('JOIN', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmFinalJoin(double currentBal, int entryFee, Map<String, dynamic> userData) async {
    if (_ignName.trim().isEmpty) {
      showAppToast(context, 'Click "Add info" and enter Game Name');
      return;
    }
    if (currentBal < entryFee) {
      showAppToast(context, 'Insufficient Wallet Balance');
      return;
    }

    setState(() => _joining = true);
    try {
      final matchSnap = await dbRef.child('tournaments/${widget.matchId}/joinedPlayers').get();
      if (matchSnap.exists && matchSnap.value is Map) {
        final existing = Map<String, dynamic>.from(matchSnap.value as Map);
        for (var p in existing.values) {
          if (p is Map && int.tryParse((p['slotNumber'] ?? '').toString()) == widget.slotNumber) {
            if (!mounted) return;
            setState(() => _joining = false);
            showAppToast(context, 'Slot #${widget.slotNumber} was just booked! Pick another.');
            Navigator.pop(context);
            return;
          }
        }
      }

      double dep = double.tryParse((userData['deposited'] ?? 0).toString()) ?? 0;
      double win = double.tryParse((userData['winning'] ?? 0).toString()) ?? 0;
      if (dep >= entryFee) {
        dep -= entryFee;
      } else {
        final rem = entryFee - dep;
        dep = 0;
        win -= rem;
      }

      await dbRef.child('users/${widget.uid}').update({
        'deposited': dep,
        'winning': win,
        'matchesPlayed': (int.tryParse((userData['matchesPlayed'] ?? 0).toString()) ?? 0) + 1,
      });

      await dbRef.child('tournaments/${widget.matchId}/joinedPlayers/${widget.uid}').set({
        'uid': widget.uid,
        'username': userData['username'] ?? 'Player',
        'ign': _ignName.trim(),
        'slotNumber': widget.slotNumber,
        'joinedAt': formatDateNow(),
      });

      if (!mounted) return;
      setState(() => _joining = false);
      showAppToast(context, 'Match Joined on Position #${widget.slotNumber}!');
      Navigator.pop(context);
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _joining = false);
        showAppToast(context, 'Failed to join match');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: dbRef.child('users/${widget.uid}').onValue,
      builder: (context, userSnap) {
        final uData = (userSnap.hasData && userSnap.data!.snapshot.value is Map) ? Map<String, dynamic>.from(userSnap.data!.snapshot.value as Map) : <String, dynamic>{};
        final dep = double.tryParse((uData['deposited'] ?? 0).toString()) ?? 0;
        final win = double.tryParse((uData['winning'] ?? 0).toString()) ?? 0;
        final totalBal = dep + win;

        return StreamBuilder<DatabaseEvent>(
          stream: dbRef.child('tournaments/${widget.matchId}').onValue,
          builder: (context, matchSnap) {
            final mData = (matchSnap.hasData && matchSnap.data!.snapshot.value is Map) ? Map<String, dynamic>.from(matchSnap.data!.snapshot.value as Map) : <String, dynamic>{};
            final fee = int.tryParse((mData['entryFee'] ?? 0).toString()) ?? 0;

            return Scaffold(
              backgroundColor: kBgBlack,
              appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('Joining Match', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
              body: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 78,
                              height: 74,
                              decoration: BoxDecoration(color: const Color(0xFFFFB300), borderRadius: BorderRadius.circular(14)),
                              child: const Center(child: Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF4E342E), size: 46)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _balRow('Your Current Balance : ', totalBal.toStringAsFixed(2)),
                                  const SizedBox(height: 10),
                                  _balRow('Match Entry Fee Per Person : ', '$fee'),
                                  const SizedBox(height: 10),
                                  _balRow('Total Payable Amount : ', '$fee'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                color: kHeaderPurple,
                                child: const Center(child: Text('Selected Position', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))),
                              ),
                              Container(
                                padding: const EdgeInsets.fromLTRB(16, 26, 16, 14),
                                color: Colors.white,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Team 1', style: TextStyle(color: Colors.black87, fontSize: 13.5, fontWeight: FontWeight.bold)),
                                    Text(_ignName.isEmpty ? '${widget.slotNumber}' : '${widget.slotNumber} ($_ignName)', style: const TextStyle(color: Colors.black87, fontSize: 13.5, fontWeight: FontWeight.bold)),
                                    GestureDetector(
                                      onTap: _openAddInfoDialog,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(color: kHeaderPurple, borderRadius: BorderRadius.circular(5)),
                                        child: Text(_ignName.isEmpty ? 'Add info' : 'Edit info', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD9534F), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('CANCEL', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                                  onPressed: _joining ? null : () => _confirmFinalJoin(totalBal, fee, uData),
                                  child: const Text('JOIN', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 48),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Note - Please Enter Your In Game\nUsername/Name.', style: TextStyle(color: kAccentOrange, fontSize: 15, fontWeight: FontWeight.bold, height: 1.3)),
                        ),
                      ],
                    ),
                  ),
                  if (_joining) const SupremeLoaderOverlay(),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _balRow(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold))),
        const GoldCoinIcon(size: 15),
        const SizedBox(width: 4),
        Text(val, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
