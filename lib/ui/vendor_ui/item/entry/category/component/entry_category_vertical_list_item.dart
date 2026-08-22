import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../../../config/route/route_paths.dart';
import '../../../../../../../core/vendor/constant/ps_constants.dart';
import '../../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../../../../core/vendor/utils/utils.dart';
import '../../../../../../../core/vendor/viewobject/category.dart';
import '../../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../config/ps_colors.dart';
import '../../../../../../core/vendor/viewobject/holder/intent_holder/item_entry_intent_holder.dart';
import '../../../../../../core/vendor/viewobject/product.dart';
import '../../../../common/dialog/error_dialog.dart';
import '../../../../common/ps_ui_widget.dart';
import '../../../../common/shimmer_item.dart';

class EntryCategoryVerticalListItem extends StatefulWidget {
  const EntryCategoryVerticalListItem(
      {Key? key,
      required this.category,
      required this.animationController,
      required this.animation,
      this.isLoading = false,
      required this.currentIndex,
      this.onItemUploaded,
      this.isFromChat})
      : super(key: key);

  final Category category;
  final AnimationController? animationController;
  final Animation<double>? animation;
  final bool isLoading;
  final int currentIndex;
  final Function? onItemUploaded;
  final bool? isFromChat;

  @override
  _EntryCategoryVerticalListItemState createState() =>
      _EntryCategoryVerticalListItemState();
}

class _EntryCategoryVerticalListItemState
    extends State<EntryCategoryVerticalListItem> {
  int? selectedIndex;
  bool bindSelectedData = true;

  @override
  Widget build(BuildContext context) {
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context);
    widget.animationController!.forward();
    return AnimatedBuilder(
        animation: widget.animationController!,
        child: Container(
          margin: const EdgeInsets.symmetric(
              horizontal: PsDimens.space4, vertical: PsDimens.space6),
          child: widget.isLoading
              ? const ShimmerItem()
              : GestureDetector(
                  onTap: () async {
                    // RESTRICTION ADMIN : Seul l'admin (ID '1') peut publier dans la catégorie Emploi
                    final String catName = widget.category.catName?.toLowerCase() ?? '';
                    if ((catName.contains('emploi') || catName.contains('job')) &&
                        valueHolder.loginUserId != '1') {
                      showDialog<dynamic>(
                          context: context,
                          builder: (BuildContext context) {
                            return ErrorDialog(
                              message: 'Seul l\'administrateur peut publier des offres d\'emploi.'.tr,
                            );
                          });
                      return;
                    }

                    setState(() {
                      selectedIndex = widget.currentIndex;
                    });

                    final dynamic result = await Navigator.pushNamed(
                        context, RoutePaths.itemEntry,
                        arguments: ItemEntryIntentHolder(
                            flag: PsConst.ADD_NEW_ITEM,
                            item: Product(),
                            categoryId: widget.category.catId,
                            categoryName: widget.category.catName,
                            isFromChat: widget.isFromChat));
                    if (result == true) {
                      if (widget.onItemUploaded != null) {
                        widget.onItemUploaded!();
                      }
                    } else if (result == false) {
                      setState(() {
                        bindSelectedData = false;
                      });
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Utils.isLightMode(context)
                          ? PsColors.achromatic50
                          : PsColors.achromatic700,
                      borderRadius: BorderRadius.circular(PsDimens.space12),
                      border: Border.all(
                          color: (selectedIndex != null &&
                                  bindSelectedData &&
                                  selectedIndex == widget.currentIndex)
                              ? PsColors.primary500
                              : Colors.transparent),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(PsDimens.space12),
                      child: Column(
                        children: <Widget>[
                          // IMAGE (S'adapte à la grille)
                          Expanded(
                            child: PsNetworkImage(
                              photoKey: '',
                              defaultPhoto: widget.category.defaultPhoto,
                              imageAspectRation: PsConst.Aspect_Ratio_1x,
                              boxfit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                          // BANDEAU ROUGE EN BAS
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: PsDimens.space8),
                            color: PsColors.primary500,
                            child: Text(
                              widget.category.catName ?? '',
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge!
                                  .copyWith(
                                      color: PsColors.achromatic50,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
        ),
        builder: (BuildContext context, Widget? child) {
          return FadeTransition(
            opacity: widget.animation!,
            child: Transform(
                transform: Matrix4.translationValues(
                    0.0, 100 * (1.0 - widget.animation!.value), 0.0),
                child: child),
          );
        });
  }
}
