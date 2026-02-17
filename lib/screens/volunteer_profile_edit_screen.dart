import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_services.dart';

class VolunteerProfileEditScreen extends StatefulWidget {
  const VolunteerProfileEditScreen({super.key});

  @override
  State<VolunteerProfileEditScreen> createState() => _VolunteerProfileEditScreenState();
}

class _VolunteerProfileEditScreenState extends State<VolunteerProfileEditScreen> {
  final db = FirestoreServices();
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  final List<String> skills = ["Organisation", "IT", "Betreuung"];
  final List<String> interests = ["Umwelt", "Bildung", "Soziales"];
  final List<String> days = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"];

  final Set<String> selectedSkills = {};
  final Set<String> selectedInterests = {};
  final Set<String> selectedDays = {};

  final locationCtrl = TextEditingController();

  bool _loadedOnce = false;

  @override
  void dispose() {
    locationCtrl.dispose();
    super.dispose();
  }

  String daysAsString() {
    final list = selectedDays.toList()
      ..sort((a, b) => days.indexOf(a).compareTo(days.indexOf(b)));
    return list.join(", ");
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: db.streamUserDoc(uid),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final data = snap.data!.data() ?? {};

        // Nur 1x initial aus Firestore in die Checkboxen laden
        if (!_loadedOnce) {
          _loadedOnce = true;

          selectedSkills.clear();
          selectedInterests.clear();
          selectedDays.clear();

          selectedSkills.addAll(List<String>.from(data["skills"] ?? []));
          selectedInterests.addAll(List<String>.from(data["interests"] ?? []));
          locationCtrl.text = (data["location"] ?? "").toString();

          final avail = (data["availability"] ?? "").toString();
          for (final d in avail.split(",")) {
            final t = d.trim();
            if (t.isNotEmpty) selectedDays.add(t);
          }
        }

        return Scaffold(
          appBar: AppBar(title: const Text("Konto bearbeiten")),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text("Skills", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ...skills.map(
                    (s) => CheckboxListTile(
                  title: Text(s),
                  value: selectedSkills.contains(s),
                  onChanged: (v) => setState(() => v! ? selectedSkills.add(s) : selectedSkills.remove(s)),
                ),
              ),

              const SizedBox(height: 10),
              const Text("Interessen", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ...interests.map(
                    (i) => CheckboxListTile(
                  title: Text(i),
                  value: selectedInterests.contains(i),
                  onChanged: (v) => setState(() => v! ? selectedInterests.add(i) : selectedInterests.remove(i)),
                ),
              ),

              const SizedBox(height: 10),
              TextField(
                controller: locationCtrl,
                decoration: const InputDecoration(labelText: "Ort"),
              ),

              const SizedBox(height: 10),
              const Text("Tage", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ...days.map(
                    (d) => CheckboxListTile(
                  title: Text(d),
                  value: selectedDays.contains(d),
                  onChanged: (v) => setState(() => v! ? selectedDays.add(d) : selectedDays.remove(d)),
                ),
              ),
              Text("Ausgewählt: ${daysAsString()}"),

              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (selectedSkills.isEmpty || selectedInterests.isEmpty || selectedDays.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Bitte mindestens 1 Skill, 1 Interesse und 1 Tag wählen.")),
                    );
                    return;
                  }
                  if (locationCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Bitte Ort ausfüllen.")),
                    );
                    return;
                  }

                  await db.updateVolunteerProfile(
                    uid: uid,
                    skills: selectedSkills.toList(),
                    interests: selectedInterests.toList(),
                    location: locationCtrl.text.trim(),
                    availability: daysAsString(),
                  );

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Profil gespeichert ✅")),
                  );

                  Navigator.pop(context);
                },
                child: const Text("Speichern"),
              ),
            ],
          ),
        );
      },
    );
  }
}
