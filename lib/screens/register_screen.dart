import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/firestore_services.dart';

import 'volunteer_home_screen.dart';
import 'organization_home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  final auth = AuthService();
  final db = FirestoreServices();

  String role = "volunteer"; // default
  bool loading = false;

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  Future<void> doRegister() async {
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bitte E-Mail und Passwort ausfüllen.")),
      );
      return;
    }

    if (pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwort muss mindestens 6 Zeichen lang sein.")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final res = await auth.register(email, pass);
      final uid = res.user!.uid;

      await db.createUserDoc(uid: uid, email: email, role: role);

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Registrierung fehlgeschlagen: ${e.message}")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registrieren")),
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
            decoration: const InputDecoration(labelText: "Passwort (min. 6 Zeichen)"),
            obscureText: true,
          ),
          const SizedBox(height: 14),

          const Text("Rolle wählen:", style: TextStyle(fontWeight: FontWeight.bold)),
          RadioListTile(
            title: const Text("Ehrenamtlich"),
            value: "volunteer",
            groupValue: role,
            onChanged: (v) => setState(() => role = v.toString()),
          ),
          RadioListTile(
            title: const Text("Organisation"),
            value: "organization",
            groupValue: role,
            onChanged: (v) => setState(() => role = v.toString()),
          ),

          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: loading ? null : doRegister,
            child: Text(loading ? "Bitte warten..." : "Konto erstellen"),
          ),
        ],
      ),
    );
  }
}
