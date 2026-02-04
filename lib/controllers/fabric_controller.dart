import 'dart:io';
import '../models/fabric_model.dart';
import '../services/cloudinary_service.dart';

class FabricController {
  Future<FabricModel> createFabric({
    required File image,
    required String name,
    required int price,
  }) async {
    final imageUrl = await CloudinaryService.uploadImage(image);

    return FabricModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      imageUrl: imageUrl,
      price: price,
    );
  }
}
