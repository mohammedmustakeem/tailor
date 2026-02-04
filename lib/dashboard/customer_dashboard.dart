import 'package:flutter/material.dart';
import 'dart:math';
import 'package:tailor_app/widgets/design_card.dart';
import '../services/order_store.dart';
import '../models/order_model.dart';
import '../screens/order_detail_screen.dart';
import '../screens/cart_page.dart';  // Assuming this path; adjust if needed

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  List<OrderModel> orders = [];
  List<Map<String, dynamic>> trendyDesigns = [
    {"image": "assets/images/lahnga.png", "title": "Lahnga Design", "price": "450"},
    {"image": "assets/images/kurta.png", "title": "Kurta Style", "price": "400"},
    {"image": "assets/images/patiala.png", "title": "Patiala Suit", "price": "500"},
    {"image": "assets/images/sari.png", "title": "Sari Look", "price": "550"},
  ];

  List<Map<String, dynamic>> celebrityDesigns = [
    {"image": "assets/images/design1.png", "title": "Manish Malhotra", "price": "1200"},
    {"image": "assets/images/design2.png", "title": "Sabyasachi", "price": "1500"},
    {"image": "assets/images/design3.png", "title": "Anita Dongre", "price": "1000"},
  ];

  List<Map<String, dynamic>> cart = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    setState(() {
      orders = OrderStore.getOrders();
    });
  }

  Widget _buildMyOrders() {
    if (orders.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          "No orders placed yet",
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            "My Orders",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        ListView.builder(  // Better performance than static list
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            Color statusColor;
            switch (order.status) {
              case "ACCEPTED":
                statusColor = Colors.blue;
                break;
              case "READY_FOR_SHIP":
                statusColor = Colors.orange;
                break;
              case "SHIPPED":
                statusColor = Colors.green;
                break;
              default:
                statusColor = Colors.grey;
            }

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Order ID: ${order.orderId}",
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                      "Status: ${order.status}",
                      style: TextStyle(color: statusColor),
                    ),
                    if (order.status == "READY_FOR_SHIP") ...[
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          OrderStore.updateStatus(order.orderId, "SHIPPED");
                          setState(() {
                            orders = OrderStore.getOrders();
                          });
                        },
                        child: const Text("Confirm Shipping"),
                      ),
                    ],
                    if (order.status == "SHIPPED") ...[
                      const SizedBox(height: 10),
                      const Text(
                        "Shipping in progress",
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }  // ← THIS CLOSING BRACE WAS MISSING!

  void _addToCart(Map<String, dynamic> design, double meters, double pricePerMeter) {
    setState(() {
      cart.add({
        "design": design["title"],
        "image": design["image"],
        "meters": meters,
        "price": pricePerMeter * meters,
        "orderId": Random().nextInt(999999).toString(),
      });
    });
  }

  void _showDesignDetails(Map<String, dynamic> design) {
    TextEditingController meterController = TextEditingController();
    double pricePerMeter = double.tryParse(design["price"] ?? "450") ?? 450.0;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(design["title"], style: const TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(design["image"], height: 150, errorBuilder: (_, __, ___) => Container(height: 150)),
              const SizedBox(height: 10),
              Text("Price: ₹$pricePerMeter / meter",
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 10),
              TextField(
                controller: meterController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: "Enter meters",
                  hintStyle: TextStyle(color: Colors.white54),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                ),
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (meterController.text.isNotEmpty) {
                  double meters = double.parse(meterController.text);
                  _addToCart(design, meters, pricePerMeter);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Added to Cart")),
                  );
                }
              },
              child: const Text("Add to Cart", style: TextStyle(color: Colors.amber)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredDesigns = trendyDesigns
        .where((d) => d["title"].toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.amber[700],
        title: const Text("Customer Dashboard"),
        actions: [
          Stack(
            children: [
              IconButton(
          icon: const Icon(Icons.shopping_cart),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CartPage(cart: cart)),
            );
          },
              ),
              if (cart.isNotEmpty)
          Positioned(
            right: 11,
            top: 11,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(6),
              ),
              constraints: const BoxConstraints(
                minWidth: 12,
                minHeight: 12,
              ),
              child: Text(
                '${cart.length}',
                style: const TextStyle(
            color: Colors.white,
            fontSize: 8,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().signOut();
              Navigator.pushNamedAndRemoveUntil(
          context,
          '/role-select',
          (route) => false,
              );
            },
          ),
        ],
              if (cart.isNotEmpty)
                Positioned(
                  right: 11,
                  top: 11,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 12,
                      minHeight: 12,
                    ),
                    child: Text(
                      '${cart.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Search Bar
          TextField(
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: Colors.white),
              hintText: "Search designs, tailors, or sellers...",
              hintStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: Colors.white10,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            style: const TextStyle(color: Colors.white),
          ),

          const SizedBox(height: 20),

          // Trendy Designs
          const Text("New Trendy Designs",
              style: TextStyle(color: Colors.white, fontSize: 20)),
          const SizedBox(height: 10),
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: filteredDesigns.length,
              itemBuilder: (context, index) {
                final design = filteredDesigns[index];
                return DesignCard(
                  imageUrl: design["image"],
                  title: design["title"],
                  price: design["price"],
                  onTap: () => _showDesignDetails(design),
                );
              },
            ),
          ),

          const SizedBox(height: 25),

          // Celebrity Designs
          const Text("Celebrity Fashion Designers",
              style: TextStyle(color: Colors.white, fontSize: 20)),
          const SizedBox(height: 10),
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: celebrityDesigns.length,
              itemBuilder: (context, index) {
                final design = celebrityDesigns[index];
                return DesignCard(
                  imageUrl: design["image"],
                  title: design["title"],
                  price: design["price"],
                  onTap: () => _showDesignDetails(design),
                );
              },
            ),
          ),
          const SizedBox(height: 30),
          _buildMyOrders(),
        ],
      ),
    );
  }
}
