import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../../core/vendor/viewobject/product.dart';
import '../../../../core/vendor/constant/ps_constants.dart';
import '../../../custom_ui/item/list_item/product_horizontal_list_item.dart';

class ProductHorizontalListWidget extends StatelessWidget {
  const ProductHorizontalListWidget(
      {required this.tagKey,
      required this.productList,
      required this.isLoading,
      this.height});
  final List<Product>? productList;
  final String tagKey;
  final bool isLoading;
  final double? height;
  @override
  Widget build(BuildContext context) {
    final PsValueHolder valueHolder =
        Provider.of<PsValueHolder>(context, listen: false);

    // FILTRAGE STRICT : On retire les produits vides, les bannières (79) et les offres d'emploi (30)
    final List<Product> filteredList = <Product>[];
    if (!isLoading && productList != null) {
      for (Product product in productList!) {
        // On autorise les produits avec un ID OU les publicités Google
        if ((product.id != null && product.id != '') || product.adType == PsConst.GOOGLE_AD_TYPE) {
          final String catId = product.catId?.toString() ?? '';
          final String subCatId = product.subCatId?.toString() ?? '';
          
          // On EXCLUT la sous-catégorie 79 (Bannières) et la catégorie 30 (Emplois) des listes horizontales standard
          if (subCatId != '79' && catId != '30') {
            filteredList.add(product);
          }
        }
      }
    }

    final int count = isLoading
        ? valueHolder.loadingShimmerItemCount!
        : filteredList.length;

    return Container(
        height: height ??
            (valueHolder.isShowOwnerInfo!
                ? PsDimens.space280
                : PsDimens.space220),
        margin: const EdgeInsets.only(left: PsDimens.space14),
        width: MediaQuery.of(context).size.width,
        child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: count,
            itemBuilder: (BuildContext context, int index) {
              if (!isLoading &&
                  filteredList[index].adType == PsConst.GOOGLE_AD_TYPE) {
                return const SizedBox();
              }
              return CustomProductHorizontalListItem(
                tagKey: tagKey,
                product: isLoading ? Product() : filteredList[index],
                isLoading: isLoading,
              );
            }));
  }
}
