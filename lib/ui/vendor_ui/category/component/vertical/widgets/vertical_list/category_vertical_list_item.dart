import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../../config/ps_colors.dart';
import '../../../../../../../config/route/route_paths.dart';
import '../../../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../../core/vendor/viewobject/category.dart';
import '../../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../../core/vendor/viewobject/holder/intent_holder/product_list_intent_holder.dart';
import '../../../../../../../core/vendor/viewobject/holder/product_parameter_holder.dart';
import '../../../../../common/ps_ui_widget.dart';
import '../../../../../common/shimmer_item.dart';

class CategoryVerticalListItem extends StatelessWidget {
  const CategoryVerticalListItem(
      {Key? key,
      required this.category,
      required this.animationController,
      required this.animation,
      this.isLoading = false})
      : super(key: key);

  final Category category;
  final AnimationController? animationController;
  final Animation<double>? animation;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final PsValueHolder psValueHolder = Provider.of<PsValueHolder>(context);
    animationController!.forward();
    return AnimatedBuilder(
        animation: animationController!,
        child: Container(
          margin: const EdgeInsets.symmetric(
              horizontal: PsDimens.space4, vertical: PsDimens.space6),
          child: isLoading
              ? const ShimmerItem()
              : InkWell(
                  onTap: () {
                    if (psValueHolder.isShowSubcategory!) {
                      goToSubCategoryList(context, category);
                    } else {
                      goToProductListByCategory(context, category);
                    }
                  },
                  child: Container(
                    // Plus de hauteur fixe ici, l'élément s'adapte à la grille
                    decoration: BoxDecoration(
                      color: Utils.isLightMode(context)
                          ? PsColors.achromatic50
                          : PsColors.achromatic700,
                      borderRadius: BorderRadius.circular(PsDimens.space12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(PsDimens.space12),
                      child: Column(
                        children: <Widget>[
                          // IMAGE (Prend tout l'espace disponible)
                          Expanded(
                            child: PsNetworkImage(
                              photoKey: '',
                              defaultPhoto: category.defaultPhoto,
                              imageAspectRation: PsConst.Aspect_Ratio_1x,
                              boxfit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                          // BANDEAU ROUGE EN BAS
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: PsDimens.space8),
                            color: PsColors.primary500, // Rouge Mercy
                            child: Text(
                              category.catName ?? '',
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge!
                                  .copyWith(
                                      color: PsColors.achromatic50,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
        ),
        builder: (BuildContext context, Widget? child) {
          return FadeTransition(
            opacity: animation!,
            child: Transform(
                transform: Matrix4.translationValues(
                    0.0, 100 * (1.0 - animation!.value), 0.0),
                child: child),
          );
        });
  }

  void goToSubCategoryList(BuildContext context, Category category) {
    Navigator.pushNamed(context, RoutePaths.subCategoryGrid,
        arguments: category);
  }

  void goToProductListByCategory(BuildContext context, Category category) {
    final ProductParameterHolder productParameterHolder =
        ProductParameterHolder().getLatestParameterHolder();
    productParameterHolder.catId = category.catId;
    Navigator.pushNamed(context, RoutePaths.filterProductList,
        arguments: ProductListIntentHolder(
          appBarTitle: category.catName,
          productParameterHolder: productParameterHolder,
        ));
  }
}
