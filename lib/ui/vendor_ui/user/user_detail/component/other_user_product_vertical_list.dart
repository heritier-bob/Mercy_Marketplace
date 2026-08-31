import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/vendor/api/common/ps_status.dart';
import '../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../core/vendor/provider/product/added_item_provider.dart';
import '../../../../../core/vendor/utils/ps_animation.dart';
import '../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../core/vendor/viewobject/product.dart';
import '../../../../custom_ui/item/list_item/product_vertical_list_item.dart';

class OtherUserProductList extends StatelessWidget {
  const OtherUserProductList({required this.animationController});
  final AnimationController animationController;
  @override
  Widget build(BuildContext context) {
    final PsValueHolder valueHolder =
        Provider.of<PsValueHolder>(context, listen: false);
    final AddedItemProvider addedItemProvider =
        Provider.of<AddedItemProvider>(context);
    
    // FILTRAGE STRICT : On retire les produits vides, les bannières (79) et les offres d'emploi (30)
    final List<Product> filteredList = <Product>[];
    if (addedItemProvider.hasData) {
      for (Product product in addedItemProvider.itemList.data!) {
        // MODIFICATION : 
        // 1. On autorise les produits avec un ID OU les publicités Google
        // 2. On EXCLUT la sous-catégorie 79 (Bannières) et la catégorie 30 (Emplois) des profils
        if ((product.id != null && product.id != '') || product.adType == PsConst.GOOGLE_AD_TYPE) {
          final String catId = product.catId?.toString() ?? '';
          final String subCatId = product.subCatId?.toString() ?? '';
          
          if (subCatId != '79' && catId != '30') {
            filteredList.add(product);
          }
        }
      }
    }

    final bool isLoading =
        addedItemProvider.currentStatus == PsStatus.BLOCK_LOADING ||
            (addedItemProvider.currentStatus == PsStatus.PROGRESS_LOADING &&
                !addedItemProvider.hasData);
    final int count = isLoading
        ? valueHolder.loadingShimmerItemCount!
        : filteredList.length;
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 280.0,
          childAspectRatio: valueHolder.isShowOwnerInfo! ? 0.6 : 0.72),
      delegate: SliverChildBuilderDelegate(
        (BuildContext context, int index) {
          return CustomProductVeticalListItem(
            isLoading: isLoading,
            coreTagKey: addedItemProvider.hashCode.toString(),
            product:
                isLoading ? Product() : filteredList[index],
            animation:
                curveAnimation(animationController, index: index, count: count),
            animationController: animationController,
          );
        },
        childCount: count,
      ),
    );
  }
}
