import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../../../config/ps_colors.dart';
import '../../../../../../../../core/vendor/api/common/ps_resource.dart';
import '../../../../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../../../core/vendor/provider/app_info/app_info_provider.dart';
import '../../../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../../../core/vendor/provider/promotion/item_promotion_provider.dart';
import '../../../../../../../../core/vendor/provider/user/user_provider.dart';
import '../../../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../../../core/vendor/viewobject/holder/item_paid_history_parameter_holder.dart';
import '../../../../../../../../core/vendor/viewobject/holder/request_path_holder.dart';
import '../../../../../../../../core/vendor/viewobject/item_paid_history.dart';
import '../../../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../../common/dialog/error_dialog.dart';
import '../../../../../../common/dialog/success_dialog.dart';
import '../../../../../../../custom_ui/checkout/view/cinetpay_seamless_view.dart';
import 'demo_warning_dialog.dart';

class CinetPayButton extends StatelessWidget {
  const CinetPayButton({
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
  final String howManyDay;
  final String amount;
  final String selectedDate;
  final DateTime selectedTime;
  final ItemPromotionProvider? provider;
  final AppInfoProvider? appProvider;
  final UserProvider? userProvider;

  @override
  Widget build(BuildContext context) {
    String? chooseDay = howManyDay;
    String? startDate = selectedDate;
    DateTime? time = selectedTime;

    return Container(
      margin: const EdgeInsets.only(
          top: PsDimens.space8,
          left: PsDimens.space16,
          right: PsDimens.space16),
      width: double.infinity,
      child: InkWell(
        onTap: () async {
          final PsValueHolder psValueHolder =
              Provider.of<PsValueHolder>(context, listen: false);

          if (double.parse(amount) <= 0) {
            return;
          }

          if (psValueHolder.isDemoForPayment!) {
            await callDemoWarningDialog(context);
          }

          final String transactionId =
              'CP_${DateTime.now().millisecondsSinceEpoch}';

          final String currency =
              appProvider?.appInfo.data?.currencyShortForm ?? 'CDF';
          final String description = 'Boost Annonce Mercy #${product.id}';

          final dynamic isPaidSuccess = await Navigator.push<dynamic>(
            context,
            MaterialPageRoute<dynamic>(
              builder: (BuildContext context) => CustomCinetPaySeamlessView(
                transactionId: transactionId,
                amount: double.tryParse(amount) ?? 0.0,
                currency: currency,
                description: description,
                customerName: userProvider?.user.data?.name ?? '',
                customerEmail: userProvider?.user.data?.userEmail ?? '',
                customerPhone: userProvider?.user.data?.userPhone ?? '',
              ),
            ),
          );

          if (isPaidSuccess == true) {
            final int reultStartTimeStamp =
                Utils.getTimeStampDividedByOneThousand(time!);

            final ItemPaidHistoryParameterHolder itemPaidHistoryParameterHolder =
                ItemPaidHistoryParameterHolder(
                    itemId: product.id,
                    amount: amount,
                    howManyDay: chooseDay,
                    paymentMethod: 'CinetPay',
                    paymentMethodNounce: '',
                    startDate: startDate,
                    startTimeStamp: reultStartTimeStamp.toString(),
                    razorId: '',
                    purchasedId: '',
                    isPaystack: PsConst.ZERO,
                    inAppPurchasedProductId: '');

            final PsResource<ItemPaidHistory> paidHistoryData = await provider!
                .postData(
                    requestPathHolder: RequestPathHolder(
                        loginUserId: Utils.checkUserLoginId(psValueHolder)),
                    requestBodyHolder: itemPaidHistoryParameterHolder);

            if (paidHistoryData.data != null) {
              showDialog<dynamic>(
                  context: context,
                  builder: (BuildContext contet) {
                    return SuccessDialog(
                      message: 'item_promote__success'.tr,
                      onPressed: () {
                        Navigator.of(context).pop(true);
                        Navigator.of(context).pop(true);
                      },
                    );
                  });
            } else {
              showDialog<dynamic>(
                  context: context,
                  builder: (BuildContext context) {
                    return ErrorDialog(
                      message: paidHistoryData.message,
                    );
                  });
            }
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Row(
              children: <Widget>[
                Column(
                  children: <Widget>[
                    Container(
                      width: 62,
                      height: 62,
                      child: Image.asset(
                        'assets/images/payment/cinetpay.png',
                        fit: BoxFit.contain,
                        errorBuilder: (BuildContext context, Object error,
                                StackTrace? stackTrace) =>
                            const Icon(Icons.payment, size: 40),
                      ),
                    ),
                    const SizedBox(height: 2)
                  ],
                ),
                const SizedBox(width: PsDimens.space16),
                Text(
                  'CinetPay (Mobile Money / Carte)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Utils.isLightMode(context)
                            ? PsColors.achromatic800
                            : PsColors.achromatic50,
                      ),
                ),
              ],
            ),
            Icon(
              Icons.chevron_right,
              color: Utils.isLightMode(context)
                  ? PsColors.achromatic800
                  : PsColors.achromatic50,
            )
          ],
        ),
      ),
    );
  }
}
