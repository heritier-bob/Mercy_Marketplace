import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../../../config/ps_config.dart';
import '../../../../../../config/route/route_paths.dart';
import '../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../core/vendor/repository/Common/notification_repository.dart';
import '../../../../../../core/vendor/repository/blog_repository.dart';
import '../../../../../../core/vendor/repository/category_repository.dart';
import '../../../../../../core/vendor/repository/item_location_repository.dart';
import '../../../../../../core/vendor/repository/product_repository.dart';
import '../../../../../../core/vendor/repository/user_unread_message_repository.dart';
import '../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../core/vendor/viewobject/holder/widget_provider_dyanmic.dart';
import '../../../../../core/vendor/provider/user/user_provider.dart';
import '../../../../../core/vendor/repository/user_repository.dart';
import '../../../common/dialog/confirm_dialog_view.dart';
import '../../../common/dialog/rating_dialog/core.dart';
import '../../../common/dialog/rating_dialog/style.dart';
import '../../../common/dialog/set_user_name_and_pwd_dialog.dart';
import '../../../sort_widget/ps_dynamic_option.dart';

class HomeDashboardViewWidget extends StatefulWidget {
  const HomeDashboardViewWidget(
    this.animationController,
    this.context,
  );

  final AnimationController animationController;
  final BuildContext context;

  @override
  _HomeDashboardViewWidgetState createState() =>
      _HomeDashboardViewWidgetState();
}

class _HomeDashboardViewWidgetState extends State<HomeDashboardViewWidget> {
  PsValueHolder? valueHolder;
  late UserRepository userRepository;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    initPlugin();
  }

  Future<void> initPlugin() async {
    try {
      final TrackingStatus status =
          await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status == TrackingStatus.notDetermined) {
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
    } on PlatformException {
      print('Transparency Exception');
    }
  }

  @override
  Widget build(BuildContext context) {
    valueHolder = Provider.of<PsValueHolder>(context);
    userRepository = Provider.of<UserRepository>(context, listen: false);

    // On récupère la configuration actuelle
    final WidgetProviderDynamic widgetprovider = Utils.psWidgetToProvider(
        PsConfig.homeWidgetList.isEmpty ? PsConfig.defaultHomeWidgetList : PsConfig.homeWidgetList);

    final List<String> currentWidgets = List<String>.from(widgetprovider.widgetList ?? <String>[]);
    final List<String> currentProviders = List<String>.from(widgetprovider.providerList ?? <String>[]);

    // On force la place du widget d'emploi
    currentWidgets.remove(PsConfig.job_offer_horizontal_list_component);
    final int categoryIndex = currentWidgets.indexOf(PsConfig.category_horizontal_list_component);
    if (categoryIndex != -1) {
      currentWidgets.insert(categoryIndex + 1, PsConfig.job_offer_horizontal_list_component);
    } else {
      currentWidgets.insert(0, PsConfig.job_offer_horizontal_list_component);
    }

    // IMPORTANT : On NE doit PAS ajouter 'init_job_offer_product_provider' ici 
    // car le widget JobOfferProductHorizontalListWidget gère son propre provider localement.
    // L'ajouter globalement crée un conflit avec la liste verticale principale.

    if (!currentWidgets.contains('sizedbox_80')) {
      currentWidgets.add('sizedbox_80');
    }

    final WidgetProviderDynamic finalDynamic = WidgetProviderDynamic(
      widgetList: currentWidgets.toSet().toList(),
      providerList: currentProviders.toSet().toList(),
    );

    return PSDynamicOptionWidget(
      animationController: widget.animationController,
      scrollController: _scrollController,
      widgetList: finalDynamic,
    );
  }
}
