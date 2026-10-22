
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../../../config/route/route_paths.dart';
import '../../../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../../../core/vendor/provider/app_info/app_info_provider.dart';
import '../../../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../../../core/vendor/provider/promotion/item_promotion_provider.dart';
import '../../../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../../../core/vendor/provider/token/token_provider.dart';
import '../../../../../../../core/vendor/provider/user/user_provider.dart';
import '../../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../../core/vendor/viewobject/holder/intent_holder/promote_payment_intent_holder.dart';
import '../../../../../../custom_ui/item/promote/component/promote/ad_how_many_day/widgets/custom_promote_item.dart';
import '../../../../../../custom_ui/item/promote/component/promote/ad_how_many_day/widgets/promote_item.dart';
import '../../../../../common/dialog/warning_dialog_view.dart';

class AdsHowManyDayWidget extends StatefulWidget {
  const AdsHowManyDayWidget({
    Key? key,
    required this.product,
    required this.tokenProvider,
  }) : super(key: key);

  final Product product;
  final TokenProvider? tokenProvider;

  @override
  State<AdsHowManyDayWidget> createState() =>
      AdsHowManyDayWidgetState();
}

class AdsHowManyDayWidgetState
    extends State<AdsHowManyDayWidget> {
  final TextEditingController getEnterDateCountController =
  TextEditingController();

  late PsValueHolder psValueHolder;
  late ItemPromotionProvider provider;
  late AppInfoProvider appInfoProvider;
  late UserProvider userProvider;

  double amountByFirstChoice = 0;
  double amountBySecondChoice = 0;
  double amountByThirdChoice = 0;
  double amountByFourthChoice = 0;

  /// Converts numeric strings safely.
  /// Supports both "100.50" and "100,50".
  double? _parseNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final String normalized =
    value.trim().replaceAll(',', '.');

    final double? result = double.tryParse(normalized);

    if (result == null || !result.isFinite) {
      return null;
    }

    return result;
  }

  /// Returns a configured promotion duration as a positive integer.
  int? _parseDays(String? value) {
    final double? parsed = _parseNumber(value);

    if (parsed == null ||
        parsed <= 0 ||
        parsed != parsed.floorToDouble()) {
      return null;
    }

    return parsed.toInt();
  }

  @override
  void dispose() {
    getEnterDateCountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    psValueHolder = Provider.of<PsValueHolder>(context);
    provider = Provider.of<ItemPromotionProvider>(
      context,
      listen: false,
    );
    userProvider = Provider.of<UserProvider>(
      context,
      listen: false,
    );

    return Consumer<AppInfoProvider>(
      builder: (
          BuildContext context,
          AppInfoProvider currentAppInfo,
          Widget? child,
          ) {
        appInfoProvider = currentAppInfo;

        if (currentAppInfo.appInfo.data == null) {
          return const SizedBox.shrink();
        }

        final double? pricePerDay =
        _parseNumber(currentAppInfo.pricePerOneDay);

        final int? firstDays =
        _parseDays(psValueHolder.promoteFirstChoiceDay);
        final int? secondDays =
        _parseDays(psValueHolder.promoteSecondChoiceDay);
        final int? thirdDays =
        _parseDays(psValueHolder.promoteThirdChoiceDay);
        final int? fourthDays =
        _parseDays(psValueHolder.promoteFourthChoiceDay);

        // Do not crash if the server returns invalid configuration.
        if (pricePerDay == null ||
            pricePerDay < 0 ||
            firstDays == null ||
            secondDays == null ||
            thirdDays == null ||
            fourthDays == null) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Configuration des forfaits invalide. '
                  'Veuillez réessayer plus tard.',
            ),
          );
        }

        amountByFirstChoice = pricePerDay * firstDays;
        amountBySecondChoice = pricePerDay * secondDays;
        amountByThirdChoice = pricePerDay * thirdDays;
        amountByFourthChoice = pricePerDay * fourthDays;

        return Container(
          margin: const EdgeInsets.only(
            left: PsDimens.space16,
            right: 16,
            bottom: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Choisir un forfait'.tr,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),

              CustomPromoteItem(
                onTap: () => _selectPackage(
                  days: firstDays,
                  amount: amountByFirstChoice,
                ),
                product: widget.product,
                day: firstDays.toString(),
                amount: amountByFirstChoice.toString(),
              ),

              CustomPromoteItem(
                onTap: () => _selectPackage(
                  days: secondDays,
                  amount: amountBySecondChoice,
                ),
                product: widget.product,
                day: secondDays.toString(),
                amount: amountBySecondChoice.toString(),
              ),

              CustomPromoteItem(
                onTap: () => _selectPackage(
                  days: thirdDays,
                  amount: amountByThirdChoice,
                ),
                product: widget.product,
                day: thirdDays.toString(),
                amount: amountByThirdChoice.toString(),
              ),

              CustomPromoteItem(
                onTap: () => _selectPackage(
                  days: fourthDays,
                  amount: amountByFourthChoice,
                ),
                product: widget.product,
                day: fourthDays.toString(),
                amount: amountByFourthChoice.toString(),
              ),

              Row(
                children: <Widget>[
                  const Expanded(
                    child: Divider(height: 1),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'or'.tr,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Divider(height: 1),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              CustomCustomPromoteItem(
                getEnterDateCountController:
                getEnterDateCountController,
                onTap: onCustomItemTap,
              ),
            ],
          ),
        );
      },
    );
  }

  /// Checks that a promotion start date and time have been selected.

  bool _hasValidStartDate() {
    final String? selectedDate = provider.selectedDate;
    final DateTime? selectedTime = provider.selectedDateTime;

    if (selectedDate == null ||
        selectedDate.trim().isEmpty ||
        selectedTime == null) {
      callPomoteDateTimeWarningDialog(context);
      return false;
    }

    return true;
  }


  /// Opens the payment screen with the selected package.
  void _selectPackage({
    required int days,
    required double amount,
  }) {
    if (!_hasValidStartDate()) {
      return;
    }

    provider.amount = amount.toString();
    provider.howManyDay = days.toString();

    Navigator.pushNamed(
      context,
      RoutePaths.paymentView,
      arguments: PromotePaymentIntentHolder(
        product: widget.product,
        date: provider.selectedDate!,
        time: provider.selectedDateTime!,
        day: days.toString(),
        amount: amount.toString(),
        appInfoProvider: appInfoProvider,
        itemPaidHistoryProvider: provider,
        userProvider: userProvider,
      ),
    );
  }

  /// Opens the payment screen for a custom number of days.
  void onCustomItemTap() {
    if (!_hasValidStartDate()) {
      return;
    }

    final int? days = _parseDays(
      getEnterDateCountController.text,
    );

    final double? pricePerDay =
    _parseNumber(appInfoProvider.pricePerOneDay);

    if (days == null) {
      _showMessage(
        'Veuillez saisir un nombre entier de jours valide.',
      );
      return;
    }

    if (pricePerDay == null || pricePerDay < 0) {
      _showMessage(
        'Le prix par jour est invalide. Réessayez plus tard.',
      );
      return;
    }

    final double amount = days * pricePerDay;

    if (!amount.isFinite) {
      _showMessage(
        'Le montant calculé est invalide.',
      );
      return;
    }

    provider.amount = amount.toString();
    provider.howManyDay = days.toString();

    Navigator.pushNamed(
      context,
      RoutePaths.paymentView,
      arguments: PromotePaymentIntentHolder(
        product: widget.product,
        date: provider.selectedDate!,
        time: provider.selectedDateTime!,
        day: days.toString(),
        amount: amount.toString(),
        appInfoProvider: appInfoProvider,
        itemPaidHistoryProvider: provider,
        userProvider: userProvider,
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void callPomoteDateTimeWarningDialog(
      BuildContext context,
      ) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return WarningDialog(
          message: 'item_promote__choose_start_date'.tr,
          onPressed: () {},
        );
      },
    );
  }
}
