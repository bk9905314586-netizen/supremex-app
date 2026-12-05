import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class FirebaseService {
  static final DatabaseReference _db = FirebaseDatabase.instance.ref();
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get currentUid => _auth.currentUser?.uid;

  static DatabaseReference get appConfigRef => _db.child('app_config');
  static DatabaseReference get exclusiveCardsRef => _db.child('exclusive_cards');
  static DatabaseReference get slidersRef => _db.child('sliders');
  static DatabaseReference get earnBannersRef => _db.child('earn_banners');
  static DatabaseReference get matchesRef => _db.child('matches');
  static DatabaseReference get usersRef => _db.child('users');

  static DatabaseReference userRef(String uid) => _db.child('users/$uid');
  static DatabaseReference gameModesRef(String parentCardId) =>
      _db.child('game_modes/$parentCardId');
  static DatabaseReference userTransactionsRef(String uid) =>
      _db.child('transactions/$uid');

  /// Join a match and deduct entry fee safely
  static Future<String?> joinMatch({
    required String matchId,
    required String inGameName,
    required double entryFee,
    required int currentJoined,
  }) async {
    final uid = currentUid;
    if (uid == null) return 'User logged in nahi hai';

    final uRef = userRef(uid);
    final snap = await uRef.get();
    final data = snap.value as Map? ?? {};

    final dep = double.tryParse(data['depositBalance']?.toString() ?? '0') ?? 0;
    final win = double.tryParse(data['winningBalance']?.toString() ?? '0') ?? 0;

    if ((dep + win) < entryFee) {
      return 'Insufficient Balance! Pehle Add Money karein.';
    }

    double newDep = dep;
    double newWin = win;
    if (dep >= entryFee) {
      newDep -= entryFee;
    } else {
      final rem = entryFee - dep;
      newDep = 0;
      newWin -= rem;
    }

    await uRef.update({
      'depositBalance': newDep,
      'winningBalance': newWin,
    });

    await _db.child('matches/$matchId/joinedMembers/$uid').set(inGameName);
    await _db.child('matches/$matchId').update({
      'joinedCount': currentJoined + 1,
    });

    return null; // null = success
  }
}
