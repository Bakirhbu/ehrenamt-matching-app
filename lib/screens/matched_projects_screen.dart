import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_services.dart';

class MatchedProjectsScreen extends StatefulWidget {
  final List<String> skills;
  final List<String> interests;
  final String location;
  final String availability;

  const MatchedProjectsScreen({
    super.key,
    required this.skills,
    required this.interests,
    required this.location,
    required this.availability,
  });

  @override
  State<MatchedProjectsScreen> createState() => _MatchedProjectsScreenState();
}

class _MatchedProjectsScreenState extends State<MatchedProjectsScreen> {
  final firestore = FirestoreServices();

  int _lastMatchCount = -1; // -1 = erstes Laden
  bool _popupOpen = false;

  String norm(String s) => s.trim().toLowerCase();

  bool availabilityOverlaps(String userAvail, String projectAvail) {
    final userDays = userAvail
        .split(",")
        .map((e) => norm(e))
        .where((e) => e.isNotEmpty)
        .toSet();

    final projectDays = projectAvail
        .split(",")
        .map((e) => norm(e))
        .where((e) => e.isNotEmpty)
        .toSet();

    return userDays.intersection(projectDays).isNotEmpty;
  }

  bool isMatch(Map<String, String> p) {
    final skillMatch = widget.skills.contains(p["skill"]);
    final interestMatch = widget.interests.contains(p["interest"]);
    final locationMatch = norm(widget.location) == norm(p["location"] ?? "");
    final availabilityMatch = availabilityOverlaps(widget.availability, p["availability"] ?? "");
    return skillMatch && interestMatch && locationMatch && availabilityMatch;
  }

  void showPopup(int count) {
    if (_popupOpen) return;
    _popupOpen = true;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Neues passendes Projekt 🔔"),
        content: Text("Es gibt jetzt $count passende Projekte für dich."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _popupOpen = false;
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Passende Projekte")),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: firestore.streamProjects(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Fehler: ${snapshot.error}"));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          // Firestore-Dokumente -> Map<String,String>
          final projects = docs.map((d) {
            final data = d.data();
            return <String, String>{
              "title": (data["title"] ?? "").toString(),
              "desc": (data["desc"] ?? "").toString(),
              "skill": (data["skill"] ?? "").toString(),
              "interest": (data["interest"] ?? "").toString(),
              "location": (data["location"] ?? "").toString(),
              "availability": (data["availability"] ?? "").toString(),
            };
          }).toList();

          final matched = projects.where(isMatch).toList();

          // ✅ Popup-Logik: nur nach dem ersten Laden und nur wenn mehr Matches da sind
          if (_lastMatchCount == -1) {
            _lastMatchCount = matched.length; // erstes Laden -> kein Popup
          } else if (matched.length > _lastMatchCount) {
            _lastMatchCount = matched.length;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) showPopup(matched.length);
            });
          } else {
            _lastMatchCount = matched.length;
          }

          if (matched.isEmpty) {
            return const Center(child: Text("Keine passenden Projekte gefunden."));
          }

          return ListView.builder(
            itemCount: matched.length,
            itemBuilder: (context, index) {
              final p = matched[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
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
                            "Ort: ${p["location"]} | Tage: ${p["availability"]}",
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
