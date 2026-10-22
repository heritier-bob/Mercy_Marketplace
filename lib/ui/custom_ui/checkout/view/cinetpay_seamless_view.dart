import 'package:flutter/material.dart';
import '../../../vendor_ui/checkout/view/cinetpay_seamless_view.dart';

class CustomCinetPaySeamlessView extends StatelessWidget {
  const CustomCinetPaySeamlessView({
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
  Widget build(BuildContext context) {
    return CinetPaySeamlessView(
      transactionId: transactionId,
      amount: amount,
      currency: currency,
      description: description,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
    );
  }
}
