import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../../core/vendor/viewobject/holder/intent_holder/product_detail_intent_holder.dart';
import '../../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../../../core/vendor/viewobject/product_relation.dart';
import '../../../../../../../core/vendor/viewobject/selected_value.dart';
import '../../../../../../config/ps_colors.dart';
import '../../../../config/route/route_paths.dart';
import '../../../../core/vendor/constant/ps_constants.dart';
import '../../../custom_ui/item/list_item/product_price_widget.dart';
import '../../../custom_ui/item/list_item/product_shop_owner_info_widget.dart';
import '../../common/bluemark_icon.dart';
import '../../common/ps_ui_widget.dart';
import '../../common/shimmer_item.dart';

class ProductVerticalListItemForFilter extends StatelessWidget {
  const ProductVerticalListItemForFilter(
      {Key? key,
      required this.product,
      this.onTap,
      this.coreTagKey,
      required this.animationController,
      required this.animation,
      this.isLoading = false})
      : super(key: key);

  final Product product;
  final Function? onTap;
  final AnimationController animationController;
  final Animation<double> animation;
  final String? coreTagKey;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    animationController.forward();
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context, listen: false);

    if (isLoading) {
      return const ShimmerItem();
    }

    // LOGIQUE SPÉCIFIQUE EMPLOI (Catégorie 30)
    if (product.catId == '30') {
      return _buildJobTableRow(context);
    }

    // AFFICHAGE STANDARD (Pour les autres catégories)
    final bool showDiscount = valueHolder.isShowDiscount! && product.isDiscountedItem;
    return AnimatedBuilder(
      animation: animationController,
      builder: (BuildContext context, Widget? child) {
        return FadeTransition(
            opacity: animation,
            child: Transform(
                transform: Matrix4.translationValues(0.0, 100 * (1.0 - animation.value), 0.0),
                child: child));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: PsDimens.space4, vertical: PsDimens.space8),
        child: GestureDetector(
          onTap: () => onDetailClick(context),
          child: Container(
            decoration: BoxDecoration(
              color: Utils.isLightMode(context) ? PsColors.text50 : PsColors.achromatic700,
              borderRadius: const BorderRadius.all(Radius.circular(PsDimens.space8)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    Container(
                      width: double.infinity,
                      height: PsDimens.space160,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(PsDimens.space4),
                        child: PsNetworkImage(
                          photoKey: '$coreTagKey${product.id}${PsConst.HERO_TAG__IMAGE}',
                          defaultPhoto: product.defaultPhoto,
                          boxfit: BoxFit.cover,
                          imageAspectRation: PsConst.Aspect_Ratio_3x,
                          onTap: () => onDetailClick(context),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(PsDimens.space8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.title ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                      CustomProductPriceWidget(product: product, tagKey: coreTagKey!),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 12, color: PsColors.text500),
                          const SizedBox(width: 4),
                          Expanded(child: Text(product.itemLocation?.name ?? '', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- COMPOSANT TABLEAU POUR LES EMPLOIS ---
  Widget _buildJobTableRow(BuildContext context) {
    // 1. Extraction des données (Organisme et Date de fin)
    String organism = 'PFCIGL'; // Valeur par défaut si non trouvée
    String deadlineDateStr = '';
    
    if (product.productRelation != null) {
      for (ProductRelation rel in product.productRelation!) {
        // Supposons que Organisme est stocké dans un champ (on cherche par valeur ou ID connu)
        if (rel.coreKeyId == 'ps-itm00002') { // Exemple d'ID pour Organisme/Type
           organism = rel.selectedValues?.first.value ?? organism;
        }
        // Recherche d'un champ qui ressemble à une date de clôture
        if (rel.selectedValues != null && rel.selectedValues!.isNotEmpty) {
           final String val = rel.selectedValues!.first.value ?? '';
           if (val.contains('.') && val.length >= 10) {
             deadlineDateStr = val; // Trouvé un format date DD.MM.YYYY
           }
        }
      }
    }

    // 2. Calcul de la couleur de validité
    Color statusColor = Colors.grey; // Par défaut : Non précisé
    if (deadlineDateStr.isNotEmpty) {
      try {
        final DateTime now = DateTime.now();
        final DateTime deadline = DateFormat('dd.MM.yyyy').parse(deadlineDateStr);
        final int daysLeft = deadline.difference(now).inDays;

        if (daysLeft < 0) {
          statusColor = Colors.red; // Expirée
        } else if (daysLeft <= 3) {
          statusColor = Colors.orange; // Moins de 3 jours
        } else {
          statusColor = Colors.green; // En cours
        }
      } catch (e) {
        statusColor = Colors.grey;
      }
    }

    return GestureDetector(
      onTap: () => onDetailClick(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: PsDimens.space16, vertical: PsDimens.space12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: PsColors.achromatic200, width: 0.5)),
          color: Utils.isLightMode(context) ? Colors.white : PsColors.achromatic800,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Colonne Fonction + Indicateur
            Expanded(
              flex: 3,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 12, height: 12, margin: const EdgeInsets.only(top: 4, right: 8), color: statusColor),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.title ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blue)),
                        if (product.id != null)
                           Text('OEM${product.id}', style: TextStyle(fontSize: 12, color: PsColors.text400)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Colonne Organisme + Lieu
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(organism, style: const TextStyle(fontSize: 13)),
                  Text(product.itemLocation?.name ?? '', style: TextStyle(fontSize: 13, color: PsColors.text500)),
                ],
              ),
            ),
            // Colonne Publiée
            Expanded(
              flex: 1,
              child: Text(
                product.addedDateStr ?? '',
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> onDetailClick(BuildContext context) async {
    if (!isLoading) {
      final ProductDetailIntentHolder holder = ProductDetailIntentHolder(
          productId: product.id,
          heroTagImage: coreTagKey! + product.id! + PsConst.HERO_TAG__IMAGE,
          heroTagTitle: coreTagKey! + product.id! + PsConst.HERO_TAG__TITLE);
      Navigator.pushNamed(context, RoutePaths.productDetail, arguments: holder);
    }
    if (onTap != null) {
      onTap!();
    }
  }
}
