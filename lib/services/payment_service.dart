import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter/material.dart';

class PaymentService {
  late Razorpay _razorpay;

  void init({
    required VoidCallback onSuccess,
    required VoidCallback onFailure,
  }) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (_) => onSuccess());
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (_) => onFailure());
  }

  void openPayment({
    required int amount, // in paise
    required String name,
    required String description,
  }) {
    var options = {
      'key': 'rzp_test_S31cr4uUk9MWGT', // 🔴 test key use karo
      'amount': amount,
      'name': name,
      'description': description,
      'prefill': {'contact': '', 'email': ''},
    };

    _razorpay.open(options);
  }

  void dispose() {
    _razorpay.clear();
  }
}
