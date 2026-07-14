import 'package:flutter/material.dart';
import 'package:flutter_paystack_plus/flutter_paystack_plus.dart';

class PaymentService {
  // Replace with your actual keys from Paystack Dashboard
  static const String _publicKey = 'pk_test_your_public_key_here';
  static const String _secretKey = 'sk_test_your_secret_key_here'; // Required for client-side mobile initialization

  /// Initializes the payment service (if needed by the package)
  Future<void> initialize() async {
    // flutter_paystack_plus doesn't require a global initialize call like the old one,
    // but we keep this method for compatibility with your main.dart.
  }

  /// Opens the Paystack checkout popup
  Future<bool> checkout({
    required BuildContext context,
    required String email,
    required int amountInKobo,
    String? reference,
  }) async {
    bool isSuccess = false;

    try {
      await FlutterPaystackPlus.openPaystackPopup(
        context: context,
        publicKey: _publicKey,
        secretKey: _secretKey,
        customerEmail: email,
        amount: amountInKobo.toString(),
        reference: reference ?? _getReference(),
        currency: 'NGN',
        callBackUrl: "https://your-callback-url.com", // Set in Paystack Dashboard
        onSuccess: () {
          isSuccess = true;
        },
        onClosed: () {
          // User closed the window
        },
      );
    } catch (e) {
      debugPrint('Payment Error: $e');
    }

    return isSuccess;
  }

  String _getReference() {
    return 'txn_${DateTime.now().millisecondsSinceEpoch}';
  }
}
