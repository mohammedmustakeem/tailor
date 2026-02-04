import 'package:flutter/material.dart';
import '../models/order_model.dart';

class FabricDashboard extends StatefulWidget {
  const FabricDashboard({super.key});

  @override
  _FabricDashboardState createState() => _FabricDashboardState();
}

class _FabricDashboardState extends State<FabricDashboard> {
  final TextEditingController searchController = TextEditingController();

  // 📦 Orders Data (with price)
  final List<Map<String, dynamic>> _orders = [
    {
      "orderId": "FAB202511010001",
      "customer": "Ayesha",
      "fabric": "Cotton Kurta Fabric",
      "status": "New",
      "price": 1200
    },
    {
      "orderId": "FAB202511010002",
      "customer": "Ravi",
      "fabric": "Silk Saree Fabric",
      "status": "Pending",
      "price": 2500
    },
    {
      "orderId": "FAB202511010003",
      "customer": "Priya",
      "fabric": "Linen Shirt Fabric",
      "status": "Completed",
      "price": 1800
    },
  ];

  List<Map<String, dynamic>> stockItems = [
    {"name": "Silk Fabric", "stock": 12},
    {"name": "Cotton Fabric", "stock": 5},
    {"name": "Linen Fabric", "stock": 8},
  ];

  int _selectedTab = 0; // For navigation

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1E40),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD4AF37),
        title: const Text(
          "Fabric Seller Dashboard",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFFD4AF37),
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black54,
        currentIndex: _selectedTab,
        onTap: (index) => setState(() => _selectedTab = index),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: "Orders"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Stock"),
        ],
      ),
      body: _selectedTab == 0
          ? _buildMainDashboard()
          : _selectedTab == 1
              ? _buildOrdersTab()
              : _buildStockTab(),
    );
  }

  // 🏠 Dashboard (Main Overview)
  Widget _buildMainDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔍 Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: "Search trendy fabrics...",
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 🧾 Dashboard Cards
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildDashboardCard("Today's Orders", "5", Icons.today),
              _buildDashboardCard("Pending Orders", "2", Icons.pending_actions),
              _buildDashboardCard("Completed Orders", "12", Icons.check_circle),
              _buildDashboardCard("Deliveries", "3", Icons.local_shipping),
            ],
          ),
        ],
      ),
    );
  }

  // 📦 Orders Tab (with Total Sells & Income Summary)
  Widget _buildOrdersTab() {
    // 💰 Calculate totals
    double totalIncome = 0;
    int completedOrders = 0;

    for (var order in _orders) {
      if (order["status"] == "Completed") {
        completedOrders++;
        totalIncome += order["price"] ?? 0;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 🟨 Summary Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryCard(
                  "Total Orders", _orders.length.toString(), Icons.shopping_cart),
              _buildSummaryCard(
                  "Completed", completedOrders.toString(), Icons.check_circle),
              _buildSummaryCard("Income",
                  "₹${totalIncome.toStringAsFixed(0)}", Icons.currency_rupee),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 🧾 Orders List
        ..._orders.map((order) {
          Color statusColor;
          switch (order["status"]) {
            case "Accepted":
              statusColor = Colors.blueAccent;
              break;
            case "Completed":
              statusColor = Colors.green;
              break;
            case "Rejected":
              statusColor = Colors.redAccent;
              break;
            default:
              statusColor = Colors.orangeAccent;
          }

          return Card(
            color: Colors.white10,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              title: Text(
                "${order['customer']} ordered: ${order['fabric']}",
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                "Order ID: ${order['orderId']} | Price: ₹${order['price']} | Status: ${order['status']}",
                style: TextStyle(color: statusColor),
              ),
              trailing: PopupMenuButton<String>(
                color: Colors.white,
                onSelected: (val) => setState(() => order["status"] = val),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: "Accepted", child: Text("Accept")),
                  PopupMenuItem(value: "Rejected", child: Text("Reject")),
                  PopupMenuItem(value: "Completed", child: Text("Complete")),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // 💡 Summary Card Widget
  Widget _buildSummaryCard(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFD4AF37), size: 28),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  // 🧾 Stock Tab
  Widget _buildStockTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          "Stock Line Updates",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        ...stockItems.map((item) => _buildStockCard(item)),
      ],
    );
  }

  // 📊 Dashboard Card
  Widget _buildDashboardCard(String title, String value, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: const Color(0xFFD4AF37)),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black)),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  // 📦 Stock Card
  Widget _buildStockCard(Map<String, dynamic> item) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(item["name"]),
        trailing: Text(
          "${item["stock"]} pcs",
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
    );
  }
}
