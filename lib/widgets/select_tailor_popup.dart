import 'package:flutter/material.dart';
import '../screens/delivery_address.dart';
import '../screens/tailor_list_screen.dart';
import '../services/local_preferences.dart';

class SelectTailorPopup {
  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Select Tailor"),
        content: const Text("Do you want to select a tailor?"),
        actions: [
          TextButton(
            onPressed: () async {
              // ❌ Tailor select nahi kiya
              await LocalPreferences.setTailorSelected(false);

              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DeliveryAddressScreen(),
                ),
              );
            },
            child: const Text("No"),
          ),
          ElevatedButton(
            onPressed: () async {
              // ✅ Tailor select kiya
              await LocalPreferences.setTailorSelected(true);

              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TailorListScreen(),
                ),
              );
            },
            child: const Text("Yes"),
          ),
        ],
      ),
    );
  }
}
