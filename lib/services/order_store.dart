import '../models/order_model.dart';

class OrderStore {
  static final List<OrderModel> _orders = [];

  static void addOrder(OrderModel order) {
    _orders.add(order);
  }

  // ✅ SAME NAME jo dashboard use kar raha hai
  static List<OrderModel> getOrders() {
    return _orders;
  }

  // ✅ SAME NAME jo dashboard use kar raha hai
  static void updateStatus(String orderId, String status) {
    final index = _orders.indexWhere((o) => o.orderId == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(status: status);
    }
  }
}

