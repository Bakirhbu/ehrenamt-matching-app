import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_services.dart';

import 'register_screen.dart';
import 'volunteer_home_screen.dart';
import 'organization_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  final auth = AuthService();
  final db = FirestoreServices();

  bool loading = false;

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  Future<void> doLogin() async {
    setState(() => loading = true);

    try {
      final res = await auth.login(emailCtrl.text, passCtrl.text);
      final uid = res.user!.uid;

      final userDoc = await db.getUserDoc(uid);
      if (userDoc == null) {
        // Profil existiert nicht -> sehr selten, aber sicher
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sie haben noch kein Benutzerkonto angelegt.")),
        );
        await auth.logout();
        return;
      }

      final role = (userDoc["role"] ?? "").toString();

      if (!mounted) return;

      if (role == "organization") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OrganizationHomeScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const VolunteerHomeScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == "user-not-found") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sie haben noch kein Benutzerkonto angelegt.")),
        );
      } else if (e.code == "wrong-password") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Falsches Passwort.")),
        );
      } else if (e.code == "invalid-email") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Ungültige E-Mail-Adresse.")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login-Fehler: ${e.message}")),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Anmelden")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: emailCtrl,
            decoration: const InputDecoration(labelText: "E-Mail"),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: passCtrl,
            decoration: const InputDecoration(labelText: "Passwort"),
            obscureText: true,
          ),
          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: loading ? null : doLogin,
            child: Text(loading ? "Bitte warten..." : "Anmelden"),
          ),

          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()),
              );
            },
            child: const Text("Noch kein Konto? Registrieren"),
          ),
        ],
      ),
    );
  }
}

