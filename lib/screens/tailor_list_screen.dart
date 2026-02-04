import 'package:flutter/material.dart';
import 'tailor_profile_screen.dart';

class TailorListScreen extends StatelessWidget {
  const TailorListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Tailor")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text("Ramesh Tailor"),
            subtitle: const Text("Men & Women | 10 yrs exp"),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TailorProfileScreen(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            title: const Text("Sharma Tailors"),
            subtitle: const Text("Suit Specialist | 7 yrs exp"),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TailorProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
