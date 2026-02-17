class ProjectStore {
  static final List<Map<String, String>> projects = [
    {
      "title": "Müllsammel-Aktion im Park",
      "desc": "Gemeinsam den Park reinigen.",
      "skill": "Organisation",
      "interest": "Umwelt",
      "location": "Berlin",
      "availability": "Wochenende",
    },
    {
      "title": "IT Hilfe für Schulprojekt",
      "desc": "Technik unterstützen im Computerraum.",
      "skill": "IT",
      "interest": "Bildung",
      "location": "Berlin",
      "availability": "Wochentage",
    },
  ];

  static void addProject(Map<String, String> project) {
    projects.insert(0, project); // neues Projekt oben
  }
}
