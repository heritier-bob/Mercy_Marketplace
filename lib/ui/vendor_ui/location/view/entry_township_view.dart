import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../../config/ps_config.dart';

import '../../../../core/vendor/api/common/ps_status.dart';
import '../../../../core/vendor/provider/item_location_township/item_location_township_provider.dart';
import '../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../core/vendor/repository/item_location_township_repository.dart';
import '../../../../core/vendor/utils/utils.dart';
import '../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../core/vendor/viewobject/holder/request_path_holder.dart';
import '../../../custom_ui/location/component/entry_township/entry_township_list_data.dart';
import '../../../custom_ui/location/component/select_township/township_search_widget.dart';
import '../../common/base/ps_widget_with_appbar.dart';
import '../../common/ps_ui_widget.dart';

class ItemEntryFilterTownshipView extends StatefulWidget {
  const ItemEntryFilterTownshipView(
      {required this.cityId, required this.selectedTownshipName});

  final String cityId;
  final String selectedTownshipName;
  @override
  State<StatefulWidget> createState() {
    return _ItemEntryLocationTownshipViewState();
  }
}

class _ItemEntryLocationTownshipViewState
    extends State<ItemEntryFilterTownshipView> with TickerProviderStateMixin {
  AnimationController? animationController;
  Animation<double>? animation;
  PsValueHolder? valueHolder;
  late AppLocalization langProvider;
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    animationController!.dispose();
    searchController.dispose();
    animation = null;
    super.dispose();
  }

  @override
  void initState() {
    animationController =
        AnimationController(duration: PsConfig.animation_duration, vsync: this);
    animation = Tween<double>(
      begin: 0.0,
      end: 10.0,
    ).animate(animationController!);
    super.initState();
  }

  ItemLocationTownshipRepository? repo1;

  @override
  Widget build(BuildContext context) {
    langProvider = Provider.of<AppLocalization>(context);
    valueHolder = Provider.of<PsValueHolder>(context);
    Future<bool> _requestPop() {
      animationController!.reverse().then<dynamic>(
        (void data) {
          if (!mounted) {
            return Future<bool>.value(false);
          }
          Navigator.pop(context, true);
          return Future<bool>.value(true);
        },
      );
      return Future<bool>.value(false);
    }

    repo1 = Provider.of<ItemLocationTownshipRepository>(context);

    return PopScope(
      canPop: false,
    onPopInvokedWithResult: (bool didPop, Object? dynamic) async {
        if (didPop) {
          return;
        }
        _requestPop();
      },
      child: PsWidgetWithAppBar<ItemLocationTownshipProvider>(
          appBarTitle: 'item_entry__location_township'.tr,
          initProvider: () {
            return ItemLocationTownshipProvider(
                repo: repo1, psValueHolder: valueHolder);
          },
          onProviderReady: (ItemLocationTownshipProvider provider) {
            provider.latestLocationParameterHolder.cityId = widget.cityId;
            provider.latestLocationParameterHolder.keyword = '';
            provider.loadDataList(
                requestBodyHolder: provider.latestLocationParameterHolder,
                requestPathHolder: RequestPathHolder(
                    loginUserId:
                        Utils.checkUserLoginId(provider.psValueHolder!),
                    cityId: widget.cityId,
                    languageCode: langProvider.currentLocale.languageCode));
          },
          builder: (BuildContext context, ItemLocationTownshipProvider provider,
              Widget? child) {
            return Column(
              children: <Widget>[
                // Barre de recherche pour les communes
                CustomTownshipSearchWidget(searchController: searchController),
                Expanded(
                  child: Stack(children: <Widget>[
                    RefreshIndicator(
                      child: provider.currentStatus == PsStatus.BLOCK_LOADING ||
                              provider.hasData
                          ? CustomEntryTownshipListData(
                              animationController: animationController!,
                              selectedTownshipName: widget.selectedTownshipName)
                          : const SizedBox(),
                      onRefresh: () {
                        searchController.clear();
                        provider.latestLocationParameterHolder.keyword = '';
                        return provider.loadDataList(reset: true);
                      },
                    ),
                    PSProgressIndicator(provider.currentStatus)
                  ]),
                ),
              ],
            );
          }),
    );
  }
}
