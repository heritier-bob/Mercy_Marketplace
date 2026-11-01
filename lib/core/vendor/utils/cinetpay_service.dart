import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../config/ps_config.dart';

class CinetPayResult {
  CinetPayResult({this.paymentUrl, this.errorMessage, this.isSuccess = false});
  final String? paymentUrl;
  final String? errorMessage;
  final bool isSuccess;
}

class CinetPayService {
  // Endpoints officiels CinetPay API (v1 & v2)
  static const List<String> _initUrls = <String>[
    'https://api.cinetpay.net/v1/payment',
    'https://api.cinetpay.com/v2/payment/initialization',
  ];

  /// Generates the direct CinetPay Express Checkout Gateway URL
  static String getDirectExpressCheckoutUrl({
    required String transactionId,
    required double amount,
    required String currency,
    required String description,
  }) {
    return 'https://checkout.cinetpay.com/payment?apikey=${Uri.encodeComponent(PsConfig.cinetpayApiKey)}&transaction_id=${Uri.encodeComponent(transactionId)}&amount=${amount.toInt()}&currency=${currency.toUpperCase()}&description=${Uri.encodeComponent(description)}';
  }

  /// Initialise la transaction CinetPay v1/v2 API
  static Future<CinetPayResult> initiateCheckout({
    required String transactionId,
    required double amount,
    required String currency, // "CDF", "USD", "XOF", "XAF"
    required String description,
    required String customerEmail,
    required String customerPhone,
    required String customerName,
  }) async {
    final String directExpressUrl = getDirectExpressCheckoutUrl(
      transactionId: transactionId,
      amount: amount,
      currency: currency,
      description: description,
    );

    // S'assurer que merchant_transaction_id ne dépasse pas 30 caractères
    final String merchantTxId = transactionId.length > 30
        ? transactionId.substring(0, 30)
        : transactionId;

    String firstName = 'Acheteur';
    String lastName = 'Mercy';
    if (customerName.trim().isNotEmpty) {
      final List<String> parts = customerName.trim().split(' ');
      firstName = parts.first.length >= 2 ? parts.first : 'Acheteur';
      if (parts.length > 1) {
        lastName = parts.sublist(1).join(' ');
      }
    }
    if (lastName.length < 2) {
      lastName = 'Mercy';
    }

    final String finalEmail =
        customerEmail.isNotEmpty ? customerEmail : 'info@mercy-rdc.com';

    final Map<String, dynamic> body = <String, dynamic>{
      'merchant_transaction_id': merchantTxId,
      'amount': amount.toInt(),
      'currency': currency.toUpperCase(),
      'lang': 'fr',
      'designation': description,
      'client_first_name': firstName,
      'client_last_name': lastName,
      'client_email': finalEmail,
      'client_phone_number': customerPhone,
      'success_url': '${PsConfig.ps_core_url}/cinetpay_success',
      'failed_url': '${PsConfig.ps_core_url}/cinetpay_failed',
      'notify_url': '${PsConfig.ps_app_url}cinetpay_notify',
      'direct_pay': false,
      'apikey': PsConfig.cinetpayApiKey,
      'password': PsConfig.cinetpayApiPassword,
      'secret_key': PsConfig.cinetpayApiPassword,
      'transaction_id': merchantTxId,
      'customer_name': firstName,
      'customer_surname': lastName,
      'customer_email': finalEmail,
      'customer_phone_number': customerPhone,
      'return_url': '${PsConfig.ps_core_url}/cinetpay_success',
      'channels': 'ALL',
    };

    final Map<String, String> headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer ${PsConfig.cinetpayApiKey}',
    };

    for (final String initUrl in _initUrls) {
      try {
        print('Posting CinetPay to $initUrl');
        final http.Response response = await http
            .post(
              Uri.parse(initUrl),
              headers: headers,
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 3));

        if (response.statusCode == 200 || response.statusCode == 201) {
          final dynamic data = jsonDecode(response.body);
          if (data is Map) {
            String? paymentUrl = data['payment_url'] as String?;
            if (paymentUrl == null && data['data'] is Map) {
              paymentUrl = data['data']['payment_url'] as String?;
            }
            if (paymentUrl != null && paymentUrl.isNotEmpty) {
              return CinetPayResult(paymentUrl: paymentUrl, isSuccess: true);
            }
          }
        }
      } catch (e) {
        print('CinetPay API Notice ($initUrl): $e');
      }
    }

    return CinetPayResult(paymentUrl: directExpressUrl, isSuccess: true);
  }
}
