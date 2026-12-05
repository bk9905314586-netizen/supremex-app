import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final firstCtrl = TextEditingController();
  final lastCtrl = TextEditingController();
  final userCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final dobCtrl = TextEditingController();
  final oldPassCtrl = TextEditingController();
  final newPassCtrl = TextEditingController();
  String gender = 'Male';

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseDatabase.instance.ref('users/$uid').get().then((snap) {
        final d = snap.value as Map? ?? {};
        if (mounted) {
          setState(() {
            firstCtrl.text = d['firstName']?.toString() ?? '';
            lastCtrl.text = d['lastName']?.toString() ?? '';
            userCtrl.text = d['username']?.toString() ?? '';
            emailCtrl.text = d['email']?.toString() ?? '';
            phoneCtrl.text = d['phone']?.toString() ?? '';
            dobCtrl.text = d['dob']?.toString() ?? '';
            gender = d['gender']?.toString() ?? 'Male';
          });
        }
      });
    }
  }

  Future<void> _updateProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseDatabase.instance.ref('users/$uid').update({
      'firstName': firstCtrl.text.trim(),
      'lastName': lastCtrl.text.trim(),
      'username': userCtrl.text.trim(),
      'dob': dobCtrl.text.trim(),
      'gender': gender,
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile Updated!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edit Profile', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Center(
              child: ClipOval(
                child: safeNetworkImage('', fallbackAsset: 'assets/images/default_logo.png', width: 92, height: 92),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _underField('First Name', firstCtrl)),
                const SizedBox(width: 14),
                Expanded(child: _underField('Last Name', lastCtrl)),
              ],
            ),
            _underField('Username *', userCtrl),
            _underField('Email Address', emailCtrl, enabled: false),
            _underField('Mobile Number', phoneCtrl),
            _underField('Date of Birth', dobCtrl),
            const SizedBox(height: 14),
            Row(
              children: [
                const Text('Gender:', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(width: 14),
                _genderRadio('Male'),
                const SizedBox(width: 16),
                _genderRadio('Female'),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _updateProfile,
                child: const Text('UPDATE PROFILE', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Reset Password', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _underField('Old Password', oldPassCtrl, obscure: true),
            _underField('New Password', newPassCtrl, obscure: true),
          ],
        ),
      ),
    );
  }

  Widget _underField(String label, TextEditingController ctrl, {bool enabled = true, bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        enabled: enabled,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
          enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54)),
          disabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
          focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primaryPurple)),
        ),
      ),
    );
  }

  Widget _genderRadio(String value) {
    final sel = gender == value;
    return GestureDetector(
      onTap: () => setState(() => gender = value),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accentOrange, width: 2),
            ),
            child: sel
                ? Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.accentOrange),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
