import 'package:flutter/material.dart';
import 'fabric_delivery_option.dart';

class MeasurementScreen extends StatelessWidget {
  const MeasurementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Measurements")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const TextField(decoration: InputDecoration(labelText: "Chest")),
            const TextField(decoration: InputDecoration(labelText: "Waist")),
            const TextField(decoration: InputDecoration(labelText: "Length")),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Measurements saved")),
                  );
                },
                child: const Text("Continue"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
