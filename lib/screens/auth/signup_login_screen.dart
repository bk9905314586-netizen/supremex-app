import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/firebase_service.dart';
import '../home/main_nav_screen.dart';
import 'auth_screens.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _idError;
  String? _passError;
  bool _loading = false;

  Future<void> _handleLogin() async {
    setState(() {
      _idError = _idCtrl.text.trim().isEmpty ? 'Email/Username required...' : null;
      _passError = _passCtrl.text.trim().isEmpty ? 'Password required...' : null;
    });
    if (_idError != null || _passError != null) return;

    setState(() => _loading = true);
    try {
      final snap = await dbRef.child('users').get();
      String? foundUid;
      final query = _idCtrl.text.trim().toLowerCase();
      final pass = _passCtrl.text.trim();

      if (snap.exists && snap.value is Map) {
        final usersMap = Map<String, dynamic>.from(snap.value as Map);
        usersMap.forEach((uid, data) {
          if (data is Map) {
            final u = (data['username'] ?? '').toString().toLowerCase();
            final e = (data['email'] ?? '').toString().toLowerCase();
            final p = (data['phone'] ?? '').toString();
            final pw = (data['password'] ?? '').toString();
            if ((u == query || e == query || p == query) && pw == pass) foundUid = uid;
          }
        });
      }

      if (!mounted) return;
      setState(() => _loading = false);

      if (foundUid != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_uid', foundUid!);
        if (!mounted) return;
        showAppToast(context, 'Login Successfully');
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => MainDashboard(uid: foundUid!)), (_) => false);
      } else {
        showAppToast(context, 'Invalid Credentials');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
        showAppToast(context, 'Network Error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 36),
                  const Text('Welcome to,\nLogin', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold, height: 1.2)),
                  const SizedBox(height: 34),
                  AuthPillField(controller: _idCtrl, hint: 'Email/Mobile No/Username', errorText: _idError, onClearError: () => setState(() => _idError = null)),
                  const SizedBox(height: 16),
                  AuthPillField(controller: _passCtrl, hint: 'Password', obscure: true, errorText: _passError, onClearError: () => setState(() => _passError = null)),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => showAppToast(context, 'Contact Support to reset password'),
                      child: const Text('Forgot Password?', style: TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: _loading ? null : _handleLogin,
                      child: const Text('LOGIN', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Center(child: Text('or Login', style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600))),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: () => showAppToast(context, 'Use Email/Username Login'),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Center(child: FaIcon(FontAwesomeIcons.google, color: Color(0xFFDB4437), size: 22)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
                      child: RichText(
                        text: const TextSpan(
                          text: "Don't have an account? ",
                          style: TextStyle(color: Colors.white70, fontSize: 13.5),
                          children: [TextSpan(text: 'Sign Up', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_loading) const SupremeLoaderOverlay(),
        ],
      ),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _firstCtrl = TextEditingController();
  final _lastCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _promoCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  String _countryCode = 'Code';
  String? _firstErr, _lastErr, _userErr, _phoneErr, _emailErr, _passErr, _confirmErr;
  bool _loading = false;

  void _showCountryCodePopup() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            setState(() => _countryCode = '+91');
            Navigator.pop(ctx);
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Center(heightFactor: 1, child: Text('+91 (India)', style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w600))),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSignUp() async {
    setState(() {
      _firstErr = _firstCtrl.text.trim().isEmpty ? 'First Name required...' : null;
      _lastErr = _lastCtrl.text.trim().isEmpty ? 'Last Name required...' : null;
      _userErr = _userCtrl.text.trim().isEmpty ? 'Username required...' : null;
      _phoneErr = _phoneCtrl.text.trim().length < 10 ? 'Valid phone required...' : null;
      _emailErr = !_emailCtrl.text.trim().contains('@') ? 'Valid email required...' : null;
      _passErr = _passCtrl.text.trim().length < 4 ? 'Password required...' : null;
      _confirmErr = _confirmCtrl.text.trim() != _passCtrl.text.trim() ? 'Password mismatch...' : null;
    });

    if ([_firstErr, _lastErr, _userErr, _phoneErr, _emailErr, _passErr, _confirmErr].any((e) => e != null)) return;

    setState(() => _loading = true);
    try {
      final username = _userCtrl.text.trim();
      final email = _emailCtrl.text.trim().toLowerCase();
      final phone = _phoneCtrl.text.trim();

      final snap = await dbRef.child('users').get();
      bool exists = false;
      String? referrerUid;
      final enteredPromo = _promoCtrl.text.trim().toLowerCase();

      if (snap.exists && snap.value is Map) {
        final users = Map<String, dynamic>.from(snap.value as Map);
        users.forEach((k, v) {
          if (v is Map) {
            if ((v['username'] ?? '').toString().toLowerCase() == username.toLowerCase() || (v['email'] ?? '').toString().toLowerCase() == email) exists = true;
            if (enteredPromo.isNotEmpty && (v['username'] ?? '').toString().toLowerCase() == enteredPromo) referrerUid = k;
          }
        });
      }

      if (exists) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _userErr = 'Username/Email already taken...';
        });
        return;
      }

      final newRef = dbRef.child('users').push();
      final uid = newRef.key!;
      final nowStr = formatDateNow();

      await newRef.set({
        'uid': uid,
        'firstName': _firstCtrl.text.trim(),
        'lastName': _lastCtrl.text.trim(),
        'username': username,
        'countryCode': _countryCode == 'Code' ? '+91' : _countryCode,
        'phone': phone,
        'email': email,
        'promoCode': _promoCtrl.text.trim(),
        'password': _passCtrl.text.trim(),
        'deposited': 0,
        'winning': 0,
        'earnings': 0,
        'payouts': 0,
        'matchesPlayed': 0,
        'totalKilled': 0,
        'avatarUrl': '',
        'dob': '',
        'gender': 'Male',
        'kycVerified': true,
        'createdAt': nowStr,
      });

      if (referrerUid != null) {
        await dbRef.child('referrals/$referrerUid').push().set({'date': nowStr, 'playerName': username, 'status': 'Joined', 'reward': 0});
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_uid', uid);

      if (!mounted) return;
      setState(() => _loading = false);
      showAppToast(context, 'Registration Successfully');
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => MainDashboard(uid: uid)), (_) => false);
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
        showAppToast(context, 'Registration Failed');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBlack,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Welcome to,\nSign Up', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.15)),
                  const SizedBox(height: 18),
                  AuthPillField(controller: _firstCtrl, hint: 'First Name', errorText: _firstErr, onClearError: () => setState(() => _firstErr = null)),
                  const SizedBox(height: 12),
                  AuthPillField(controller: _lastCtrl, hint: 'Last Name', errorText: _lastErr, onClearError: () => setState(() => _lastErr = null)),
                  const SizedBox(height: 12),
                  AuthPillField(controller: _userCtrl, hint: 'Username', errorText: _userErr, onClearError: () => setState(() => _userErr = null)),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _showCountryCodePopup,
                        child: Container(
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(color: kInputPurple, borderRadius: BorderRadius.circular(25)),
                          child: Row(
                            children: [
                              Text(_countryCode, style: const TextStyle(color: Colors.white, fontSize: 14)),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_drop_down, color: Colors.white, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: AuthPillField(controller: _phoneCtrl, hint: 'Phone number', keyboardType: TextInputType.phone, errorText: _phoneErr, onClearError: () => setState(() => _phoneErr = null))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AuthPillField(controller: _emailCtrl, hint: 'Email', keyboardType: TextInputType.emailAddress, errorText: _emailErr, onClearError: () => setState(() => _emailErr = null)),
                  const SizedBox(height: 12),
                  AuthPillField(controller: _promoCtrl, hint: 'Promo Code (Optional)'),
                  const SizedBox(height: 12),
                  AuthPillField(controller: _passCtrl, hint: 'Password', obscure: true, errorText: _passErr, onClearError: () => setState(() => _passErr = null)),
                  const SizedBox(height: 12),
                  AuthPillField(controller: _confirmCtrl, hint: 'Confirm Password', obscure: true, errorText: _confirmErr, onClearError: () => setState(() => _confirmErr = null)),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text("By Registering, I agree to Supreme X's\nTerms and Conditions and Privacy Policy", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kAccentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: _loading ? null : _handleSignUp,
                      child: const Text('SIGNUP', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_loading) const SupremeLoaderOverlay(),
        ],
      ),
    );
  }
}
