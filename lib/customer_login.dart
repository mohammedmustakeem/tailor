import 'package:flutter/material.dart';
import 'otp_verify.dart';
import 'services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CustomerLoginScreen extends StatefulWidget {
  const CustomerLoginScreen({super.key});

  @override
  State<CustomerLoginScreen> createState() => _CustomerLoginScreenState();
}

class _CustomerLoginScreenState extends State<CustomerLoginScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _lastName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _mobile = TextEditingController();

  String? _gender;
  List<String> _preferences = [];

  final List<String> _malePreferences = [
    "Kurta",
    "Shirt",
    "Tailored Shirt",
    "Pant",
    "Sherwani",
  ];

  final List<String> _femalePreferences = [
    "Saree",
    "Lehenga",
    "Kurti",
    "Dress",
    "Blouse",
  ];

  void _updatePreferences(String? gender) {
    setState(() {
      _gender = gender;
      if (gender == "Male") {
        _preferences = _malePreferences;
      } else if (gender == "Female") {
        _preferences = _femalePreferences;
      } else {
        _preferences = [];
      }
    });
  }

  void _sendOTP() {
    final email = _email.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your email")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OTPVerifyPage(
          email: email,
          userType: 'customer',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _mobile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/choose_background.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: Color(0xFF0A1E40)),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xCC0E2A57), Color(0xCC0A1E40)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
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
                          "Customer Login",
                          style: TextStyle(
                            fontSize: size.width < 380 ? 34 : 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 40),

                        _buildTextField("First Name", _firstName),
                        const SizedBox(height: 16),
                        _buildTextField("Last Name", _lastName),
                        const SizedBox(height: 16),

                        DropdownButtonFormField<String>(
                          value: _gender,
                          dropdownColor: const Color(0xFF0E2A57),
                          decoration: InputDecoration(
                            labelText: "Gender",
                            labelStyle:
                                const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          style: const TextStyle(color: Colors.white),
                          items: const [
                            DropdownMenuItem(
                              value: "Male",
                              child: Text("Male"),
                            ),
                            DropdownMenuItem(
                              value: "Female",
                              child: Text("Female"),
                            ),
                          ],
                          onChanged: _updatePreferences,
                          validator: (value) =>
                              value == null ? "Please select gender" : null,
                        ),

                        const SizedBox(height: 16),
                        _buildTextField("Email", _email, isEmail: true),
                        const SizedBox(height: 16),
                        _buildTextField(
                          "Mobile Number",
                          _mobile,
                          keyboardType: TextInputType.phone,
                        ),

                        const SizedBox(height: 20),

                        if (_preferences.isNotEmpty) ...[
                          const Text(
                            "Your Preferences",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: _preferences
                                .map(
                                  (pref) => Chip(
                                    label: Text(pref),
                                    backgroundColor:
                                        const Color(0xFFD4AF37),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 30),
                        ],

                        /// 🔐 GOOGLE SIGN-IN WITH FIRESTORE INTEGRATION
                        ElevatedButton.icon(
                          icon: const Icon(Icons.g_mobiledata, size: 30),
                          label: const Text(
                            "Continue with Google",
                            style: TextStyle(fontSize: 18),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 30,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
                          ),
                          onPressed: () async {
                            try {
                              final user =
                                  await _authService.signInWithGoogle();

                              if (user != null && context.mounted) {
                                // 🔹 STEP 1: Save user to Firestore
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(user.uid)
                                    .set({
                                  'uid': user.uid,
                                  'name': user.displayName ?? 'Unknown',
                                  'email': user.email,
                                  'photo': user.photoURL,
                                  'role': 'customer',
                                  'createdAt': FieldValue.serverTimestamp(),
                                }, SetOptions(merge: true));

                                // 🔹 STEP 2: Navigate to Dashboard
                                if (context.mounted) {
                                  Navigator.pushReplacementNamed(
                                    context,
                                    '/customerDashboard',
                                  );
                                }
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Error: $e"),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                        ),

                        const SizedBox(height: 16),

                        /// 📩 OTP LOGIN
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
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

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isEmail = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: keyboardType,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Please enter $label";
        }
        if (isEmail && !value.contains('@')) {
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
        ),
      ),
    );
  }
}