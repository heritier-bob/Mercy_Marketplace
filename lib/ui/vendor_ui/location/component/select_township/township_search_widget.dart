import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../core/vendor/provider/item_location_township/item_location_township_provider.dart';
import '../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../core/vendor/viewobject/holder/request_path_holder.dart';
import '../../../common/ps_textfield_widget_with_icon.dart';

class TownshipSearchWidget extends StatelessWidget {
  const TownshipSearchWidget({required this.searchController});
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    final ItemLocationTownshipProvider provider =
        Provider.of<ItemLocationTownshipProvider>(context);
    final AppLocalization langProvider = Provider.of<AppLocalization>(context);

    void _onSearch() {
      provider.latestLocationParameterHolder.keyword = searchController.text;
      provider.loadDataList(
        reset: true,
        requestBodyHolder: provider.latestLocationParameterHolder,
        requestPathHolder: RequestPathHolder(
            loginUserId: Utils.checkUserLoginId(provider.psValueHolder!),
            cityId: provider.latestLocationParameterHolder.cityId, // Garde la ville sélectionnée
            languageCode: langProvider.currentLocale.languageCode),
      );
    }

    return PsTextFieldWidgetWithIcon(
        hintText: 'search__filter'.tr,
        textEditingController: searchController,
        onTextChanged: (String text) {
          _onSearch();
        },
        clickSearchButton: _onSearch,
        clickEnterFunction: _onSearch);
  }
}
