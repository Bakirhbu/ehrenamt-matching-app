import 'package:flutter/material.dart';
import '../data/project_store.dart';
import '../services/firestore_services.dart';
import '../services/auth_service.dart';


class OrganizationHomeScreen extends StatefulWidget {
  const OrganizationHomeScreen({super.key});

  @override
  State<OrganizationHomeScreen> createState() => _OrganizationHomeScreenState();
}

class _OrganizationHomeScreenState extends State<OrganizationHomeScreen> {
  final _firestore = FirestoreServices();

  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  final List<String> skills = ["Organisation", "IT", "Betreuung"];
  final List<String> interests = ["Umwelt", "Bildung", "Soziales"];

  String selectedSkill = "Organisation";
  String selectedInterest = "Umwelt";

  final locationCtrl = TextEditingController(text: "Berlin");

  // Verfügbarkeit: Tage auswählbar (mehrfach)
  final List<String> days = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"];
  final Set<String> selectedDays = {"Sa", "So"}; // Standard: Wochenende

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    locationCtrl.dispose();
    super.dispose();
  }

  String daysAsString() {
    final list = selectedDays.toList()
      ..sort((a, b) => days.indexOf(a).compareTo(days.indexOf(b)));
    return list.join(", ");
  }

  Future<void> saveProject() async {
    // Pflichtfelder
    if (titleCtrl.text.trim().isEmpty || descCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bitte Titel und Beschreibung ausfüllen.")),
      );
      return;
    }

    if (locationCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bitte Ort ausfüllen.")),
      );
      return;
    }

    if (selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bitte mindestens 1 Tag auswählen.")),
      );
      return;
    }

    // Projekt-Daten (einheitlich: availability = Wochentage)
    final project = <String, String>{
      "title": titleCtrl.text.trim(),
      "desc": descCtrl.text.trim(),
      "skill": selectedSkill,
      "interest": selectedInterest,
      "location": locationCtrl.text.trim(),
      "availability": daysAsString(), // z.B. "Mo, Mi, Sa"
    };

    // ✅ lokal (damit du es direkt siehst)
    ProjectStore.addProject(project);

    // ✅ CLOUD (Firestore)
    await _firestore.addProject(project);

    // Felder leeren
    titleCtrl.clear();
    descCtrl.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Neues Projekt veröffentlicht ✅ (Cloud gespeichert)"),
      ),
    );

    setState(() {}); // Liste aktualisieren
  }

  @override
  Widget build(BuildContext context) {
    final projects = ProjectStore.projects;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Organisation – Projekte"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Ausloggen",
            onPressed: () async {
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                    (route) => false,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Neues Projekt anlegen",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          TextField(
            controller: titleCtrl,
            decoration: const InputDecoration(labelText: "Projekt-Titel"),
          ),
          TextField(
            controller: descCtrl,
            decoration: const InputDecoration(labelText: "Beschreibung"),
            maxLines: 2,
          ),
          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: selectedSkill,
            items: skills.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => selectedSkill = v!),
            decoration: const InputDecoration(labelText: "Benötigter Skill"),
          ),
          DropdownButtonFormField<String>(
            value: selectedInterest,
            items: interests.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
            onChanged: (v) => setState(() => selectedInterest = v!),
            decoration: const InputDecoration(labelText: "Interesse"),
          ),

          TextField(
            controller: locationCtrl,
            decoration: const InputDecoration(labelText: "Ort"),
          ),

          const SizedBox(height: 16),
          const Text(
            "Verfügbarkeit (Tage auswählen)",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),

          ...days.map(
                (d) => CheckboxListTile(
              title: Text(d),
              value: selectedDays.contains(d),
              onChanged: (v) {
                setState(() {
                  v! ? selectedDays.add(d) : selectedDays.remove(d);
                });
              },
            ),
          ),

          const SizedBox(height: 10),
          Text("Ausgewählt: ${daysAsString()}"),

          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async => await saveProject(),
            child: const Text("Projekt speichern"),
          ),

          const Divider(height: 30),

          const Text(
            "Meine Projekte",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          ...projects.map(
                (p) => Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(
                    p["title"] ?? "",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      "${p["desc"]}\n"
                          "Ort: ${p["location"]} | Tage: ${p["availability"]}\n"
                          "Skill: ${p["skill"]} | Interesse: ${p["interest"]}",
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
