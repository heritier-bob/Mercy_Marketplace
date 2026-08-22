import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../../config/ps_config.dart';

import '../../../../core/vendor/api/common/ps_status.dart';
import '../../../../core/vendor/provider/item_location/item_location_provider.dart';
import '../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../core/vendor/repository/item_location_repository.dart';
import '../../../../core/vendor/utils/utils.dart';
import '../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../core/vendor/viewobject/holder/request_path_holder.dart';
import '../../../custom_ui/location/component/filter_city/filter_city_list_data.dart';
import '../../common/ps_ui_widget.dart';

class FilterCityView extends StatefulWidget {
  const FilterCityView({required this.selectedCityName});
  final String selectedCityName;
  @override
  State<StatefulWidget> createState() {
    return _FilterCityViewState();
  }
}

class _FilterCityViewState extends State<FilterCityView>
    with TickerProviderStateMixin {
  AnimationController? animationController;
  PsValueHolder? valueHolder;
  late AppLocalization langProvider;
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    animationController!.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    animationController =
        AnimationController(duration: PsConfig.animation_duration, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    langProvider = Provider.of<AppLocalization>(context);
    valueHolder = Provider.of<PsValueHolder>(context);
    final ItemLocationRepository repo1 = Provider.of<ItemLocationRepository>(context);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: searchController,
          autofocus: true,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Utils.isLightMode(context) ? Colors.black : Colors.white
          ),
          decoration: InputDecoration(
            hintText: 'search__filter'.tr,
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                searchController.clear();
                final ItemLocationProvider provider = Provider.of<ItemLocationProvider>(context, listen: false);
                provider.latestLocationParameterHolder.keyword = '';
                provider.loadDataList(reset: true);
              },
            ),
          ),
          onChanged: (String value) {
            final ItemLocationProvider provider = Provider.of<ItemLocationProvider>(context, listen: false);
            provider.latestLocationParameterHolder.keyword = value;
            provider.loadDataList(
              reset: true,
              requestBodyHolder: provider.latestLocationParameterHolder,
              requestPathHolder: RequestPathHolder(
                  loginUserId: Utils.checkUserLoginId(valueHolder!),
                  languageCode: langProvider.currentLocale.languageCode),
            );
          },
        ),
      ),
      body: ChangeNotifierProvider<ItemLocationProvider?>(
        lazy: false,
        create: (BuildContext context) {
          final ItemLocationProvider provider = ItemLocationProvider(
              repo: repo1, psValueHolder: valueHolder);
          provider.loadDataList(
              requestBodyHolder: provider.latestLocationParameterHolder,
              requestPathHolder: RequestPathHolder(
                  loginUserId: Utils.checkUserLoginId(valueHolder!),
                  languageCode: langProvider.currentLocale.languageCode));
          return provider;
        },
        child: Consumer<ItemLocationProvider>(
          builder: (BuildContext context, ItemLocationProvider provider, Widget? child) {
            return Stack(children: <Widget>[
              RefreshIndicator(
                child: (provider.currentStatus == PsStatus.BLOCK_LOADING ||
                        provider.hasData)
                    ? CustomFilterCityListData(
                        animationController: animationController!,
                        selectedCityName: widget.selectedCityName,
                      )
                    : const SizedBox(),
                onRefresh: () {
                  return provider.loadDataList(reset: true);
                },
              ),
              PSProgressIndicator(provider.currentStatus)
            ]);
          },
        ),
      ),
    );
  }
}