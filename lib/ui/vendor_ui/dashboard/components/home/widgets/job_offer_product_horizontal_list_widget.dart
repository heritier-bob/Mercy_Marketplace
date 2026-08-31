import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../../../../config/ps_colors.dart';
import '../../../../../../config/route/route_paths.dart';
import '../../../../../../core/vendor/api/common/ps_status.dart';
import '../../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../core/vendor/provider/category/category_provider.dart';
import '../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../core/vendor/provider/product/search_product_provider.dart';
import '../../../../../../core/vendor/provider/user/user_provider.dart';
import '../../../../../../core/vendor/repository/product_repository.dart';
import '../../../../../../core/vendor/utils/ps_animation.dart';
import '../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../core/vendor/viewobject/category.dart';
import '../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/intent_holder/item_entry_intent_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/intent_holder/product_detail_intent_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/intent_holder/product_list_intent_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/product_parameter_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/request_path_holder.dart';
import '../../../../../../core/vendor/viewobject/product.dart';
import '../../../../common/ps_list_header_widget.dart';
import '../../../../common/ps_ui_widget.dart';
import '../../../../common/shimmer_item.dart';

class JobOfferProductHorizontalListWidget extends StatefulWidget {
  const JobOfferProductHorizontalListWidget(
      {Key? key, required this.animationController})
      : super(key: key);

  final AnimationController? animationController;

  @override
  State<JobOfferProductHorizontalListWidget> createState() =>
      _JobOfferProductHorizontalListWidgetState();
}

class _JobOfferProductHorizontalListWidgetState
    extends State<JobOfferProductHorizontalListWidget> {
  final ProductParameterHolder jobParameterHolder =
      ProductParameterHolder().getLatestParameterHolder();
  
  // MODIFICATION : Paramètres pour récupérer les bannières dynamiques
  final ProductParameterHolder bannerParameterHolder =
      ProductParameterHolder().getLatestParameterHolder();

  static const String _kJobCategoryId = '30';
  static const String _kBannerSubCategoryId = '79'; // ID de la sous-catégorie pour les bannières
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Paramètres pour la liste complète (clic sur Voir tout ou sur une image)
    jobParameterHolder.orderBy = PsConst.FILTERING__ADDED_DATE;
    jobParameterHolder.orderType = PsConst.FILTERING__DESC;
    jobParameterHolder.catId = _kJobCategoryId;

    // Paramètres pour le carousel (récupère uniquement les images de la sous-catégorie 79)
    bannerParameterHolder.orderBy = PsConst.FILTERING__ADDED_DATE;
    bannerParameterHolder.orderType = PsConst.FILTERING__DESC;
    bannerParameterHolder.catId = _kJobCategoryId;
    bannerParameterHolder.subCatId = _kBannerSubCategoryId;
  }

  void _loadJobData(SearchProductProvider productProvider) {
    if (!mounted) return;
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context, listen: false);
    final AppLocalization langProvider = Provider.of<AppLocalization>(context, listen: false);

    productProvider.loadDataList(
      reset: true,
      requestBodyHolder: bannerParameterHolder, // MODIFICATION : On charge les bannières
      requestPathHolder: RequestPathHolder(
        loginUserId: Utils.checkUserLoginId(valueHolder),
        languageCode: langProvider.currentLocale.languageCode,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProductRepository repo = Provider.of<ProductRepository>(context);
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context);
    final Animation<double> animation = curveAnimation(widget.animationController!);

    return SliverToBoxAdapter(
      child: ChangeNotifierProvider<SearchProductProvider>(
        lazy: false,
        create: (BuildContext context) {
          final SearchProductProvider provider = SearchProductProvider(repo: repo, psValueHolder: valueHolder);
          Future<void>.delayed(Duration.zero, () => _loadJobData(provider));
          return provider;
        },
        child: Consumer<CategoryProvider>(
          builder: (BuildContext context, CategoryProvider categoryProvider, Widget? child) {
            return Consumer<UserProvider>(
              builder: (BuildContext context, UserProvider userProvider, Widget? child) {
                return Selector<SearchProductProvider, _SearchViewModel>(
                  selector: (context, provider) => _SearchViewModel(
                    status: provider.currentStatus,
                    products: provider.productList.data,
                  ),
                  builder: (context, viewModel, child) {
                    // MODIFICATION : Autorisation pour Admin (1), Recruteurs (4) et Partenaires (5)
                    final bool canPostJob = userProvider.hasData && 
                        (userProvider.user.data!.roleId == PsConst.ONE || 
                         userProvider.user.data!.roleId == '4' || 
                         userProvider.user.data!.roleId == '5');

                    final List<Product> productList = _getFilteredProducts(viewModel.products);

                    return AnimatedBuilder(
                      animation: widget.animationController!,
                      builder: (BuildContext context, Widget? child) {
                        return FadeTransition(
                          opacity: animation,
                          child: Transform(
                            transform: Matrix4.translationValues(0.0, 50 * (1.0 - animation.value), 0.0),
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        children: <Widget>[
                          _buildHeader(context, canPostJob, categoryProvider),
                          _buildContent(context, viewModel.status, productList, canPostJob, categoryProvider),
                          const SizedBox(height: PsDimens.space16),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  // --- Sous-widgets ---

  Widget _buildHeader(BuildContext context, bool canPostJob, CategoryProvider categoryProvider) {
    return Row(
      children: <Widget>[
        Expanded(
          child: PsListHeaderWidget(
            headerName: 'home__job_offers_title'.tr,
            headerDescription: '',
            viewAllClicked: () {
              Navigator.pushNamed(context, RoutePaths.filterProductList,
                  arguments: ProductListIntentHolder(
                      appBarTitle: 'home__job_offers_title'.tr,
                      productParameterHolder: jobParameterHolder));
            },
          ),
        ),
        if (canPostJob)
          Padding(
            padding: const EdgeInsets.only(right: 18.0),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.file_present, color: PsColors.info500, size: 32),
                  onPressed: () => Navigator.pushNamed(context, RoutePaths.csvImport),
                  tooltip: 'Importer via CSV',
                ),
                IconButton(
                  icon: Icon(Icons.add_circle, color: PsColors.primary500, size: 32),
                  onPressed: () => _navigateToItemEntry(categoryProvider),
                  tooltip: 'Ajouter une offre',
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, PsStatus status, List<Product> productList, bool canPostJob, CategoryProvider categoryProvider) {
    if (status == PsStatus.BLOCK_LOADING) {
      return const SizedBox(height: 220, child: ShimmerItem());
    }
    if (status == PsStatus.ERROR) {
      return _buildErrorState(context);
    }
    if (productList.isNotEmpty) {
      return Column(
        children: <Widget>[
          CarouselSlider(
            options: CarouselOptions(
              height: 220,
              enlargeCenterPage: true,
              autoPlay: productList.length > 1,
              viewportFraction: 0.9,
              autoPlayInterval: const Duration(seconds: 5),
              onPageChanged: (int index, _) => setState(() => _currentIndex = index),
            ),
            items: productList.map((Product product) => _buildSliderItem(context, product)).toList(),
          ),
          if (productList.length > 1) _buildDotsIndicator(productList),
        ],
      );
    }
    return canPostJob ? _buildAdminEmptyState(context, categoryProvider) : _buildUserEmptyState(context);
  }

  Widget _buildDotsIndicator(List<Product> productList) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: productList.asMap().entries.map((entry) {
          return Container(
            width: 8.0,
            height: 8.0,
            margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _currentIndex == entry.key ? PsColors.primary500 : PsColors.achromatic200,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSliderItem(BuildContext context, Product product) {
    final String heroTagImage = product.id! + PsConst.HERO_TAG__IMAGE;
    final String heroTagTitle = product.id! + PsConst.HERO_TAG__TITLE;

    return InkWell(
      onTap: () {
        // MODIFICATION : Redirection vers la liste complète des offres au lieu du détail de l'article
        Navigator.pushNamed(context, RoutePaths.filterProductList,
            arguments: ProductListIntentHolder(
                appBarTitle: 'home__job_offers_title'.tr,
                productParameterHolder: jobParameterHolder));
      },
      child: Semantics(
        label: '${'home__job_offers_title'.tr}: ${product.title}',
        child: Stack(
          children: <Widget>[
            Hero(
              tag: heroTagImage,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(PsDimens.space12),
                child: PsNetworkImage(
                  photoKey: '',
                  defaultPhoto: product.defaultPhoto,
                  imageAspectRation: PsConst.Aspect_Ratio_3x,
                  boxfit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final SearchProductProvider provider = Provider.of<SearchProductProvider>(context, listen: false);
    return Container(
      width: double.infinity,
      height: 120,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text('dialog__error_title'.tr),
          const SizedBox(height: PsDimens.space8),
          TextButton.icon(
            onPressed: () => _loadJobData(provider),
            icon: const Icon(Icons.refresh),
            label: Text('error_dialog__retry'.tr),
            style: TextButton.styleFrom(foregroundColor: PsColors.primary500),
          ),
        ],
      ),
    );
  }

  Widget _buildUserEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: PsDimens.space24),
      child: Column(
        children: <Widget>[
          SvgPicture.asset('assets/images/item_list_empty.svg', height: 80),
          const SizedBox(height: PsDimens.space12),
          Text(
            'condition_item_lang_key__no_data'.tr,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: PsColors.text500, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminEmptyState(BuildContext context, CategoryProvider categoryProvider) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: PsDimens.space16),
      padding: const EdgeInsets.all(PsDimens.space16),
      decoration: BoxDecoration(
        color: PsColors.primary50.withAlpha(120),
        borderRadius: BorderRadius.circular(PsDimens.space12),
        border: Border.all(color: PsColors.primary500.withAlpha(50)),
      ),
      child: Column(
        children: <Widget>[
          Text('home__job_no_data_admin'.tr, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: PsDimens.space12),
          ElevatedButton.icon(
            onPressed: () => _navigateToItemEntry(categoryProvider),
            icon: const Icon(Icons.add),
            label: Text('home__job_publish_button'.tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: PsColors.primary500,
              foregroundColor: PsColors.achromatic50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PsDimens.space8)),
            ),
          ),
        ],
      ),
    );
  }

  // --- Logique ---

  List<Product> _getFilteredProducts(List<Product>? data) {
    if (data == null) return [];
    return data
        // MODIFICATION : On s'assure que seules les bannières de la sous-catégorie 79 s'affichent dans le carousel
        .where((p) => p.subCatId == _kBannerSubCategoryId && p.id != null && p.id != '' && p.title != null && p.title != '' && p.defaultPhoto?.imgPath != null && p.defaultPhoto?.imgPath != '')
        .take(5)
        .toList();
  }

  void _navigateToItemEntry(CategoryProvider categoryProvider) {
    final Category? jobCat = categoryProvider.categoryList.data?.firstWhere((cat) => cat.catId == _kJobCategoryId, orElse: () => Category());
    Navigator.pushNamed(context, RoutePaths.itemEntry,
        arguments: ItemEntryIntentHolder(
          flag: PsConst.ADD_NEW_ITEM,
          item: Product(),
          categoryId: jobCat?.catId ?? _kJobCategoryId,
          categoryName: jobCat?.catName ?? 'home__job_offers_title'.tr,
        ));
  }
}

class _SearchViewModel {
  _SearchViewModel({required this.status, required this.products});
  final PsStatus status;
  final List<Product>? products;

  @override
  bool operator ==(Object other) => identical(this, other) || other is _SearchViewModel && status == other.status && products == other.products;
  @override
  int get hashCode => status.hashCode ^ products.hashCode;
}
