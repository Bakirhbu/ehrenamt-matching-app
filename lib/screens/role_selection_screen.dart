import 'package:flutter/material.dart';
import 'volunteer_home_screen.dart';
import 'organization_home_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Rolle auswählen")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Willkommen! Standardmäßig startest du als Ehrenamtliche Person.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const VolunteerHomeScreen()),
                );
              },
              child: const Text("Ehrenamtlich starten"),
            ),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const OrganizationHomeScreen()),
                );
              },
              child: const Text("Ich bin Organisation"),
            ),
          ],
        ),
      ),
    );
  }
}
