import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../config/ps_config.dart';

class MaishaPayResult {
  MaishaPayResult({
    this.transactionReference,
    this.status,
    this.errorMessage,
    this.orderFinalized,
    this.isSuccess = false,
  });

  final String? transactionReference;
  final String? status;
  final String? errorMessage;
  final bool? orderFinalized;
  final bool isSuccess;
}

class MaishaPayService {
  static Map<String, String> _headers({
    required String headerToken,
  }) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': PsConfig.ps_bearer_token,
      'header-token': headerToken,
    };
  }

  static Future<MaishaPayResult> initiateOrderPayment({
    required String orderId,
    required String provider,
    required String walletId,
    required String loginUserId,
    required String languageSymbol,
    required String headerToken,
  }) async {
    try {
      final uri = Uri.parse(
        '${PsConfig.ps_app_url}maishapay/order/initiate',
      ).replace(queryParameters: {
        'login_user_id': loginUserId,
        'language_symbol': languageSymbol,
      });

      final response = await http
          .post(
        uri,
        headers: _headers(headerToken: headerToken),
        body: jsonEncode({
          'order_id': int.tryParse(orderId) ?? orderId,
          'provider': provider,
          'wallet_id': walletId,
        }),
      )
          .timeout(const Duration(seconds: 45));

      final Map<String, dynamic> body =
      jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          body['success'] == true &&
          body['transaction_reference'] != null) {
        return MaishaPayResult(
          isSuccess: true,
          transactionReference:
          body['transaction_reference'].toString(),
          status: body['status']?.toString() ?? 'PENDING',
        );
      }

      return MaishaPayResult(
        errorMessage: body['message']?.toString() ??
            'Impossible d’initialiser le paiement.',
      );
    } catch (e) {
      return MaishaPayResult(
        errorMessage: 'Erreur de communication avec le serveur : $e',
      );
    }
  }

  static Future<MaishaPayResult> checkStatus({
    required String reference,
    required String loginUserId,
    required String languageSymbol,
    required String headerToken,
  }) async {
    try {
      final uri = Uri.parse(
        '${PsConfig.ps_app_url}maishapay/status/'
            '${Uri.encodeComponent(reference)}',
      ).replace(queryParameters: {
        'login_user_id': loginUserId,
        'language_symbol': languageSymbol,
      });

      final response = await http
          .get(
        uri,
        headers: _headers(headerToken: headerToken),
      )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> body =
      jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        final String? msg = body['message']?.toString() ??
            body['status_message']?.toString() ??
            body['error_message']?.toString() ??
            body['reason']?.toString();
        return MaishaPayResult(
          isSuccess: true,
          transactionReference:
          body['transaction_reference']?.toString(),
          status: body['status']?.toString() ?? 'PENDING',
          errorMessage: msg,
          orderFinalized: body['order_finalized'] == true,
        );
      }

      return MaishaPayResult(
        errorMessage: body['message']?.toString() ??
            'Impossible de vérifier le paiement.',
      );
    } catch (e) {
      return MaishaPayResult(
        errorMessage: 'Erreur de vérification : $e',
      );
    }
  }
}