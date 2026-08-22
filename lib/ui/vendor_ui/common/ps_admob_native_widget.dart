import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../../core/vendor/utils/utils.dart';
import '../../../../config/ps_colors.dart';

class PsAdMobNativeWidget extends StatefulWidget {
  const PsAdMobNativeWidget({
    Key? key,
  }) : super(key: key);

  @override
  State<PsAdMobNativeWidget> createState() => _PsAdMobNativeWidgetState();
}

class _PsAdMobNativeWidgetState extends State<PsAdMobNativeWidget> {
  NativeAd? _nativeAd;
  bool _nativeAdIsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_nativeAd == null) {
      _nativeAd = NativeAd(
        adUnitId: Utils.getNativeAdUnitId(context),
        request: const AdRequest(),
        factoryId: Platform.isAndroid ? 'adFactoryExample' : 'listTile',
        listener: NativeAdListener(
          onAdLoaded: (Ad ad) {
            if (mounted) {
              setState(() {
                _nativeAdIsLoaded = true;
              });
            }
          },
          onAdFailedToLoad: (Ad ad, LoadAdError error) {
            print('$NativeAd failedToLoad: $error');
            ad.dispose();
          },
          onAdOpened: (Ad ad) => print('$NativeAd onAdOpened.'),
          onAdClosed: (Ad ad) => print('$NativeAd onAdClosed.'),
        ),
      )..load();
    }
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // On réserve un espace fixe pour éviter que la liste ne "saute" pendant le chargement
    // Ce qui donne une impression de meilleure performance.
    return Container(
      width: double.infinity,
      height: 200, // Hauteur standard pour une pub native dans une liste
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Utils.isLightMode(context) ? PsColors.achromatic100 : PsColors.achromatic700,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: _nativeAdIsLoaded
          ? AdWidget(ad: _nativeAd!)
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(PsColors.primary500),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Loading...', // Version courte et discrète
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
    );
  }
}
