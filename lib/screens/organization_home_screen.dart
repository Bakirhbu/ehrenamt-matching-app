import 'package:flutter/material.dart';

class OrganizationHomeScreen extends StatelessWidget {
  const OrganizationHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Organisation')),
      body: const Center(
        child: Text('Eigene Projekte verwalten'),
      ),
    );
  }
}
