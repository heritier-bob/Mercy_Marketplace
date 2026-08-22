import 'package:flutter/material.dart';
import '../../../../../vendor_ui/dashboard/components/home/widgets/job_offer_product_horizontal_list_widget.dart';

class CustomJobOfferProductHorizontalListWidget extends StatelessWidget {
  const CustomJobOfferProductHorizontalListWidget({Key? key, required this.animationController}) : super(key: key);
  final AnimationController? animationController;

  @override
  Widget build(BuildContext context) {
    return JobOfferProductHorizontalListWidget(
      animationController: animationController,
    );
  }
}
