import 'package:flutter/material.dart';
import 'otp_verify.dart';

class FabricSellerLoginScreen extends StatefulWidget {
  const FabricSellerLoginScreen({super.key});

  @override
  State<FabricSellerLoginScreen> createState() => _FabricSellerLoginScreenState();
}

class _FabricSellerLoginScreenState extends State<FabricSellerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _ownerName = TextEditingController();
  final TextEditingController _shopName = TextEditingController();
  final TextEditingController _shopAddress = TextEditingController();
  final TextEditingController _email = TextEditingController();

  void _sendOTP() {
    final email = _email.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OTPVerifyPage( email: _email.text.trim(), userType: 'fabric', ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 🌆 Background image
          Image.asset(
            'assets/images/choose_background.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: Color(0xFF0A1E40)),
          ),

          // 🟪 Gradient overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xCC0E2A57), Color(0xCC0A1E40)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // 🧾 Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 30),
                        Text(
                          "Fabric Seller Login",
                          style: TextStyle(
                            fontSize: size.width < 380 ? 34 : 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: const [
                              Shadow(
                                color: Colors.black54,
                                offset: Offset(0, 5),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),

                        // 🧍 Owner Name
                        _buildTextField("Owner Name", _ownerName),
                        const SizedBox(height: 16),

                        // 🏪 Shop Name
                        _buildTextField("Shop Name", _shopName),
                        const SizedBox(height: 16),

                        // 📍 Shop Address
                        _buildTextField("Shop Address", _shopAddress),
                        const SizedBox(height: 16),

                        // 📧 Email
                        _buildTextField("Email", _email, isEmail: true),
                        const SizedBox(height: 30),

                        // 📩 Send OTP button
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 40, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
                            elevation: 8,
                          ),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              _sendOTP();
                            }
                          },
                          child: const Text(
                            "Send OTP",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 50),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool isEmail = false}) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Please enter $label";
        }
        if (isEmail && value != true && !value.contains('@')) {
          return "Enter a valid email";
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.white),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.white54),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 2),
        ),
      ),
    );
  }
}
