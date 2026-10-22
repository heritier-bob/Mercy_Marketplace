import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../../../../../../../config/ps_colors.dart';
import '../../../../../../../../config/ps_config.dart';
import '../../../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../../../core/vendor/provider/app_info/app_info_provider.dart';
import '../../../../../../../../core/vendor/provider/promotion/item_promotion_provider.dart';
import '../../../../../../../../core/vendor/provider/user/user_provider.dart';
import '../../../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../../../core/vendor/viewobject/product.dart';
import 'demo_warning_dialog.dart';

const Color _maishaGreen = Color(0xFF176B45);
const Color _maishaDarkGreen = Color(0xFF104D33);
const Color _maishaLightGreen = Color(0xFFEAF5EE);
const Color _maishaBackground = Color(0xFFF7F9F7);
const Color _maishaText = Color(0xFF172B22);
const Color _maishaMuted = Color(0xFF738078);

class MaishaPayButton extends StatelessWidget {
  const MaishaPayButton({
    super.key,
    required this.product,
    required this.amount,
    required this.howManyDay,
    required this.selectedDate,
    required this.selectedTime,
    required this.provider,
    required this.appProvider,
    required this.userProvider,
  });

  final Product product;
  final String amount;
  final String howManyDay;
  final String selectedDate;
  final DateTime selectedTime;
  final ItemPromotionProvider? provider;
  final AppInfoProvider? appProvider;
  final UserProvider? userProvider;

  String _formatStartDate(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    final String hour = date.hour.toString().padLeft(2, '0');
    final String minute = date.minute.toString().padLeft(2, '0');
    final String second = date.second.toString().padLeft(2, '0');

    return '$year-$month-$day $hour:$minute:$second';
  }

  Future<void> _showMessage(
      BuildContext context,
      String message,
      ) async {
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: _maishaText,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'OK',
              style: TextStyle(
                color: _maishaGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Premium bottom sheet for Mobile Money selection.
  Future<Map<String, String>?> _requestWalletDetails(
      BuildContext context,
      ) async {
    final TextEditingController walletController =
    TextEditingController();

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
              final double keyboardInset =
                  MediaQuery.of(context).viewInsets.bottom;

              return Padding(
                padding: EdgeInsets.only(bottom: keyboardInset),
                child: Container(
                  decoration: const BoxDecoration(
                    color: _maishaBackground,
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
                                  color: _maishaGreen,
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
                                        fontSize: 21,
                                        fontWeight: FontWeight.w800,
                                        color: _maishaText,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Propulsé par MaishaPay',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: _maishaMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.verified_user_rounded,
                                color: _maishaGreen,
                                size: 25,
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // Promotion amount card.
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
                                    color: _maishaMuted,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  '${amount} ${appProvider?.appInfo.data?.currencyShortForm ?? 'CDF'}',
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    color: _maishaDarkGreen,
                                    letterSpacing: -0.8,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _maishaLightGreen,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.campaign_rounded,
                                        color: _maishaGreen,
                                        size: 17,
                                      ),
                                      const SizedBox(width: 7),
                                      Text(
                                        'Promotion · $howManyDay jour(s)',
                                        style: const TextStyle(
                                          color: _maishaDarkGreen,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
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
                              color: _maishaText,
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
                                  onTap: () {
                                    setSheetState(() {
                                      selectedProvider = 'AIRTEL';
                                    });
                                  },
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
                                  onTap: () {
                                    setSheetState(() {
                                      selectedProvider = 'ORANGE';
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _OperatorCard(
                                  name: 'M-Pesa',
                                  subtitle: 'Vodacom',
                                  color: const Color(0xFFE32936),
                                  imagePath: 'assets/images/payment/vodacom.png',
                                  selected: selectedProvider == 'MPESA',
                                  onTap: () {
                                    setSheetState(() {
                                      selectedProvider = 'MPESA';
                                    });
                                  },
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
                              color: _maishaText,
                            ),
                          ),
                          const SizedBox(height: 9),

                          TextField(
                            controller: walletController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) {
                              if (walletError != null) {
                                setSheetState(() {
                                  walletError = null;
                                });
                              }
                            },
                            decoration: InputDecoration(
                              hintText: '+243 XXX XXX XXX',
                              hintStyle: const TextStyle(
                                color: Color(0xFFA0AAA3),
                              ),
                              prefixIcon: const Icon(
                                Icons.smartphone_rounded,
                                color: _maishaGreen,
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
                                  color: _maishaGreen,
                                  width: 1.6,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                color: _maishaGreen,
                                size: 17,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Utilisez le numéro associé à votre '
                                      'portefeuille Mobile Money. Vous devrez '
                                      'peut-être confirmer la transaction auprès '
                                      'de votre opérateur.',
                                  style: TextStyle(
                                    color: _maishaMuted,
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
                                backgroundColor: _maishaGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                              ),
                              onPressed: () {
                                final String wallet =
                                walletController.text.trim();

                                if (wallet.isEmpty) {
                                  setSheetState(() {
                                    walletError =
                                    'Veuillez saisir votre numéro.';
                                  });
                                  return;
                                }

                                if (wallet.length < 8) {
                                  setSheetState(() {
                                    walletError =
                                    'Vérifiez le numéro saisi.';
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
                                color: _maishaMuted,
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
      walletController.dispose();
    }
  }

  Future<void> _showLoading(
      BuildContext context,
      String message,
      ) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        content: Row(
          children: [
            const SizedBox(
              width: 25,
              height: 25,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                color: _maishaGreen,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: _maishaText,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startMaishaPayPayment(
      BuildContext context,
      ) async {
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(
      context,
      listen: false,
    );

    final String userId = valueHolder.loginUserId ?? '';
    final String headerToken = valueHolder.headerToken ?? '';

    final int? itemId = int.tryParse(product.id ?? '');
    final int? days = int.tryParse(howManyDay);
    final double? enteredAmount = double.tryParse(amount);

    if (userId.isEmpty || headerToken.isEmpty) {
      await _showMessage(
        context,
        'Votre session a expiré. Veuillez vous reconnecter.',
      );
      return;
    }

    if (itemId == null ||
        itemId <= 0 ||
        days == null ||
        days < 1 ||
        enteredAmount == null ||
        !enteredAmount.isFinite ||
        enteredAmount <= 0) {
      await _showMessage(
        context,
        'Les informations de la promotion sont invalides.',
      );
      return;
    }

    final DateTime now = DateTime.now();
    final DateTime promotionDate = selectedTime.isBefore(now) ? now : selectedTime;
    final String formattedStartDate = _formatStartDate(promotionDate);

    final bool isDemo = valueHolder.isDemoForPayment ?? false;

    if (isDemo) {
      await callDemoWarningDialog(context);
      if (!context.mounted) return;
    }

    final Map<String, String>? walletDetails =
    await _requestWalletDetails(context);

    if (walletDetails == null || !context.mounted) return;

    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': PsConfig.ps_bearer_token,
      'header-token': headerToken,
    };

    final Map<String, String> queryParameters = {
      'login_user_id': userId,
      'language_symbol': valueHolder.languageCode ?? 'en',
    };

    final Uri initiateUri = Uri.parse(
      '${PsConfig.ps_app_url}maishapay/promotion/initiate',
    ).replace(queryParameters: queryParameters);

    bool loadingVisible = false;

    try {
      _showLoading(context, 'Initialisation du paiement...');
      loadingVisible = true;

      final http.Response response = await http
          .post(
        initiateUri,
        headers: headers,
        body: jsonEncode({
          'item_id': itemId,
          'how_many_day': days,
          'start_date': formattedStartDate,
          'provider': walletDetails['provider'],
          'wallet_id': walletDetails['wallet_id'],
        }),
      )
          .timeout(const Duration(seconds: 40));

      if (!context.mounted) return;

      if (loadingVisible) {
        Navigator.of(context, rootNavigator: true).pop();
        loadingVisible = false;
      }

      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        throw Exception(
          'Le serveur a renvoyé une réponse invalide '
              '(HTTP ${response.statusCode}).',
        );
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          'HTTP ${response.statusCode} : ${response.body}',
        );
      }

      final String reference =
          decoded['transaction_reference']?.toString() ?? '';

      if (reference.isEmpty) {
        throw Exception(
          'Le serveur n’a pas retourné de référence de transaction.',
        );
      }

      await _checkMaishaPayStatus(
        context,
        reference,
        headers,
        userId,
        valueHolder.languageCode ?? 'en',
      );
    } on TimeoutException {
      if (context.mounted) {
        if (loadingVisible) {
          Navigator.of(context, rootNavigator: true).pop();
        }

        await _showMessage(
          context,
          'Le serveur met trop de temps à répondre. '
              'Vérifiez votre connexion avant de réessayer.',
        );
      }
    } catch (error, stackTrace) {
      debugPrint('MaishaPay error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (context.mounted) {
        if (loadingVisible) {
          Navigator.of(context, rootNavigator: true).pop();
        }

        await _showMessage(
          context,
          'Erreur de paiement : ${error.toString()}',
        );
      }
    }
  }

  Future<void> _checkMaishaPayStatus(
      BuildContext context,
      String reference,
      Map<String, String> headers,
      String userId,
      String languageCode,
      ) async {
    final Uri statusUri = Uri.parse(
      '${PsConfig.ps_app_url}maishapay/status/'
          '${Uri.encodeComponent(reference)}',
    ).replace(
      queryParameters: {
        'login_user_id': userId,
        'language_symbol': languageCode,
      },
    );

    bool loadingVisible = false;

    try {
      if (!context.mounted) return;

      _showLoading(context, 'Vérification du paiement...');
      loadingVisible = true;

      for (int attempt = 0; attempt < 20; attempt++) {
        await Future.delayed(const Duration(seconds: 3));

        if (!context.mounted) return;

        final http.Response response = await http
            .get(statusUri, headers: headers)
            .timeout(const Duration(seconds: 15));

        if (!context.mounted) return;

        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception(
            'Erreur de vérification : HTTP ${response.statusCode}.',
          );
        }

        final dynamic decoded;

        try {
          decoded = jsonDecode(response.body);
        } catch (_) {
          throw Exception('Réponse de statut MaishaPay invalide.');
        }

        if (decoded is! Map<String, dynamic>) {
          throw Exception('Réponse de statut invalide.');
        }

        final String status =
            decoded['status']?.toString().toUpperCase() ?? 'PENDING';

        final bool promotionActivated =
            decoded['promotion_activated'] == true;

        if (status == 'SUCCESS' && promotionActivated) {
          if (!context.mounted) return;

          if (loadingVisible) {
            Navigator.of(context, rootNavigator: true).pop();
            loadingVisible = false;
          }

          await _showMessage(
            context,
            'Paiement confirmé ! Votre promotion est activée.',
          );
          return;
        }

        if (status == 'FAILED') {
          if (!context.mounted) return;

          if (loadingVisible) {
            Navigator.of(context, rootNavigator: true).pop();
            loadingVisible = false;
          }

          await _showMessage(
            context,
            'Le paiement a échoué. Vous pouvez réessayer.',
          );
          return;
        }
      }

      if (!context.mounted) return;

      if (loadingVisible) {
        Navigator.of(context, rootNavigator: true).pop();
        loadingVisible = false;
      }

      await _showMessage(
        context,
        'Le paiement est toujours en attente.\n\n'
            'Référence : $reference\n\n'
            'Vérifiez son statut avant de recommencer '
            'pour éviter un double paiement.',
      );
    } catch (error, stackTrace) {
      debugPrint('MaishaPay status error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (context.mounted) {
        if (loadingVisible) {
          Navigator.of(context, rootNavigator: true).pop();
        }

        await _showMessage(
          context,
          'Impossible de vérifier le paiement : $error\n\n'
              'Référence : $reference',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(
        top: PsDimens.space8,
        left: PsDimens.space16,
        right: PsDimens.space16,
      ),
      width: double.infinity,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _startMaishaPayPayment(context),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E9E3)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/payment/maishapay.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: _maishaGreen,
                        size: 30,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MaishaPay',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _maishaText,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Airtel Money · Orange Money · M-Pesa',
                        style: TextStyle(
                          fontSize: 12,
                          color: _maishaMuted,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Paiement Mobile Money sécurisé',
                        style: TextStyle(
                          fontSize: 11,
                          color: _maishaGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: _maishaGreen,
                  size: 17,
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
      color: selected ? _maishaLightGreen : Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: selected
                  ? _maishaGreen
                  : const Color(0xFFE2E9E3),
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
                    color: selected ? _maishaGreen : const Color(0xFFE5ECE6),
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
                  color: _maishaText,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 9,
                  color: _maishaMuted,
                ),
              ),
              const SizedBox(height: 9),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                size: 19,
                color: selected
                    ? _maishaGreen
                    : const Color(0xFFD3DDD5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
