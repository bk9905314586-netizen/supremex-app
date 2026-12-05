import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/app_colors.dart';

class SignupLoginScreen extends StatefulWidget {
  const SignupLoginScreen({super.key});

  @override
  State<SignupLoginScreen> createState() => _SignupLoginScreenState();
}

class _SignupLoginScreenState extends State<SignupLoginScreen> {
  bool isSignup = true;
  bool loading = false;
  String countryCode = '+91';

  final firstNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final usernameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final promoCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is bool) {
      isSignup = arg;
    }
  }

  Future<void> _submit() async {
    if (emailCtrl.text.trim().isEmpty || passCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email aur Password zaroori hai')),
      );
      return;
    }

    setState(() => loading = true);
    try {
      if (isSignup) {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
        );
        final uid = cred.user!.uid;
        await FirebaseDatabase.instance.ref('users/$uid').set({
          'uid': uid,
          'firstName': firstNameCtrl.text.trim(),
          'lastName': lastNameCtrl.text.trim(),
          'username': usernameCtrl.text.trim().isEmpty ? 'Player' : usernameCtrl.text.trim(),
          'phone': '$countryCode${phoneCtrl.text.trim()}',
          'email': emailCtrl.text.trim(),
          'promoCode': promoCtrl.text.trim(),
          'depositBalance': 0.0,
          'winningBalance': 0.0,
          'earnings': 0,
          'payouts': 0,
          'matchesPlayed': 0,
          'totalKills': 0,
          'amountWon': 0,
          'kycVerified': true,
        });
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
        );
      }
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } catch (e) {
      // Demo fallback agar Firebase config abhi add nahi hua hai
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isSignup ? 'Welcome to,\nSign Up' : 'Welcome Back,\nLogin',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 24),
              if (isSignup) ...[
                _pillInput(firstNameCtrl, 'First Name'),
                _pillInput(lastNameCtrl, 'Last Name'),
                _pillInput(usernameCtrl, 'Username'),
                Row(
                  children: [
                    Container(
                      height: 54,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: countryCode,
                          dropdownColor: AppColors.cardDark,
                          icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamily: 'Rajdhani',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          items: const [
                            DropdownMenuItem(value: '+91', child: Text('Code (+91)')),
                            DropdownMenuItem(value: '+880', child: Text('+880')),
                            DropdownMenuItem(value: '+977', child: Text('+977')),
                          ],
                          onChanged: (v) => setState(() => countryCode = v!),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _pillInput(phoneCtrl, 'Phone number', type: TextInputType.phone, bottomMargin: 0),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              _pillInput(emailCtrl, 'Email', type: TextInputType.emailAddress),
              if (isSignup) _pillInput(promoCtrl, 'Promo Code (Optional)'),
              _pillInput(passCtrl, 'Password', obscure: true),
              if (isSignup) _pillInput(confirmPassCtrl, 'Confirm Password', obscure: true),
              const SizedBox(height: 12),
              if (isSignup)
                const Center(
                  child: Text.rich(
                    TextSpan(
                      text: "By Registering, I agree to Supreme X's\n",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                      children: [
                        TextSpan(
                          text: 'Terms and Conditions',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: loading ? null : _submit,
                  child: Text(
                    loading ? 'PLEASE WAIT...' : (isSignup ? 'SIGNUP' : 'LOGIN'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: GestureDetector(
                  onTap: () => setState(() => isSignup = !isSignup),
                  child: Text(
                    isSignup ? 'Already have an account? Login' : "Don't have an account? Sign Up",
                    style: const TextStyle(
                      color: AppColors.accentOrange,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillInput(
    TextEditingController ctrl,
    String hint, {
    bool obscure = false,
    TextInputType type = TextInputType.text,
    double bottomMargin = 14,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: bottomMargin),
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(28),
      ),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: type,
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        ),
      ),
    );
  }
}
