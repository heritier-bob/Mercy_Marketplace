import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../../../config/ps_colors.dart';
import '../../../../../../../core/vendor/constant/ps_dimens.dart';
import '../../../../../../../core/vendor/provider/user/user_provider.dart';
import '../../../../../../core/vendor/viewobject/common/ps_value_holder.dart';
import '../../../../../../core/vendor/viewobject/user.dart';
import '../../../../common/ps_ui_widget.dart';

import '../../../../../../config/route/route_paths.dart';
import '../../../../../../core/vendor/viewobject/holder/intent_holder/item_list_intent_holder.dart';
import '../../../../../../core/vendor/provider/language/app_localization_provider.dart';
import '../../../../common/bluemark_icon.dart';

class OtherUserDetailInfoWidget extends StatelessWidget {
  const OtherUserDetailInfoWidget({Key? key, this.animationController}) : super(key: key);
  final AnimationController? animationController;

  @override
  Widget build(BuildContext context) {
    final UserProvider provider = Provider.of<UserProvider>(context);
    final PsValueHolder valueHolder = Provider.of<PsValueHolder>(context);
    if (provider.hasData) {
      final User user = provider.user.data!;
      return SliverToBoxAdapter(
        child: Container(
          margin: const EdgeInsets.all(PsDimens.space16),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: PsDimens.space80,
                    height: PsDimens.space80,
                    child: PsNetworkCircleImageForUser(
                      photoKey: '',
                      imagePath: user.userCoverPhoto,
                      boxfit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: PsDimens.space16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                user.userName ?? '',
                                style: Theme.of(context).textTheme.titleLarge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (user.isVefifiedBlueMarkUser)
                              const BluemarkIcon(icon: Icons.check_circle_rounded)
                          ],
                        ),
                        const SizedBox(height: PsDimens.space4),
                        Text(
                          '${'profile__join_on'.tr} ${user.addedDateStr}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: PsDimens.space8),
                        Text(
                          user.userAboutMe ?? '',
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PsDimens.space20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // MODIFICATION : Ajout de la navigation sur clic des statistiques
                  _buildStatItem(context, user.activeItemCount ?? '0', 'profile__listing'.tr, () {
                    Navigator.pushNamed(context, RoutePaths.userItemList,
                        arguments: ItemListIntentHolder(
                            userId: user.userId,
                            status: '1',
                            title: 'profile__listing'.tr));
                  }),
                  _buildStatItem(context, user.followerCount ?? '0', 'profile__follower'.tr, () {
                    Navigator.pushNamed(context, RoutePaths.detailfollowerUserList,
                        arguments: user.userId);
                  }),
                  _buildStatItem(context, user.followingCount ?? '0', 'profile__following'.tr, () {
                    Navigator.pushNamed(context, RoutePaths.detailfollowingUserList,
                        arguments: user.userId);
                  }),
                ],
              ),
            ],
          ),
        ),
      );
    } else {
      return const SliverToBoxAdapter(child: SizedBox());
    }
  }

  Widget _buildStatItem(BuildContext context, String count, String label, Function onTap) {
    return Expanded(
      child: InkWell(
        onTap: () => onTap(),
        child: Column(
          children: <Widget>[
            Text(
              count,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: PsColors.text500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
