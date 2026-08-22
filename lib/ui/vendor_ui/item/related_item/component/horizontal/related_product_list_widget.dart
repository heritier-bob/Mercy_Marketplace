import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../config/route/route_paths.dart';
import '../../../../../../core/vendor/api/common/ps_status.dart';
import '../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../core/vendor/db/common/ps_data_source_manager.dart';
import '../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../core/vendor/provider/product/product_provider.dart';
import '../../../../../../core/vendor/provider/product/related_product_provider.dart';
import '../../../../../../core/vendor/repository/product_repository.dart';
import '../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/request_path_holder.dart';
import '../../../../../../core/vendor/viewobject/product.dart';
import '../../../../../custom_ui/item/list_item/product_horizontal_list_widget.dart';
import '../../../../common/ps_list_header_widget.dart';

class RelatedProductListWidget extends StatefulWidget {
  @override
  State<RelatedProductListWidget> createState() =>
      _RelatedProductListWidgetState();
}

class _RelatedProductListWidgetState extends State<RelatedProductListWidget> {
  bool isFirstTime = false;
   ProductRepository? productRepository;

  @override
  Widget build(BuildContext context) {
    final ItemDetailProvider itemDetailProvider =
        Provider.of<ItemDetailProvider>(context);
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context);
    productRepository = Provider.of<ProductRepository>(context);


    final Product currentProduct = itemDetailProvider.product;

    return SliverToBoxAdapter(
        child: itemDetailProvider.hasData
            ? ChangeNotifierProvider<RelatedProductProvider>(
              lazy: false,
               create: (BuildContext context) {
        final RelatedProductProvider provider =
            RelatedProductProvider(repo:productRepository!,psValueHolder:valueHolder );
       provider.loadRelatedProductList(
                          dataConfiguration: DataConfiguration(
                              dataSourceType: DataSourceType.SERVER_DIRECT),
                          productId: currentProduct.id,
                          categoryId: currentProduct.catId!,
                          loginUserId: Utils.checkUserLoginId(valueHolder),
                          languageCode: valueHolder.languageCode);
                          return provider;
      },
        child:Consumer<RelatedProductProvider>(
                  builder: (BuildContext context,
                      RelatedProductProvider relatedProductProvider,
                      Widget? child) {
                    
                    // FILTRAGE ET DÉDUPLICATION
                    final List<String> ids = <String>[];
                    final List<Product>? filteredList = relatedProductProvider.relatedProductList.data
                        ?.where((Product p) {
                          // Exclure le produit actuel lui-même s'il est présent
                          if (p.id == currentProduct.id) {
                            return false;
                          }
                          // Déduplication par ID
                          if (ids.contains(p.id)) {
                            return false;
                          }
                          ids.add(p.id!);
                          
                          // Filtre métier existant sur la catégorie 30
                          if (currentProduct.catId != '30') {
                            return p.catId != '30';
                          }
                          return true;
                        }).toList();

                    return (filteredList != null && filteredList.isNotEmpty)
                        ? Column(
                            children: <Widget>[
                              PsListHeaderWidget(
                                headerName:
                                    'related_product_tile__related_product'.tr,
                                headerDescription: '',
                                viewAllClicked: () {
                                  viewAllRelatedItemsClicked(context);
                                },
                              ),
                              CustomProductHorizontalListWidget(
                                tagKey:
                                    relatedProductProvider.hashCode.toString(),
                                productList: filteredList,
                                isLoading: relatedProductProvider.currentStatus ==
                                    PsStatus.BLOCK_LOADING,
                              ),
                              const SizedBox(height: PsDimens.space8,)
                            ],
                          )
                        : const SizedBox();
                  },
                ),
          ) : const SizedBox());
  }

  void viewAllRelatedItemsClicked(BuildContext context) {
    final ItemDetailProvider itemDetailProvider =
        Provider.of<ItemDetailProvider>(context, listen: false);
    Navigator.pushNamed(context, RoutePaths.relatedProductList,
        arguments: RequestPathHolder(
            categoryId: itemDetailProvider.product.catId,
            productId: itemDetailProvider.product.id));
  }
}
