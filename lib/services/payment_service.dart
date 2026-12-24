import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/utils/cart_store.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentService {
  /// Opens Razorpay and returns the details the server needs to verify.
  static Future<Map<String, dynamic>> pay() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      throw ApiException('Payment works only in the Android or iOS app.');
    }

    await CartStore.instance.flush();
    final order = await ApiService.instance.createPayment();
    final user = ApiService.instance.user;
    final result = Completer<Map<String, dynamic>>();
    final razorpay = Razorpay();

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
      if (result.isCompleted) return;
      result.complete({
        'razorpay_order_id': r.orderId,
        'razorpay_payment_id': r.paymentId,
        'razorpay_signature': r.signature,
      });
    });
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
      if (result.isCompleted) return;
      final msg = r.message?.trim();
      result.completeError(
        ApiException(
          (msg != null && msg.isNotEmpty) ? msg : 'Payment was not completed.',
        ),
      );
    });
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse r) {
      if (result.isCompleted) return;
      final name = r.walletName?.trim();
      result.completeError(
        ApiException(
          (name != null && name.isNotEmpty)
              ? 'External wallet ($name) is not supported yet.'
              : 'External wallet is not supported yet.',
        ),
      );
    });

    try {
      razorpay.open({
        'key': order['key_id'],
        'order_id': order['order_id'],
        'amount': order['amount'],
        'currency': 'INR',
        'name': 'Technova',
        'prefill': {
          'contact': user?['phone'] ?? '',
          'email': user?['email'] ?? '',
        },
        'theme': {'color': '#2563EB'},
      });
      return await result.future;
    } finally {
      razorpay.clear();
    }
  }
}
