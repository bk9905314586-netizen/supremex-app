import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';

class MyProfileScreen extends StatefulWidget {
  final String uid;
  final Map<String, dynamic> userData;

  const MyProfileScreen({super.key, required this.uid, required this.userData});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  late TextEditingController _firstCtrl;
  late TextEditingController _lastCtrl;
  late TextEditingController _dobCtrl;
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();

  String _gender = 'Male';
  String _selectedAvatar = '';
  bool _obscureOld = true;
  bool _obscureNew = true;

  @override
  void initState() {
    super.initState();
    _firstCtrl = TextEditingController(text: (widget.userData['firstName'] ?? '').toString());
    _lastCtrl = TextEditingController(text: (widget.userData['lastName'] ?? '').toString());
    _dobCtrl = TextEditingController(text: (widget.userData['dob'] ?? '').toString());
    _gender = (widget.userData['gender'] ?? 'Male').toString();
    _selectedAvatar = (widget.userData['avatarUrl'] ?? '').toString();
  }

  void _openAdminAvatarPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: kHeaderPurple,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose Profile Avatar', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            StreamBuilder<DatabaseEvent>(
              stream: dbRef.child('avatars').onValue,
              builder: (context, snapshot) {
                final List<String> urls = [''];
                if (snapshot.hasData && snapshot.data!.snapshot.exists && snapshot.data!.snapshot.value is Map) {
                  final raw = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
                  for (var v in raw.values) {
                    if (v is Map && (v['url'] ?? '').toString().isNotEmpty) urls.add(v['url'].toString());
                  }
                }
                return GridView.builder(
                  shrinkWrap: true,
                  itemCount: urls.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 12, mainAxisSpacing: 12),
                  itemBuilder: (_, i) {
                    final u = urls[i];
                    final isSel = _selectedAvatar == u;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedAvatar = u);
                        Navigator.pop(ctx);
                      },
                      child: Container(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: isSel ? kAccentOrange : Colors.white24, width: isSel ? 2.5 : 1)), child: ClipOval(child: safeNetworkImage(u))),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateProfile() async {
    await dbRef.child('users/${widget.uid}').update({
      'firstName': _firstCtrl.text.trim(),
      'lastName': _lastCtrl.text.trim(),
      'dob': _dobCtrl.text.trim(),
      'gender': _gender,
      'avatarUrl': _selectedAvatar,
    });
    if (mounted) showAppToast(context, 'Profile Updated Successfully');
  }

  Future<void> _resetPassword() async {
    final currentPass = (widget.userData['password'] ?? '').toString();
    if (_oldPassCtrl.text.trim() != currentPass) {
      showAppToast(context, 'Old Password is incorrect');
      return;
    }
    if (_newPassCtrl.text.trim().length < 4) {
      showAppToast(context, 'Enter valid New Password');
      return;
    }
    await dbRef.child('users/${widget.uid}').update({'password': _newPassCtrl.text.trim()});
    _oldPassCtrl.clear();
    _newPassCtrl.clear();
    if (mounted) showAppToast(context, 'Password Reset Successfully');
  }

  @override
  Widget build(BuildContext context) {
    final username = (widget.userData['username'] ?? '').toString();
    final email = (widget.userData['email'] ?? '').toString();
    final phone = (widget.userData['phone'] ?? '').toString();
    final code = (widget.userData['countryCode'] ?? '+91').toString();

    return Scaffold(
      backgroundColor: kBgBlack,
      appBar: AppBar(backgroundColor: kHeaderPurple, elevation: 0, title: const Text('My Profile', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edit Profile', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Center(
              child: GestureDetector(
                onTap: _openAdminAvatarPicker,
                child: Stack(
                  children: [
                    Container(width: 82, height: 82, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white24, width: 1.5)), child: ClipOval(child: safeNetworkImage(_selectedAvatar))),
                    Positioned(right: 0, bottom: 0, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: kAccentPurple, shape: BoxShape.circle), child: const Icon(Icons.edit, color: Colors.white, size: 13))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('First Name', style: TextStyle(color: kAccentOrange, fontSize: 11.5, fontWeight: FontWeight.bold)),
                      TextField(controller: _firstCtrl, style: const TextStyle(color: Colors.white, fontSize: 14), decoration: const InputDecoration(isDense: true, enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: kAccentOrange, width: 1.5)), focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: kAccentOrange, width: 1.5)))),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Last Name', style: TextStyle(color: Colors.white54, fontSize: 11.5)),
                      TextField(controller: _lastCtrl, style: const TextStyle(color: Colors.white, fontSize: 14), decoration: const InputDecoration(isDense: true, enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54)), focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: kAccentOrange)))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _lockedField('Username *', username),
            const SizedBox(height: 14),
            _lockedField('Email Address', email),
            const SizedBox(height: 14),
            const Text('Mobile Number', style: TextStyle(color: Colors.white54, fontSize: 11.5)),
            Row(
              children: [
                Text('$code  ▾', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(width: 16),
                Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 8), decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white54))), child: Text(phone, style: const TextStyle(color: Colors.white, fontSize: 14)))),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _dobCtrl,
              readOnly: true,
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: DateTime(2006), firstDate: DateTime(1970), lastDate: DateTime.now());
                if (picked != null) setState(() => _dobCtrl.text = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}');
              },
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(hintText: 'Date of Birth', hintStyle: TextStyle(color: Colors.white54, fontSize: 14), enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54))),
            ),
            const SizedBox(height: 16),
            Row(children: [const Text('Gender:', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)), const SizedBox(width: 14), _genderRadio('Male'), const SizedBox(width: 16), _genderRadio('Female')]),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), onPressed: _updateProfile, child: const Text('UPDATE PROFILE', style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold))),
            ),
            const SizedBox(height: 22),
            const Text('Reset Password', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _oldPassCtrl,
              obscureText: _obscureOld,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(hintText: 'Old Password', hintStyle: const TextStyle(color: Colors.white54), suffixIcon: IconButton(icon: Icon(_obscureOld ? Icons.visibility : Icons.visibility_off, color: Colors.white, size: 19), onPressed: () => setState(() => _obscureOld = !_obscureOld)), enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54))),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _newPassCtrl,
              obscureText: _obscureNew,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(hintText: 'New Password', hintStyle: const TextStyle(color: Colors.white54), suffixIcon: IconButton(icon: Icon(_obscureNew ? Icons.visibility : Icons.visibility_off, color: Colors.white, size: 19), onPressed: () => setState(() => _obscureNew = !_obscureNew)), enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54))),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), onPressed: _resetPassword, child: const Text('RESET', style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lockedField(String label, String val) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11.5)), Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 8), decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white54))), child: Text(val, style: const TextStyle(color: Colors.white, fontSize: 14)))]);
  }

  Widget _genderRadio(String val) {
    final sel = _gender == val;
    return GestureDetector(
      onTap: () => setState(() => _gender = val),
      child: Row(children: [Container(width: 18, height: 18, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kAccentOrange, width: 1.8)), child: sel ? Center(child: Container(width: 9, height: 9, decoration: const BoxDecoration(shape: BoxShape.circle, color: kAccentOrange))) : null), const SizedBox(width: 6), Text(val, style: const TextStyle(color: Colors.white, fontSize: 13.5))]),
    );
  }
}
