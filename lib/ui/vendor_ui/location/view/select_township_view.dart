import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/vendor/api/common/ps_status.dart';
import '../../../../core/vendor/provider/item_location_township/item_location_township_provider.dart';
import '../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../core/vendor/repository/item_location_township_repository.dart';
import '../../../../core/vendor/utils/utils.dart';
import '../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../core/vendor/viewobject/holder/request_path_holder.dart';
import '../../../custom_ui/location/component/select_township/select_township_list_data.dart';
import '../../common/ps_ui_widget.dart';

class ItemLocationTownshipView extends StatefulWidget {
  const ItemLocationTownshipView({
    Key? key,
    required this.cityId,
    required this.selectedTownship,
  }) : super(key: key);

  final String cityId;
  final String selectedTownship;

  @override
  State<ItemLocationTownshipView> createState() => _ItemLocationTownshipViewState();
}

class _ItemLocationTownshipViewState extends State<ItemLocationTownshipView> {
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ItemLocationTownshipRepository? repo1 =
        Provider.of<ItemLocationTownshipRepository>(context);
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context);
    final AppLocalization langProvider = Provider.of<AppLocalization>(context);

    return ChangeNotifierProvider<ItemLocationTownshipProvider?>(
      lazy: false,
      create: (BuildContext context) {
        final ItemLocationTownshipProvider provider = ItemLocationTownshipProvider(
            repo: repo1, psValueHolder: valueHolder);
        provider.latestLocationParameterHolder.cityId = widget.cityId;
        provider.loadDataList(
            requestBodyHolder: provider.latestLocationParameterHolder,
            requestPathHolder: RequestPathHolder(
                loginUserId: Utils.checkUserLoginId(provider.psValueHolder!),
                cityId: widget.cityId,
                languageCode: langProvider.currentLocale.languageCode));
        return provider;
      },
      child: Consumer<ItemLocationTownshipProvider>(
        builder: (BuildContext context, ItemLocationTownshipProvider provider, Widget? child) {
          return Scaffold(
            appBar: AppBar(
              // 1. Titre classique
              title: Text(
                'item_location_township__title'.tr,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: Column(
              children: [
                // 2. Barre de recherche sous l'AppBar
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Utils.isLightMode(context) ? Colors.grey[200] : Colors.grey[800],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'search__filter'.tr,
                        prefixIcon: const Icon(Icons.search),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        suffixIcon: searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  setState(() {
                                    searchController.clear();
                                    provider.latestLocationParameterHolder.keyword = '';
                                  });
                                  provider.loadDataList(reset: true);
                                },
                              )
                            : null,
                      ),
                      onChanged: (String value) {
                        setState(() {
                          provider.latestLocationParameterHolder.keyword = value;
                        });
                        provider.loadDataList(
                          reset: true,
                          requestBodyHolder: provider.latestLocationParameterHolder,
                          requestPathHolder: RequestPathHolder(
                              loginUserId: Utils.checkUserLoginId(valueHolder),
                              cityId: widget.cityId,
                              languageCode: langProvider.currentLocale.languageCode),
                        );
                      },
                    ),
                  ),
                ),
                // 3. Liste des communes
                Expanded(
                  child: Stack(children: <Widget>[
                    RefreshIndicator(
                      child: (provider.currentStatus == PsStatus.BLOCK_LOADING || provider.hasData)
                          ? CustomSelectTownshipListData(
                              selectedTownship: widget.selectedTownship)
                          : const SizedBox(),
                      onRefresh: () {
                        setState(() {
                           searchController.clear();
                           provider.latestLocationParameterHolder.keyword = '';
                        });
                        return provider.loadDataList(reset: true);
                      },
                    ),
                    PSProgressIndicator(provider.currentStatus)
                  ]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
