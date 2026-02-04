import 'package:flutter/material.dart';
import '../services/local_preferences.dart';
import '../services/order_builder.dart';
import '../services/payment_service.dart';
import 'order_success_screen.dart';

class OrderSummaryScreen extends StatefulWidget {
  const OrderSummaryScreen({super.key});

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  final PaymentService _paymentService = PaymentService();

  bool tailorSelected = false;
  bool fabricToTailor = false;

  String address = '';
  String city = '';
  String pincode = '';
  String mobile = '';

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    tailorSelected = await LocalPreferences.isTailorSelected();
    fabricToTailor = await LocalPreferences.isFabricToTailor();

    final addr = await LocalPreferences.getAddress();
    address = addr['address'] ?? '';
    city = addr['city'] ?? '';
    pincode = addr['pincode'] ?? '';
    mobile = addr['mobile'] ?? '';

    if (!mounted) return;
    setState(() => loading = false);
  }

  @override
  void dispose() {
    _paymentService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order Summary")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _section(
                  title: "Tailor",
                  value:
                      tailorSelected ? "Tailor Selected" : "No Tailor Selected",
                ),

                const SizedBox(height: 12),

                _section(
                  title: "Fabric Delivery",
                  value: fabricToTailor
                      ? "Deliver to Tailor"
                      : "Deliver to Customer",
                ),

                const SizedBox(height: 12),

                if (!fabricToTailor)
                  _section(
                    title: "Delivery Address",
                    value: "$address\n$city - $pincode\nMobile: $mobile",
                  ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      // Order object ready (future save ke liye)
                      await OrderBuilder.buildOrder();

                      _paymentService.init(
                        onSuccess: () {
                          if (!mounted) return;

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrderSuccessScreen(
                                orderId: DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                              ),
                            ),
                          );
                        },
                        onFailure: () {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Payment Failed"),
                            ),
                          );
                        },
                      );

                      _paymentService.openPayment(
                        amount: 50000, // ₹500 (example)
                        name: "Tailor App",
                        description: "Order Payment",
                      );
                    },
                    child: const Text("Proceed to Payment"),
                  ),
                ),
              ],
            ),
    );
  }

  // ✅ THIS METHOD WAS MISSING (ERROR FIX)
  Widget _section({required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(value),
        ],
      ),
    );
  }
}
