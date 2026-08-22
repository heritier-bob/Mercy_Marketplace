import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../../../config/ps_colors.dart';
import '../../../../../../config/ps_config.dart';
import '../../../../../../core/vendor/provider/category/category_provider.dart';
import '../../../../../../core/vendor/viewobject/holder/widget_provider_dyanmic.dart';

import '../../../../../config/route/route_paths.dart';
import '../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../core/vendor/provider/product/search_product_provider.dart';
import '../../../../../core/vendor/utils/utils.dart';
import '../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../core/vendor/viewobject/holder/product_parameter_holder.dart';
import '../../../../../core/vendor/viewobject/holder/request_path_holder.dart';
import '../../../common/ps_textfield_widget_with_icon.dart';
import '../../../common/ps_ui_widget.dart';
import '../../../common/search_bar_view.dart';
import '../../../../custom_ui/item/list_with_filter/components/item/widgets/filter_nav_items.dart';
import '../../../sort_widget/ps_dynamic_provider.dart';
import '../../../sort_widget/ps_dynamic_widget.dart';

class ProductListWithFilterContainerView extends StatefulWidget {
  const ProductListWithFilterContainerView({
    required this.productParameterHolder,
    required this.appBarTitle,
  });
  final ProductParameterHolder productParameterHolder;
  final String? appBarTitle;

  @override
  _ProductListWithFilterContainerViewState createState() =>
      _ProductListWithFilterContainerViewState();
}

class _ProductListWithFilterContainerViewState
    extends State<ProductListWithFilterContainerView>
    with TickerProviderStateMixin {
  _ProductListWithFilterContainerViewState();

  AnimationController? animationController;
  late TextEditingController searchTextController = TextEditingController();
  late SearchBarView searchBar;
  PsValueHolder? valueHolder;
  late SearchProductProvider _searchProductProvider;

  late AppLocalization langProvider;
  late WidgetProviderDynamic widgetProviderDynamic;
  String? appBarName ;
  bool isGrid = false; // Par défaut en liste pour les jobs

  @override
  void initState() {
    animationController =
        AnimationController(duration: PsConfig.animation_duration, vsync: this);

    super.initState();
    appBarName = widget.appBarTitle;
    if (widget.productParameterHolder.catId == '30') {
      isGrid = false;
    }
    searchBar = SearchBarView(
        inBar: true,
        controller: searchTextController,
        buildDefaultAppBar: buildAppBar,
        setState: setState,
        onSubmitted: onSubmitted,
        onCleared: () {
          print('cleared');
        },
        closeOnSubmit: false,
        onClosed: () {
          widget.productParameterHolder.searchTerm = '';
          _searchProductProvider.loadDataList(reset: true);
        });
  }

  @override
  void dispose() {
    animationController!.dispose();
    super.dispose();
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarIconBrightness: Utils.getBrightnessForAppBar(context),
      ),
      backgroundColor: Utils.isLightMode(context) ? PsColors.achromatic50 : PsColors.achromatic800,
      iconTheme: Theme.of(context).iconTheme,
      title: Text(
        (widget.appBarTitle =='home__job_offers_title'.tr ||
        widget.appBarTitle =='home__drawer_menu_discount_item'.tr || widget.appBarTitle =='home__drawer_menu_feature_item'.tr ||
        widget.appBarTitle =='home__drawer_menu_popular_item'.tr || widget.appBarTitle =='dashboard_nearest_product'.tr || 
        widget.appBarTitle =='dashboard_nearest_product'.tr ||widget.appBarTitle =='dashboard_recent_product'.tr )?
         widget.appBarTitle ?? '': appBarName ?? '',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold)
              .copyWith(color: Utils.isLightMode(context) ? PsColors.achromatic900 : PsColors.achromatic50)),
      actions: <Widget>[
        if (widget.productParameterHolder.catId != '30') // Pas de switch grid/list pour les jobs
        if (isGrid)
          IconButton(
            padding: const EdgeInsets.only(right: PsDimens.space16),
            icon: const Icon(Icons.grid_view, size: 20),
            onPressed: () async {
              setState(() {
                isGrid = false;
              });
            },
          )
        else
          IconButton(
            padding: const EdgeInsets.only(right: PsDimens.space16),
            icon: const Icon(Icons.list, size: 28),
            onPressed: () async {
              setState(() {
                isGrid = true;
              });
            },
          ),
      ],
      elevation: 0,
    );
  }

  void onSubmitted(String value) {
    if (!_searchProductProvider.needReset) {
      _searchProductProvider.needReset = true;
    }
    widget.productParameterHolder.searchTerm = value;
    _searchProductProvider.loadDataList(reset: true);
  }

  Future<bool> _requestPop() {
    animationController!.reverse().then<dynamic>(
      (void data) {
        if (!mounted) {
          return Future<bool>.value(false);
        }
        Navigator.pop(context, false);
        return Future<bool>.value(true);
      },
    );
    return Future<bool>.value(false);
  }

  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    valueHolder = Provider.of<PsValueHolder>(context);
    langProvider = Provider.of<AppLocalization>(context);
    widgetProviderDynamic =
        Utils.psWidgetToProvider(PsConfig.productListWithFilterWidgetList);
    
    animationController!.forward();
    
    final bool isJob = widget.productParameterHolder.catId == '30';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? dynamic) async {
        if (didPop) {
          return;
        }
        _requestPop();
      },
      child: MultiProvider(
        providers: psDynamicProvider(context, (Function f) {},
            categoryProvider: (CategoryProvider pro) {},
            mounted: mounted,
            providerList: widgetProviderDynamic.providerList!,
            searchProductProvider: (SearchProductProvider pro) {
          _searchProductProvider = pro;
        }, productParameterHolder: widget.productParameterHolder),
        child: Consumer<SearchProductProvider>(
          builder: (BuildContext context, SearchProductProvider pro, Widget? child){
            return Scaffold(
              appBar: buildAppBar(context),
              body: Column(
                children: <Widget>[
                  if (isJob)
                    Expanded(
                      child: CustomScrollView(
                        controller: scrollController,
                        slivers: <Widget>[
                          SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                // Section AVIS AUX CANDIDATS
                                Container(
                                  margin: const EdgeInsets.symmetric(horizontal: PsDimens.space16, vertical: PsDimens.space8),
                                  decoration: BoxDecoration(
                                    border: Border(left: BorderSide(color: PsColors.warning500, width: 8)),
                                    color: Utils.isLightMode(context) ? PsColors.achromatic50 : PsColors.achromatic700,
                                  ),
                                  padding: const EdgeInsets.all(PsDimens.space12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text('job_offer__warning_title'.tr, 
                                        style: Theme.of(context).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(
                                        'job_offer__warning_message'.tr,
                                        style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                // Filtres (All, Category, Filter, Map) déplacés ici
                                CustomFilterNavItems(
                                  onSubCategorySelected: (String? str) {
                                    setState(() {
                                      appBarName = str;
                                    });
                                  },
                                ),
                                // Section RECHERCHE
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: PsDimens.space16, vertical: PsDimens.space8),
                                  child: Text('job_offer__search_title'.tr, 
                                    style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold)),
                                ),
                                Container(
                                  margin: const EdgeInsets.symmetric(horizontal: PsDimens.space16),
                                  child: Column(
                                    children: <Widget>[
                                      TextField(
                                        controller: searchTextController,
                                        decoration: InputDecoration(
                                          hintText: 'job_offer__search_hint'.tr,
                                          border: const OutlineInputBorder(),
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                          prefixIcon: const Icon(Icons.search),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: ElevatedButton(
                                          onPressed: () => onSubmitted(searchTextController.text),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Theme.of(context).primaryColor,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                          ),
                                          child: Text('home_search__search'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Section LEGENDE
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: PsDimens.space16),
                                  child: Wrap(
                                    spacing: 12,
                                    runSpacing: 8,
                                    children: <Widget>[
                                      _buildLegendItem(context, Colors.green, 'job_offer__status_in_progress'.tr),
                                      _buildLegendItem(context, Colors.orange, 'job_offer__status_soon_expire'.tr),
                                      _buildLegendItem(context, Colors.red, 'job_offer__status_expired'.tr),
                                      _buildLegendItem(context, Colors.grey, 'job_offer__status_unknown'.tr),
                                    ],
                                  ),
                                ),
                                const Divider(height: 32, thickness: 1),
                                // Header Tableau (Mieux organisé)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: PsDimens.space16, vertical: 8),
                                  color: Utils.isLightMode(context) ? PsColors.achromatic100 : PsColors.achromatic900,
                                  child: Row(
                                    children: <Widget>[
                                      Expanded(flex: 3, child: Text('job_offer__header_function'.tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: PsColors.text600))),
                                      Expanded(flex: 2, child: Text('job_offer__header_organization_location'.tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: PsColors.text600))),
                                      Expanded(flex: 1, child: Text('job_offer__header_published'.tr, textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: PsColors.text600))),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PsDynamicWidget(
                            onSubCategorySelected: (String? str){ appBarName = str; },
                            animationController: animationController!,
                            scrollController: scrollController,
                            // On exclut filter_nav_items car il est ajouté manuellement plus haut
                            widgetList: widgetProviderDynamic.widgetList!.where((w) => w != 'filter_nav_items').toList(),
                            isGrid: isGrid,
                            useSliver: true,
                          ),
                        ],
                      ),
                    )
                  else
                    // Vue standard pour les autres catégories
                    Expanded(
                      child: Column(
                        children: [
                          PsTextFieldWidgetWithIcon(
                            hintText: 'home_search__search'.tr,
                            textEditingController: searchTextController,
                            clickSearchButton: () { onSubmitted(searchTextController.text); },
                            clickEnterFunction: () { onSubmitted(searchTextController.text); },
                          ),
                          Expanded(
                            child: RefreshIndicator(
                              onRefresh: () {
                                return _searchProductProvider.loadDataList(
                                  reset: true,
                                  requestBodyHolder: _searchProductProvider.productParameterHolder,
                                );
                              },
                              child: Stack(
                                children: <Widget>[
                                  Container(
                                    margin: const EdgeInsets.only(bottom: PsDimens.space80),
                                    child: PsDynamicWidget(
                                      onSubCategorySelected: (String? str){ appBarName = str; },
                                      animationController: animationController!,
                                      scrollController: scrollController,
                                      widgetList: widgetProviderDynamic.widgetList,
                                      isGrid: isGrid,
                                    ),
                                  ),
                                  PSProgressIndicator(pro.currentStatus),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(width: 16, height: 12, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
