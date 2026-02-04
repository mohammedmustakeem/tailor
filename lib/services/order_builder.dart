import '../models/order_model.dart';
import 'local_preferences.dart';
import 'order_store.dart';


class OrderBuilder {
  static Future<OrderModel> buildOrder() async {
    final tailorSelected = await LocalPreferences.isTailorSelected();
    final fabricToTailor = await LocalPreferences.isFabricToTailor();

    final addressData = await LocalPreferences.getAddress();

    final order = OrderModel(
      orderId: DateTime.now().millisecondsSinceEpoch.toString(),
      tailorId: tailorSelected ? "default_tailor" : "",
      status: "PLACED",
      tailorSelected: tailorSelected,
      fabricToTailor: fabricToTailor,
      address: addressData['address'] ?? '',
      city: addressData['city'] ?? '',
      pincode: addressData['pincode'] ?? '',
      mobile: addressData['mobile'] ?? '',
      createdAt: DateTime.now(),
    );

    OrderStore.addOrder(order);

    return order;
    }
  }
