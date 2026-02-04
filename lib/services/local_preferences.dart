import 'package:shared_preferences/shared_preferences.dart';

class LocalPreferences {
  // Address keys
  static const _address = 'address';
  static const _city = 'city';
  static const _pincode = 'pincode';
  static const _mobile = 'mobile';

  // Flow keys
  static const _tailorSelected = 'tailor_selected';
  static const _fabricToTailor = 'fabric_to_tailor';

  // Save address (phone local)
  static Future<void> saveAddress({
    required String address,
    required String city,
    required String pincode,
    String? mobile,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_address, address);
    await prefs.setString(_city, city);
    await prefs.setString(_pincode, pincode);
    if (mobile != null) await prefs.setString(_mobile, mobile);
  }

  // Get address
  static Future<Map<String, String>> getAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'address': prefs.getString(_address) ?? '',
      'city': prefs.getString(_city) ?? '',
      'pincode': prefs.getString(_pincode) ?? '',
      'mobile': prefs.getString(_mobile) ?? '',
    };
  }

  // Tailor selected?
  static Future<void> setTailorSelected(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_tailorSelected, value);
  }

  static Future<bool> isTailorSelected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_tailorSelected) ?? false;
  }

  // Fabric delivery option
  static Future<void> setFabricToTailor(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_fabricToTailor, value);
  }

  static Future<bool> isFabricToTailor() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_fabricToTailor) ?? false;
  }
}
