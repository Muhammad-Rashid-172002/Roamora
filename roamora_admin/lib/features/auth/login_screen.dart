import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(), password = TextEditingController();
  bool loading = false, obscure = true;
  String? error;
  @override void dispose(){ email.dispose(); password.dispose(); super.dispose(); }

  Future<void> login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) return;
    setState(() { loading = true; error = null; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.text.trim(), password: password.text);
    } on FirebaseAuthException catch(e) {
      if (mounted) setState(() => error = e.message ?? 'Unable to sign in.');
    } finally { if (mounted) setState(() => loading = false); }
  }

  @override Widget build(BuildContext context) => Scaffold(
    body: Row(children: [
      if (MediaQuery.sizeOf(context).width >= 900)
        Expanded(child: Container(
          color: AppColors.sidebar,
          padding: const EdgeInsets.all(56),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('ROAMORA', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 2)),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Run the world’s travel\ncommunity with confidence.', style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900, height: 1.05)),
              SizedBox(height: 18),
              Text('Verification, safety, marketplace operations and platform health — one command center.', style: TextStyle(color: Color(0xFFB9B4AF), fontSize: 16, height: 1.5)),
            ]),
            Text('Roamora Admin · Secure Operations', style: TextStyle(color: Color(0xFF8E8984))),
          ]),
        )),
      Expanded(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(28), child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: AppColors.softOrange, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.travel_explore_rounded, color: AppColors.primary)),
          const SizedBox(height: 28),
          const Text('Welcome back', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -.7)),
          const SizedBox(height: 7), const Text('Sign in with your authorized administrator account.', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 28),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Admin email', prefixIcon: Icon(Icons.mail_outline_rounded))),
          const SizedBox(height: 14),
          TextField(controller: password, obscureText: obscure, onSubmitted: (_) => login(), decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline_rounded), suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)))),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: AppColors.error))),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 52, child: FilledButton(onPressed: loading ? null : login, style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: loading ? const SizedBox(width: 20,height:20,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)) : const Text('Sign in to Admin', style: TextStyle(fontWeight: FontWeight.w800)))),
          const SizedBox(height: 18),
          const Row(children: [Icon(Icons.shield_outlined, size: 17, color: AppColors.textSecondary), SizedBox(width: 7), Expanded(child: Text('Access is restricted by Firebase Auth + admins/{uid}.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)))]),
        ]),
      )))),
    ]),
  );
}
