import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/vendor/api/common/ps_status.dart';
import '../../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../../core/vendor/provider/subcategory/sub_category_provider.dart';
import '../../../../../../core/vendor/provider/user/user_provider.dart';
import '../../../../../../core/vendor/utils/ps_animation.dart';
import '../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../core/vendor/viewobject/sub_category.dart';
import '../../../../../custom_ui/subcategory/component/vertical/widgets/sub_category_vertical_item.dart';

class SubCategoryVerticalData extends StatelessWidget {
  const SubCategoryVerticalData({required this.animationController});
  final AnimationController animationController;

  void addAlreadySubscribedDataToTemp(
      SubCategory subCategory, SubCategoryProvider provider) {
    if (subCategory.isSubscribe != null &&
        subCategory.isSubscribe == PsConst.ONE &&
        !provider.tempList.contains(subCategory.id) &&
        provider.needToAddToTempList) {
      provider.tempList.add(subCategory.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SubCategoryProvider provider =
        Provider.of<SubCategoryProvider>(context);
    final UserProvider userProvider = Provider.of<UserProvider>(context);
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context, listen: false);
    final bool isLoading = provider.currentStatus == PsStatus.BLOCK_LOADING;

    // MODIFICATION : On filtre la liste pour exclure la sous-catégorie 79 (Bannières)
    // Elle est visible UNIQUEMENT pour l'administrateur (ID '1').
    // Les rôles 4 et 5 peuvent voir les autres sous-catégories mais pas les bannières.
    final List<SubCategory> filteredList = <SubCategory>[];
    if (!isLoading && provider.dataList.data != null) {
      final String? roleId = userProvider.user.data?.roleId;
      for (SubCategory subCat in provider.dataList.data!) {
        if (subCat.id != '79' || roleId == PsConst.ONE) {
          filteredList.add(subCat);
        }
      }
    }

    final int count = isLoading
        ? valueHolder.loadingShimmerItemCount!
        : filteredList.length;

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 100.0, childAspectRatio: 0.8),
      delegate: SliverChildBuilderDelegate(
        (BuildContext context, int index) {
          final SubCategory subCategory = isLoading ? SubCategory() : filteredList[index];
          addAlreadySubscribedDataToTemp(subCategory, provider);
          return CustomSubCategoryGridItem(
              isLoading: isLoading,
              subCategory: subCategory,
              animationController: animationController,
              animation: curveAnimation(animationController,
                  count: count, index: index));
        },
        childCount: count,
      ),
    );
  }
}
