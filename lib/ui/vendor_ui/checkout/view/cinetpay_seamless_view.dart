import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../config/ps_config.dart';

class CinetPaySeamlessView extends StatefulWidget {
  const CinetPaySeamlessView({
    Key? key,
    required this.transactionId,
    required this.amount,
    required this.currency,
    required this.description,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
  }) : super(key: key);

  final String transactionId;
  final double amount;
  final String currency;
  final String description;
  final String customerName;
  final String customerEmail;
  final String customerPhone;

  @override
  _CinetPaySeamlessViewState createState() => _CinetPaySeamlessViewState();
}

class _CinetPaySeamlessViewState extends State<CinetPaySeamlessView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    const String apiKey = PsConfig.cinetpayApiKey;
    final String firstName =
        widget.customerName.isNotEmpty ? widget.customerName : 'Acheteur';
    final String email = widget.customerEmail.isNotEmpty
        ? widget.customerEmail
        : 'info@mercy-rdc.com';

    final String checkoutUrl =
        'https://checkout.cinetpay.com/payment?apikey=${Uri.encodeComponent(apiKey)}&transaction_id=${Uri.encodeComponent(widget.transactionId)}&amount=${widget.amount.toInt()}&currency=${widget.currency.toUpperCase()}&description=${Uri.encodeComponent(widget.description)}&customer_name=${Uri.encodeComponent(firstName)}&customer_surname=Mercy&customer_email=${Uri.encodeComponent(email)}&customer_phone_number=${Uri.encodeComponent(widget.customerPhone)}&notify_url=${Uri.encodeComponent('${PsConfig.ps_app_url}cinetpay_notify')}&return_url=${Uri.encodeComponent('${PsConfig.ps_core_url}/cinetpay_return')}';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            print('CinetPay WebView Navigating to: $url');
            if (url.contains('cinetpay_return') ||
                url.contains('cinetpay_success') ||
                url.contains('success')) {
              Navigator.pop(context, true);
            } else if (url.contains('cinetpay_failed') ||
                url.contains('cancel')) {
              Navigator.pop(context, false);
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          },
          onWebResourceError: (WebResourceError error) {
            print('CinetPay WebResourceError: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(checkoutUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiement CinetPay'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
      body: Stack(
        children: <Widget>[
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
