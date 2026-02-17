import 'package:flutter/material.dart';
import 'matched_projects_screen.dart';
import 'volunteer_profile_edit_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_services.dart';
import '../services/auth_service.dart';


class VolunteerHomeScreen extends StatefulWidget {
  const VolunteerHomeScreen({super.key});

  @override
  State<VolunteerHomeScreen> createState() => _VolunteerHomeScreenState();
}

class _VolunteerHomeScreenState extends State<VolunteerHomeScreen> {
  final db = FirestoreServices();
  final uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: db.streamUserDoc(uid),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final user = snap.data!.data() ?? {};

        // Profildaten aus Firestore
        final skills = List<String>.from(user["skills"] ?? []);
        final interests = List<String>.from(user["interests"] ?? []);
        final location = (user["location"] ?? "").toString();
        final availability = (user["availability"] ?? "").toString();

        final profileComplete =
            skills.isNotEmpty && interests.isNotEmpty && location.isNotEmpty && availability.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text("Ehrenamt – Matches"),
            actions: [
              // ✅ Konto bearbeiten (hier sind Skills/Interessen/Tage)
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: "Konto bearbeiten",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const VolunteerProfileEditScreen()),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await AuthService().logout();
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text("Dein Profil", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              Card(
                child: ListTile(
                  title: Text(profileComplete ? "Profil vollständig ✅" : "Profil unvollständig ⚠️"),
                  subtitle: Text(
                    "Skills: ${skills.isEmpty ? '-' : skills.join(', ')}\n"
                        "Interessen: ${interests.isEmpty ? '-' : interests.join(', ')}\n"
                        "Ort: ${location.isEmpty ? '-' : location}\n"
                        "Tage: ${availability.isEmpty ? '-' : availability}",
                  ),
                ),
              ),

              const SizedBox(height: 12),

              if (!profileComplete)
                const Text(
                  "Bitte erst über 'Konto bearbeiten' Skills, Interessen, Ort und Tage auswählen.",
                  style: TextStyle(color: Colors.red),
                ),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: profileComplete
                    ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MatchedProjectsScreen(
                        skills: skills,
                        interests: interests,
                        location: location,
                        availability: availability,
                      ),
                    ),
                  );
                }
                    : null,
                child: const Text("Passende Projekte anzeigen"),
              ),
            ],
          ),
        );
      },
    );
  }
}
