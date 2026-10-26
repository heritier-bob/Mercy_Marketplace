import 'package:flutter/material.dart';


const Color _green = Color(0xFF176B45);
const Color _darkGreen = Color(0xFF104D33);
const Color _lightGreen = Color(0xFFEAF5EE);
const Color _background = Color(0xFFF7F9F7);
const Color _text = Color(0xFF172B22);
const Color _muted = Color(0xFF738078);

class MaishaPayWalletSheet {
  static Future<Map<String, String>?> show(
    BuildContext context, {
    required String amount,
    required String currency,
    required String purposeLabel,
  }) async {
    final controller = TextEditingController();
    String selectedProvider = 'AIRTEL';
    String? walletError;

    try {
      return await showModalBottomSheet<Map<String, String>>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.45),
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (context, setSheetState) {
              final keyboardInset = MediaQuery.of(context).viewInsets.bottom;

              return Padding(
                padding: EdgeInsets.only(bottom: keyboardInset),
                child: Container(
                  decoration: const BoxDecoration(
                    color: _background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 42,
                              height: 5,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD5DED8),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(
                                    color: const Color(0xFFE4EAE5),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: _green,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Paiement sécurisé',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: _text,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Propulsé par MaishaPay',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: _muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.verified_user_rounded,
                                color: _green,
                                size: 25,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0xFFE5ECE6),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'MONTANT À PAYER',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                    color: _muted,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  '$amount $currency',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: _darkGreen,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _lightGreen,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.shopping_bag_rounded,
                                        color: _green,
                                        size: 17,
                                      ),
                                      const SizedBox(width: 7),
                                      Flexible(
                                        child: Text(
                                          purposeLabel,
                                          style: const TextStyle(
                                            color: _darkGreen,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),
                          const Text(
                            'Choisissez votre opérateur',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _text,
                            ),
                          ),
                          const SizedBox(height: 13),
                          Row(
                            children: [
                              Expanded(
                                child: _OperatorCard(
                                  name: 'Airtel',
                                  subtitle: 'Airtel Money',
                                  color: const Color(0xFFE32936),
                                  imagePath: 'assets/images/payment/airte.png',
                                  selected: selectedProvider == 'AIRTEL',
                                  onTap: () => setSheetState(
                                    () => selectedProvider = 'AIRTEL',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _OperatorCard(
                                  name: 'Orange',
                                  subtitle: 'Orange Money',
                                  color: const Color(0xFFED7900),
                                  imagePath: 'assets/images/payment/orange.jpg',
                                  selected: selectedProvider == 'ORANGE',
                                  onTap: () => setSheetState(
                                    () => selectedProvider = 'ORANGE',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _OperatorCard(
                                  name: 'M-Pesa',
                                  subtitle: 'Vodacom',
                                  color: const Color(0xFFE32936),
                                  imagePath:
                                      'assets/images/payment/vodacom.png',
                                  selected: selectedProvider == 'MPESA',
                                  onTap: () => setSheetState(
                                    () => selectedProvider = 'MPESA',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                          const Text(
                            'Numéro Mobile Money',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: _text,
                            ),
                          ),
                          const SizedBox(height: 9),
                          TextField(
                            controller: controller,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) {
                              if (walletError != null) {
                                setSheetState(() => walletError = null);
                              }
                            },
                            decoration: InputDecoration(
                              hintText: '+243 XXX XXX XXX',
                              prefixIcon: const Icon(
                                Icons.smartphone_rounded,
                                color: _green,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              errorText: walletError,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 18,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDDE6DF),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDDE6DF),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: _green,
                                  width: 1.6,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                color: _green,
                                size: 17,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Utilisez le numéro associé à votre '
                                  'portefeuille Mobile Money. Vous devrez '
                                  'peut-être confirmer la transaction auprès '
                                  'de votre opérateur.',
                                  style: TextStyle(
                                    color: _muted,
                                    fontSize: 12,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                              ),
                              onPressed: () {
                                final wallet = controller.text.trim();
                                final digits =
                                    wallet.replaceAll(RegExp(r'\D'), '');

                                if (digits.length < 9) {
                                  setSheetState(() {
                                    walletError =
                                        'Veuillez vérifier votre numéro.';
                                  });
                                  return;
                                }

                                Navigator.of(sheetContext).pop({
                                  'provider': selectedProvider,
                                  'wallet_id': wallet,
                                });
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.lock_rounded, size: 19),
                                  SizedBox(width: 9),
                                  Text(
                                    'Continuer vers le paiement',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(width: 7),
                                  Icon(Icons.arrow_forward_rounded, size: 18),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Center(
                            child: Text(
                              'Paiement traité par MaishaPay',
                              style: TextStyle(
                                fontSize: 11,
                                color: _muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      controller.dispose();
    }
  }
}

class _OperatorCard extends StatelessWidget {
  const _OperatorCard({
    required this.name,
    required this.subtitle,
    required this.color,
    required this.imagePath,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String subtitle;
  final Color color;
  final String imagePath;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _lightGreen : Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: selected ? _green : const Color(0xFFE2E9E3),
              width: selected ? 1.7 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: selected ? _green : const Color(0xFFE5ECE6),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.smartphone_rounded,
                      color: color,
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 9),
              Text(
                name,
                style: TextStyle(
                  color: _text,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 9, color: _muted),
              ),
              const SizedBox(height: 9),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 19,
                color: selected ? _green : const Color(0xFFD3DDD5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
