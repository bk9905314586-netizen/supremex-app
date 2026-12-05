import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

final DatabaseReference dbRef = FirebaseDatabase.instanceFor(
  app: Firebase.app(),
  databaseURL: 'https://supremex-27bb2-default-rtdb.asia-southeast1.firebasedatabase.app',
).ref();

String formatDateNow() {
  final now = DateTime.now();
  return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
}
