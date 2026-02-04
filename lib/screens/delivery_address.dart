import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'order_summary_screen.dart';


class DeliveryAddressScreen extends StatefulWidget {
  const DeliveryAddressScreen({super.key});

  @override
  State<DeliveryAddressScreen> createState() => _DeliveryAddressScreenState();
}

class _DeliveryAddressScreenState extends State<DeliveryAddressScreen> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedAddress();
  }

  /// 🔹 Load address from local storage
  Future<void> _loadSavedAddress() async {
    final prefs = await SharedPreferences.getInstance();

    _addressController.text = prefs.getString('address') ?? '';
    _cityController.text = prefs.getString('city') ?? '';
    _pincodeController.text = prefs.getString('pincode') ?? '';
    _mobileController.text = prefs.getString('mobile') ?? '';

    setState(() {
      _loading = false;
    });
  }

  /// 🔹 Save address locally (phone only)
  Future<void> _saveAddress() async {
    if (_addressController.text.isEmpty ||
        _cityController.text.isEmpty ||
        _pincodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill Address, City and Pincode"),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('address', _addressController.text.trim());
    await prefs.setString('city', _cityController.text.trim());
    await prefs.setString('pincode', _pincodeController.text.trim());
    await prefs.setString('mobile', _mobileController.text.trim());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Address saved successfully"),
      ),
    );

    // 🔜 NEXT STEP LATER (payment / confirmation)
    // Navigator.push(...)
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrderSummaryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Delivery Address"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Where should we deliver?",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: _addressController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: "Full Address",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: "City",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: _pincodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Pincode",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Mobile Number (Optional)",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveAddress,
                      child: const Text("Continue"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
