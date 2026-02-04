class FabricModel {
  final String id;
  final String name;
  final String imageUrl;
  final int price;

  const FabricModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
    };
  }

  factory FabricModel.fromMap(Map<String, dynamic> map) {
    return FabricModel(
      id: map['id'],
      name: map['name'],
      imageUrl: map['imageUrl'],
      price: map['price'],
    );
  }
}
