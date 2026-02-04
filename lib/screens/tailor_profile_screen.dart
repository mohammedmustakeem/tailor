import 'package:flutter/material.dart';
import 'measurement_screen.dart';

class TailorProfileScreen extends StatelessWidget {
  const TailorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tailor Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Ramesh Tailor",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text("Experience: 10 Years"),
            const Text("Speciality: Suits, Shirts"),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: const Text("Book This Tailor"),
                onPressed: () {
                  // ✅ FIRST: measurements lo
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MeasurementScreen(),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
