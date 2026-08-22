import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../../../../../../config/route/route_paths.dart';
import '../../../../../../core/vendor/api/common/ps_status.dart';
import '../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../core/vendor/provider/product/nearest_product_provider.dart';
import '../../../../../../core/vendor/utils/ps_animation.dart';
import '../../../../../../core/vendor/viewobject/holder/intent_holder/product_list_intent_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/product_parameter_holder.dart';
import '../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../custom_ui/item/list_item/product_horizontal_list_widget.dart';
import '../../../../common/ps_admob_banner_widget.dart';
import '../../../../common/ps_list_header_widget.dart';

class NearestProductHorizontalListWidget extends StatelessWidget {
  const NearestProductHorizontalListWidget(
      {Key? key, required this.animationController})
      : super(key: key);

  final AnimationController? animationController;

  @override
  Widget build(BuildContext context) {
    final Animation<double> animation = curveAnimation(animationController!);

    return SliverToBoxAdapter(
        child: Consumer<NearestProductProvider>(builder: (BuildContext context,
            NearestProductProvider productProvider, Widget? child) {
      
      // FILTRAGE : On exclut les offres d'emploi (catId 30)
      final List<Product>? filteredList = productProvider.productList.data
          ?.where((Product product) => product.catId != '30')
          .toList();

      return AnimatedBuilder(
          animation: animationController!,
          child: ((productProvider.currentStatus == PsStatus.BLOCK_LOADING ||
                      (filteredList != null && filteredList.isNotEmpty)) &&
                  (productProvider.productNearestParameterHolder.lat != '' &&
                      productProvider.productNearestParameterHolder.lng != ''))
              ? Column(children: <Widget>[
                  PsListHeaderWidget(
                      headerName: 'dashboard_nearest_product'.tr,
                      headerDescription: '',
                      viewAllClicked: () {
                        viewAllNearestClicked(context, productProvider);
                      }),
                  CustomProductHorizontalListWidget(
                    tagKey: productProvider.hashCode.toString(),
                    productList: filteredList,
                    isLoading:
                        productProvider.currentStatus == PsStatus.BLOCK_LOADING,
                  ),
                  const PsAdMobBannerWidget(
                    admobSize: AdSize.mediumRectangle,
                  ),
                ])
              : const SizedBox(),
          builder: (BuildContext context, Widget? child) {
            return FadeTransition(
                opacity: animation,
                child: Transform(
                    transform: Matrix4.translationValues(
                        0.0, 100 * (1.0 - animation.value), 0.0),
                    child: child));
          });
    }));
  }

  void viewAllNearestClicked(
      BuildContext context, NearestProductProvider nearestProductProvider) {
    final ProductParameterHolder holder =
        ProductParameterHolder().getNearestParameterHolder();
    holder.mile = nearestProductProvider.productNearestParameterHolder.mile;
    holder.lat = nearestProductProvider.productNearestParameterHolder.lat;
    holder.lng = nearestProductProvider.productNearestParameterHolder.lng;
    Navigator.pushNamed(context, RoutePaths.filterProductList,
        arguments: ProductListIntentHolder(
            appBarTitle: 'dashboard_nearest_product'.tr,
            productParameterHolder: holder));
  }
}
