import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../../../../config/ps_colors.dart';
import '../../../../../../../../config/ps_config.dart';
import '../../../../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../../../core/vendor/provider/product/product_provider.dart';
import '../../../../../../../../core/vendor/utils/ps_progress_dialog.dart';
import '../../../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../../../../core/vendor/viewobject/user_relation.dart';
import '../../../../../../common/ps_button_widget.dart';

class WhatsAppWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ItemDetailProvider provider =
        Provider.of<ItemDetailProvider>(context);

    final Product product = provider.product;
    const String userWhatsapp = 'ps-usr00012';
    final int index = product.user!.userRelation!.indexWhere(
        (UserRelation element) => element.coreKeyId == userWhatsapp);

    return Flexible(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: PSButtonWithIconWidget(
          colorData: (product.vendorUser!.isVendorUser &&
                  product.vendorUser?.expiredStatus == PsConst.EXPIRED_NOTI)
              ? PsColors.achromatic100
              : Theme.of(context).primaryColor,
          hasShadow: false,
          icon: Remix.whatsapp_line,
          textColor: Utils.isLightMode(context)
              ? PsColors.achromatic50
              : PsColors.text800,
          iconColor: Utils.isLightMode(context)
              ? PsColors.achromatic50
              : PsColors.text800,
          titleText: 'product_detail__whatsapp'.tr,
          onPressed: () async {
            if (product.vendorUser!.isVendorUser &&
                product.vendorUser?.expiredStatus == PsConst.EXPIRED_NOTI) {
              return;
            }

            final String? whatsappPhone = product.user!.userRelation
                ?.elementAt(index)
                .selectedValues?[0]
                .value;

            if (whatsappPhone == null || whatsappPhone.isEmpty) {
              return;
            }

            // MODIFICATION : Récupération de l'image avant de lancer WhatsApp
            await PsProgressDialog.showDialog(context);

            try {
              final String imageUrl =
                  PsConfig.ps_app_image_url + (product.defaultPhoto?.imgPath ?? '');
              
              if (product.defaultPhoto?.imgPath != null && product.defaultPhoto!.imgPath!.isNotEmpty) {
                final http.Response response =
                    await http.get(Uri.parse(imageUrl));
                final Directory temp = await getTemporaryDirectory();
                final String fileName = 'product_${product.id}.png';
                final File imageFile = File('${temp.path}/$fileName');
                await imageFile.writeAsBytes(response.bodyBytes);

                await PsProgressDialog.dismissDialog();

                final String message = 'product_detail__whatsapp_message'
                    .tr
                    .replaceFirst('%s', product.title!)
                    .replaceFirst('%s', product.dynamicLink ?? '');

                // Utilisation de SharePlus pour envoyer l'image et le texte. 
                final Size size = MediaQuery.of(context).size;
                await SharePlus.instance.share(
                  ShareParams(
                    files: <XFile>[XFile(imageFile.path)],
                    text: message,
                    sharePositionOrigin:
                        Rect.fromLTWH(0, 0, size.width, size.height / 2),
                  ),
                );
              } else {
                throw Exception('No image path');
              }
            } catch (e) {
              await PsProgressDialog.dismissDialog();
              // En cas d'erreur ou d'absence d'image, on tente l'ouverture directe via URL scheme
              final String message = 'product_detail__whatsapp_message'
                  .tr
                  .replaceFirst('%s', product.title!)
                  .replaceFirst('%s', product.dynamicLink ?? '');
              final String url =
                  'whatsapp://send?phone=$whatsappPhone&text=${Uri.encodeComponent(message)}';
              
              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(Uri.parse(url));
              } else {
                // Fallback vers le store si WhatsApp n'est pas installé
                const String whatsappDownloadUrl =
                    'https://play.google.com/store/apps/details?id=com.whatsapp';
                const String whatsappDownloadUrlIos =
                    'https://apps.apple.com/us/app/whatsapp-messenger/id310633997';
                if (Platform.isIOS) {
                  await launchUrl(Uri.parse(whatsappDownloadUrlIos));
                } else {
                  await launchUrl(Uri.parse(whatsappDownloadUrl));
                }
              }
            }
          },
        ),
      ),
    );
  }
}
