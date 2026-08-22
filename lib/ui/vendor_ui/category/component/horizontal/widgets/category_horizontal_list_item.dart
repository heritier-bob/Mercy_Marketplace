import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../../config/ps_colors.dart';

import '../../../../../../config/route/route_paths.dart';
import '../../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../core/vendor/viewobject/category.dart';
import '../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/intent_holder/product_list_intent_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/product_parameter_holder.dart';
import '../../../../common/ps_ui_widget.dart';
import '../../../../common/shimmer_item.dart';

class CategoryHorizontalListItem extends StatelessWidget {
  const CategoryHorizontalListItem({
    Key? key,
    required this.category,
    this.isLoading = false,
  }) : super(key: key);

  final Category category;
  final bool isLoading;

  void goToSubCategoryList(BuildContext context) {
    Navigator.pushNamed(context, RoutePaths.subCategoryGrid,
        arguments: category);
  }

  void goToProductListByCategory(BuildContext context) {
    FocusScope.of(context).requestFocus(FocusNode());
    final ProductParameterHolder productParameterHolder =
        ProductParameterHolder().getLatestParameterHolder();
    productParameterHolder.catId = category.catId;
    Navigator.pushNamed(context, RoutePaths.filterProductList,
        arguments: ProductListIntentHolder(
          appBarTitle: category.catName,
          productParameterHolder: productParameterHolder,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final PsValueHolder psValueHolder = Provider.of<PsValueHolder>(context);
    return Container(
        margin: const EdgeInsets.symmetric(
            horizontal: PsDimens.space10, vertical: PsDimens.space4),
        child: Container(
          width: 150.0, // Largeur agrandie pour les noms
          child: isLoading
              ? const ShimmerItem()
              : InkWell(
                  onTap: () {
                    if (psValueHolder.isShowSubcategory!) {
                      goToSubCategoryList(context);
                    } else {
                      goToProductListByCategory(context);
                    }
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      // Cercle de l'icône agrandi
                      ClipRRect(
                        borderRadius: BorderRadius.circular(45.0),
                        child: Container(
                          width: 85.0,
                          height: 85.0,
                          color: Colors.white,
                          padding: const EdgeInsets.all(PsDimens.space12),
                          child: PsNetworkIcon(
                            imageAspectRation: PsConst.Aspect_Ratio_1x,
                            photoKey: '',
                            defaultIcon: category.defaultIcon,
                            boxfit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: PsDimens.space8,
                      ),
                      // Nom de la catégorie (sur 2 lignes avec une police lisible)
                      SizedBox(
                        height: 45, // Augmenté pour accommoder la police plus grande
                        child: Text(
                          category.catName ?? '',
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2, 
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge!
                              .copyWith(
                                  color: Utils.isLightMode(context)
                                      ? PsColors.text800 
                                      : PsColors.text50,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15), // Taille de police augmentée
                        ),
                      ),
                    ],
                  ),
                ),
        ));
  }
}
