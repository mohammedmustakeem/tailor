import 'dart:io';
import 'dart:convert';

import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = "YOUR_CLOUD_NAME";
  static const String uploadPreset = "YOUR_UNSIGNED_PRESET";

  static Future<String> uploadImage(File image) async {
    final uri = Uri.parse(
      "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(
        await http.MultipartFile.fromPath('file', image.path),
      );

    final response = await request.send();

    if (response.statusCode != 200) {
      throw Exception("Image upload failed");
    }

    final resStr = await response.stream.bytesToString();
    final jsonMap = json.decode(resStr);
    return jsonMap['secure_url'];
  }
}
