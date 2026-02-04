import 'package:flutter/material.dart';
import '../services/order_store.dart';
import '../models/order_model.dart';

class TailorDashboardScreen extends StatefulWidget {
  const TailorDashboardScreen({super.key});

  @override
  State<TailorDashboardScreen> createState() => _TailorDashboardScreenState();
}

class _TailorDashboardScreenState extends State<TailorDashboardScreen> {
  int _selectedIndex = 0;

  List<OrderModel> orders = [];

  final Map<String, double> _priceList = {
    "Shirt": 800,
    "Pant": 600,
    "Kurta": 1000,
    "Sherwani": 2500,
  };
  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    setState(() {
      orders = OrderStore.getOrders()
          .where((o) => o.tailorId == "default_tailor")
          .toList();
    });
  }

  void _updatePrice(String item, double price) {
    setState(() {
      _priceList[item] = price;
    });
  }

  void _addNewItem(String name, double price) {
    setState(() {
      _priceList[name] = price;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1E40),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD4AF37),
        title: const Text(
          "Tailor Dashboard",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: _buildBody(),

      // 👇 Add this FloatingActionButton here
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFD4AF37),
        onPressed: () {
          TextEditingController itemController = TextEditingController();
          TextEditingController priceController = TextEditingController();

          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text("Add New Item & Price"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: itemController,
                      decoration: const InputDecoration(labelText: "Item Name"),
                    ),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Price"),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      final name = itemController.text;
                      final price = double.tryParse(priceController.text);
                      if (name.isNotEmpty && price != null) {
                        _addNewItem(name, price);
                      }
                      Navigator.pop(context);
                    },
                    child: const Text("Add"),
                  )
                ],
              );
            },
          );
        },
        child: const Icon(Icons.add),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFD4AF37),
        unselectedItemColor: Colors.white70,
        backgroundColor: const Color(0xFF0E2A57),
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: "Orders"),
          BottomNavigationBarItem(icon: Icon(Icons.monetization_on), label: "Prices"),
          BottomNavigationBarItem(icon: Icon(Icons.lightbulb_outline), label: "Suggestions"),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildOrdersTab();
      case 1:
        return _buildPriceTab();
      case 2:
        return _buildSuggestionsTab();
      default:
        return _buildOrdersTab();
    }
  }

  Widget _buildOrdersTab() {
    if (orders.isEmpty) {
      return const Center(
        child: Text(
          "No orders yet",
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];

        Color statusColor;
        switch (order.status) {
          case "accepted":
            statusColor = Colors.blueAccent;
            break;
          case "completed":
            statusColor = Colors.green;
            break;
          default:
            statusColor = Colors.orangeAccent;
        }

        return Card(
          color: Colors.white10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            leading: const Icon(Icons.receipt, color: Colors.white),
            title: Text(
              "Order ID: ${order.orderId}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              "Status: ${order.status}",
              style: TextStyle(color: statusColor),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (order.status == "PLACED")
                  IconButton(
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  tooltip: "Accept Order",
                  onPressed: () {
                    OrderStore.updateStatus(order.orderId, "ACCEPTED");
                    _loadOrders();
                  },
                  ),
                if (order.status == "ACCEPTED")
                  IconButton(
                  icon: const Icon(Icons.local_shipping, color: Colors.orange),
                  tooltip: "Ready for Shipping",
                  onPressed: () {
                    OrderStore.updateStatus(order.orderId, "READY_FOR_SHIP");
                    _loadOrders();
                  },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriceTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: _priceList.entries.map((entry) {
        final controller = TextEditingController(text: entry.value.toStringAsFixed(0));
        return Card(
          color: Colors.white10,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            title: Text(entry.key, style: const TextStyle(color: Colors.white, fontSize: 18)),
            trailing: SizedBox(
              width: 100,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(border: InputBorder.none, prefixText: "₹ "),
                onSubmitted: (val) {
                  final price = double.tryParse(val);
                  if (price != null) _updatePrice(entry.key, price);
                },
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

// 🧵 Suggestions Tab — Shows Customer Trends & Trending Designs
Widget _buildSuggestionsTab() {
  // 🟡 Customer Preferences (Last 15 Days)
  List<Map<String, dynamic>> trendingOrders = [
    {"type": "Lahnga", "count": 12},
    {"type": "Kurta", "count": 8},
    {"type": "Patiala", "count": 5},
  ];

  // 🟢 Trending Designs (Horizontal Scroll Section)
  List<Map<String, dynamic>> trendyDesigns = [
    {"image": "assets/images/lahnga.png", "title": "Lahnga Design"},
    {"image": "assets/images/kurta.png", "title": "Kurta Style"},
    {"image": "assets/images/patiala.png", "title": "Patiala Suit"},
  ];

  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      // 📊 Customer Preferences
      const Text(
        "Customer Preferences (Last 15 Days)",
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 10),

      // 🔸 Trending Order Counts
      ...trendingOrders.map(
        (item) => ListTile(
          title: Text(
            item["type"],
            style: const TextStyle(color: Colors.white),
          ),
          trailing: Text(
            "${item["count"]} Orders",
            style: const TextStyle(color: Color(0xFFD4AF37)),
          ),
        ),
      ),

      const SizedBox(height: 20),

      // 🧶 Trending Designs Section
      const Text(
        "Trending Designs",
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 10),

      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children:
              trendyDesigns.map((design) => _buildDesignCard(design)).toList(),
        ),
      ),

      const SizedBox(height: 25),

      // 💡 Helpful Tip
      const Text(
        "✨ Tip: Lahnga and Kurta designs are trending this month! Consider offering discounts.",
        style: TextStyle(
          color: Colors.white70,
          fontStyle: FontStyle.italic,
        ),
      ),
    ],
  );
}

// 🧱 Helper Widget: Design Card (for images in the Trending Designs section)
Widget _buildDesignCard(Map<String, dynamic> design) {
  return Container(
    width: 150,
    margin: const EdgeInsets.only(right: 12),
    decoration: BoxDecoration(
      color: Colors.white10,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          blurRadius: 4,
          offset: const Offset(2, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          child: Image.asset(
            design["image"],
            height: 120,
            width: 150,
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            design["title"],
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
      ],
    ),
  );
}
}
