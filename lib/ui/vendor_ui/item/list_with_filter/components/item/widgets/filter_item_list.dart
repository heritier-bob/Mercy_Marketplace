import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../../core/vendor/api/common/ps_status.dart';
import '../../../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../../core/vendor/provider/product/search_product_provider.dart';
import '../../../../../../../core/vendor/utils/ps_animation.dart';
import '../../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../../custom_ui/item/list_item/product_vertical_list_item.dart';
import '../../../../../../custom_ui/item/list_item/product_vertical_list_item_for_filter.dart';
import '../../../../../../custom_ui/item/list_with_filter/components/item/widgets/item_list_empty_box.dart';
import '../../../../../common/ps_admob_native_widget.dart';

class ItemListView extends StatefulWidget {
  const ItemListView({
      Key? key, required this.animationController,
      required this.isGrid,
      required this.scrollController })
      : super(key: key);
  final AnimationController animationController;
  final bool isGrid;
  final ScrollController scrollController;

  @override
  State<ItemListView> createState() => _ItemListViewState();
}

class _ItemListViewState extends State<ItemListView>
    with SingleTickerProviderStateMixin {
  late SearchProductProvider _provider;
  PsValueHolder? valueHolder;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(() {
      if (widget.scrollController.position.pixels ==
          widget.scrollController.position.maxScrollExtent) {
        _provider.loadNextDataList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _provider = Provider.of<SearchProductProvider>(context);
    valueHolder = Provider.of<PsValueHolder>(context, listen: false);
    final bool isLoading = _provider.currentStatus == PsStatus.BLOCK_LOADING;
    
    // FILTRAGE STRICT : On exclut la catégorie 30 (Offres d'emploi) et la sous-catégorie 79 (Bannières)
    final List<Product> filteredList = <Product>[];
    if (_provider.hasData) {
      for (Product product in _provider.productList.data!) {
         // MODIFICATION : On autorise les produits avec un ID OU les publicités Google
         if ((product.id != null && product.id != '') || product.adType == PsConst.GOOGLE_AD_TYPE) {
            final String catId = product.catId?.toString() ?? '';
            final String subCatId = product.subCatId?.toString() ?? '';
            
            // 1. NE JAMAIS afficher la sous-catégorie 79 (Bannières) dans les listes de recherche
            if (subCatId == '79') {
                continue;
            }

            // 2. On n'affiche les offres d'emploi (Cat 30) QUE si on a explicitement choisi cette catégorie
            if (_provider.productParameterHolder.catId?.toString() != '30') {
                if (catId != '30') {
                  filteredList.add(product);
                }
            } else {
                filteredList.add(product);
            }
         }
      }
    }

    final int count = isLoading
        ? (valueHolder?.loadingShimmerItemCount ?? 0)
        : filteredList.length;

    if (count > 0
        || _provider.currentStatus == PsStatus.PROGRESS_LOADING 
        || _provider.currentStatus == PsStatus.NOACTION
        || _provider.currentStatus == PsStatus.BLOCK_LOADING
        || _provider.currentStatus == PsStatus.LOCAL_DB_UPDATE) {
      if (!widget.isGrid) {
        return SliverPadding(
          padding: const EdgeInsets.only(
              left: PsDimens.space12,
              right: PsDimens.space12,
              bottom: PsDimens.space100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                if (!isLoading &&
                    filteredList[index].adType ==
                        PsConst.GOOGLE_AD_TYPE) {
                  return const PsAdMobNativeWidget();
                } else {
                  return 
                  CustomProductVeticalListItemForFilter(
                    isLoading: isLoading,
                    coreTagKey: _provider.hashCode.toString(),
                    product: isLoading
                        ? Product()
                        : filteredList[index],
                    animation: curveAnimation(widget.animationController,
                        index: index, count: count),
                    animationController: widget.animationController,
                  );
                }
              },
              childCount: count,
            ),  
          ),
        );
      } else {
        return SliverPadding(
          padding: const EdgeInsets.only(
              left: PsDimens.space12,
              right: PsDimens.space12,
              bottom: PsDimens.space100),
          sliver:  SliverGrid(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 320.0,
                childAspectRatio: (valueHolder?.isShowOwnerInfo ?? false) ? 0.54 : 0.60),
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                if (!isLoading &&
                    filteredList[index].adType ==
                        PsConst.GOOGLE_AD_TYPE) {
                  return const PsAdMobNativeWidget();
                } else {
                  return
                   CustomProductVeticalListItem(
                    isLoading: isLoading,
                    coreTagKey: _provider.hashCode.toString(),
                    product: isLoading
                        ? Product()
                        : filteredList[index],
                    animation: curveAnimation(widget.animationController,
                        index: index, count: count),
                    animationController: widget.animationController,
                  );
                }
              },
              childCount: count,
            ),
          ),
        );
      }
    } else
      return SliverToBoxAdapter(child: CustomItemListEmptyBox());
  }
}
