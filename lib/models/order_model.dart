class OrderModel {
  // 🔥 CORE IDENTIFIERS
  final String orderId;      // unique order id
  final String tailorId;     // jis tailor ko order mila
  final String status;       // placed / accepted / ready / delivered

  // 🔁 FLOW FLAGS
  final bool tailorSelected;
  final bool fabricToTailor;

  // 🚚 DELIVERY DETAILS
  final String address;
  final String city;
  final String pincode;
  final String mobile;

  // ⏰ META
  final DateTime createdAt;

  OrderModel({
    required this.orderId,
    required this.tailorId,
    required this.status,
    required this.tailorSelected,
    required this.fabricToTailor,
    required this.address,
    required this.city,
    required this.pincode,
    required this.mobile,
    required this.createdAt,
  });

  // 🔄 Firestore / DB save ke liye
  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'tailorId': tailorId,
      'status': status,
      'tailorSelected': tailorSelected,
      'fabricToTailor': fabricToTailor,
      'address': address,
      'city': city,
      'pincode': pincode,
      'mobile': mobile,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // 🔄 Firestore / DB se read ke liye
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderId: map['orderId'],
      tailorId: map['tailorId'],
      status: map['status'],
      tailorSelected: map['tailorSelected'],
      fabricToTailor: map['fabricToTailor'],
      address: map['address'],
      city: map['city'],
      pincode: map['pincode'],
      mobile: map['mobile'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  // 🔁 Update order fields safely  ✅ (CLASS KE ANDAR)
  OrderModel copyWith({
    String? orderId,
    String? tailorId,
    String? status,
    bool? tailorSelected,
    bool? fabricToTailor,
    String? address,
    String? city,
    String? pincode,
    String? mobile,
    DateTime? createdAt,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      tailorId: tailorId ?? this.tailorId,
      status: status ?? this.status,
      tailorSelected: tailorSelected ?? this.tailorSelected,
      fabricToTailor: fabricToTailor ?? this.fabricToTailor,
      address: address ?? this.address,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      mobile: mobile ?? this.mobile,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
