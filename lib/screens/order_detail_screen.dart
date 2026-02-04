import 'package:flutter/material.dart';
import '../models/order_model.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;
  final String userType; // "customer" | "tailor"

  const OrderDetailScreen({
    super.key,
    required this.order,
    required this.userType,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row("Order ID", order.orderId),
            _row("Status", order.status),
            _row("Tailor Selected", order.tailorSelected ? "Yes" : "No"),
            _row(
              "Fabric Delivery",
              order.fabricToTailor ? "To Tailor" : "To Customer",
            ),

            const SizedBox(height: 16),

            // 🔐 Address only visible to CUSTOMER
            if (userType == "customer" && !order.fabricToTailor) ...[
              const Text(
                "Delivery Address",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(order.address),
              Text("${order.city} - ${order.pincode}"),
              Text("Mobile: ${order.mobile}"),
            ],

            const Spacer(),

            if (userType == "tailor" && order.status == "accepted")
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // later: READY_FOR_SHIP
                  },
                  child: const Text("Mark Ready For Shipping"),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              "$title:",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
