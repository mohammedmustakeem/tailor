import 'package:flutter/material.dart';
import '../services/local_preferences.dart';
import 'delivery_address.dart';
import 'order_summary_screen.dart';

class FabricDeliveryOptionScreen extends StatelessWidget {
  const FabricDeliveryOptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Fabric Delivery Option")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text("Deliver fabric to Tailor"),
            onTap: () async {
              await LocalPreferences.setFabricToTailor(true);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const OrderSummaryScreen(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            title: const Text("Deliver fabric to Me"),
            onTap: () async {
              await LocalPreferences.setFabricToTailor(false);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DeliveryAddressScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
