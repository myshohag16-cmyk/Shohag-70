import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Firebase Console > Project settings থেকে এই ৪টি মান বসান
const firebaseOptions = FirebaseOptions(
  apiKey: 'PASTE_API_KEY',
  appId: 'PASTE_APP_ID',
  messagingSenderId: 'PASTE_PROJECT_NUMBER',
  projectId: 'PASTE_PROJECT_ID',
);

const blue = Color(0xFF2587EE);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(MaterialApp(
    title: 'Shohag 70',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      colorSchemeSeed: blue,
      scaffoldBackgroundColor: const Color(0xFF0A1424),
    ),
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, s) => s.data == null ? const Login() : Home(s.data!),
    ),
  ));
}

void toast(BuildContext c, String text) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;

  Future<void> go(bool create) async {
    setState(() => busy = true);
    try {
      final auth = FirebaseAuth.instance;
      final mail = email.text.trim().toLowerCase();
      if (create) {
        await auth.createUserWithEmailAndPassword(email: mail, password: password.text);
      } else {
        await auth.signInWithEmailAndPassword(email: mail, password: password.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) toast(context, e.message ?? e.code);
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
            const Text('Shohag 70', textAlign: TextAlign.center, style: TextStyle(fontSize: 32)),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'ইমেইল'),
            ),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর)'),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: busy ? null : () => go(false), child: const Text('লগইন')),
            TextButton(onPressed: busy ? null : () => go(true), child: const Text('নত
