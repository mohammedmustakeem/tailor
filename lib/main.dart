import 'package:flutter/material.dart';
import 'dart:async';
import 'tailor_login.dart';
import 'fabric_login.dart';
import 'customer_login.dart';
import 'dashboard/fabric_dashboard.dart';
import 'dashboard/tailor_dashboard.dart';
import 'dashboard/customer_dashboard.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Firebase ko sirf ek baar initialize karo
  await Firebase.initializeApp();

  runApp(const MyApp());
}



// App shell with Splash first
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tailor App',
      theme: ThemeData(useMaterial3: true),
      home: const SplashScreen(),
      routes: {
        '/role-select': (_) => const RoleSelectionScreen(),
        '/customerDashboard': (_) => const CustomerDashboard(),
        '/tailorDashboard': (_) => const TailorDashboardScreen(),
        '/fabricDashboard': (_) => const FabricDashboard(),
      }
      },
    );
  }
}

// Splash → RoleSelectionScreen after 3s
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Precache images so next screen shows instantly
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await precacheImage(
        const AssetImage('assets/images/choose_background.png'),
        context,
      );
      await precacheImage(
        const AssetImage('assets/images/logo.jpg'),
        context,
      );
    });

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: _BrandBlock()),
    );
  }
}

// Brand logo + tagline
class _BrandBlock extends StatelessWidget {
  const _BrandBlock({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Ensure the logo file exists at assets/images/logo.jpg
        Image.asset(
          'assets/images/logo.jpg',
          width: 150,
          height: 150,
          errorBuilder: (_, __, ___) => const SizedBox(
            width: 150,
            height: 150,
            child: Center(child: Text('Logo not found')),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'STITCH \n we fashion your dreams',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
      ],
    );
  }
}

// Role selection UI
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fabric/background image
          Image.asset(
            'assets/images/choose_background.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: Color(0xFF0A1E40)),
          ),
          // Blue vignette overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xCC0E2A57), Color(0xCC0A1E40)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Gold-stroked headline
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            'Who are you?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: size.width < 380 ? 40 : 56,
                              fontWeight: FontWeight.w900,
                              foreground: Paint()
                                ..style = PaintingStyle.stroke
                                ..strokeWidth = 6
                                ..color = const Color(0xFFD4AF37),
                            ),
                          ),
                          Text(
                            'Who are you?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: size.width < 380 ? 40 : 56,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              shadows: const [
                                Shadow(
                                  color: Colors.black54,
                                  offset: Offset(0, 6),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),

                      // Row: Fabric Seller + Tailor
                     // All buttons in one vertical column with equal size
Column(
  children: [
    _GoldPillButton(
      label: 'FABRIC SELLER',
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const FabricSellerLoginScreen(),
          ),
        );
      },
    ),
    const SizedBox(height: 20),
    _GoldPillButton(
      label: 'TAILOR',
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const TailorLoginScreen(),
          ),
        );
      },
    ),
    const SizedBox(height: 20),
    _GoldPillButton(
      label: 'CUSTOMER',
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const CustomerLoginScreen(),
          ),
        );
      },
    ),
  ],
),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Pill button widget
class _GoldPillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool wide;
  final bool compact;

  const _GoldPillButton({
    required this.label,
    required this.onTap,
    this.wide = false,
    this.compact = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final height = compact ? 64.0 : 74.0;
    final radius = BorderRadius.circular(42);

    return InkWell(
      borderRadius: radius,
      onTap: onTap,
      child: Container(
        height: height,
        width: wide ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2F66B3), Color(0xFF15325E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: radius,
          border: Border.all(
            color: const Color(0xFFD4AF37),
            width: 4,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x80000000),
              offset: Offset(0, 10),
              blurRadius: 20,
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              letterSpacing: 1.0,
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
