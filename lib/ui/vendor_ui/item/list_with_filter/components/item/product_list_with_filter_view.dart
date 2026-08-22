import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/vendor/api/common/ps_status.dart';
import '../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../core/vendor/provider/product/search_product_provider.dart';
import '../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/widget_provider_dyanmic.dart';
import '../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../custom_ui/item/list_item/product_vertical_list_item.dart';
import '../../../../../custom_ui/item/list_item/product_vertical_list_item_for_filter.dart';
import '../../../../../custom_ui/item/list_with_filter/components/item/widgets/item_list_empty_box.dart';
import '../../../../common/ps_admob_native_widget.dart';
import '../../../../common/ps_ui_widget.dart';

class ProductListWithFilterView extends StatefulWidget {
  const ProductListWithFilterView({
    required this.animationController,
    required this.isGrid,
  });
  final AnimationController animationController;
  final bool isGrid;

  @override
  _ProductListWithFilterViewState createState() =>
      _ProductListWithFilterViewState();
}

class _ProductListWithFilterViewState extends State<ProductListWithFilterView> {
  final ScrollController _scrollController = ScrollController();
  late SearchProductProvider _searchProductProvider;

  @override
  void initState() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _searchProductProvider.loadNextDataList();
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _searchProductProvider = Provider.of<SearchProductProvider>(context);
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context);

    // DÉDUPLICATION PAR ID
    final List<String> ids = <String>[];
    final List<Product> filteredList = <Product>[];
    if (_searchProductProvider.hasData) {
      for (Product product in _searchProductProvider.productList.data!) {
        if (!ids.contains(product.id)) {
          filteredList.add(product);
          ids.add(product.id!);
        }
      }
    }

    final bool isLoading =
        _searchProductProvider.currentStatus == PsStatus.BLOCK_LOADING;
    final int count = isLoading
        ? valueHolder.loadingShimmerItemCount!
        : filteredList.length;

    return Expanded(
      child: Stack(
        children: <Widget>[
          if (count > 0)
            if (widget.isGrid)
              GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.only(
                    left: PsDimens.space12,
                    right: PsDimens.space12,
                    top: PsDimens.space12,
                    bottom: PsDimens.space100), // ESPACE EN BAS
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 280.0,
                    childAspectRatio: valueHolder.isShowOwnerInfo! ? 0.6 : 0.72),
                itemCount: count,
                itemBuilder: (BuildContext context, int index) {
                  return CustomProductVeticalListItem(
                    isLoading: isLoading,
                    coreTagKey: _searchProductProvider.hashCode.toString(),
                    product: isLoading ? Product() : filteredList[index],
                    animation: widget.animationController,
                    animationController: widget.animationController,
                  );
                },
              )
            else
              ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.only(
                    left: PsDimens.space12,
                    right: PsDimens.space12,
                    top: PsDimens.space12,
                    bottom: PsDimens.space100), // ESPACE EN BAS
                itemCount: count,
                itemBuilder: (BuildContext context, int index) {
                  return CustomProductVeticalListItemForFilter(
                    isLoading: isLoading,
                    coreTagKey: _searchProductProvider.hashCode.toString(),
                    product: isLoading ? Product() : filteredList[index],
                    animation: widget.animationController,
                    animationController: widget.animationController,
                  );
                },
              )
          else if (!isLoading)
            CustomItemListEmptyBox(),
          PSProgressIndicator(_searchProductProvider.currentStatus),
        ],
      ),
    );
  }
}
