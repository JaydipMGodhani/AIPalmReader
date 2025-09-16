import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:palmreaderapp/models/all_ad_id_model.dart';
import 'package:palmreaderapp/utils/app_pref.dart';
import 'package:palmreaderapp/utils/pref_key.dart';
import 'package:palmreaderapp/utils/shimmer.dart';

// class BannerAdWidget extends StatefulWidget {
//   const BannerAdWidget({super.key});

//   @override
//   State<BannerAdWidget> createState() => _BannerAdWidgetState();
// }

// class _BannerAdWidgetState extends State<BannerAdWidget> {
//   BannerAd? _bannerAd;
//   bool _isLoaded = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadBanner();
//   }

//   void _loadBanner() {
//     Future.delayed(const Duration(milliseconds: 500), () {});
//     // AllAdIdsModel allIdsModel = AllAdIdsModel.fromMap(
//     //   'ad_ids',
//     //   Map<String, dynamic>.from(
//     //     jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
//     //   ),
//     // );
//     // if (allIdsModel.nativeAdId.isEmpty) {
//     //   return;
//     // }
//     // if (allIdsModel.isActiveAd) {
//       _bannerAd = BannerAd(
//         adUnitId: 'ca-app-pub-3940256099942544/6300978111',
//         size: AdSize.banner,
//         request: const AdRequest(),
//         listener: BannerAdListener(
//           onAdLoaded: (ad) {
//             setState(() {
//               _isLoaded = true;
//             });
//           },
//           onAdFailedToLoad: (ad, error) {
//             debugPrint('Banner Ad failed to load: $error');
//             ad.dispose();
//           },
//         ),
//       )..load();
//     // } else {
//     //   return;
//     // }
//   }

//   @override
//   void dispose() {
//     _bannerAd?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_isLoaded && _bannerAd != null) {
//       return Container(
//         color: Colors.white,
//         height: _bannerAd!.size.height.toDouble(),
//         width: _bannerAd!.size.width.toDouble(),
//         child: AdWidget(ad: _bannerAd!),
//       );
//     }
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 30),
//       child: shimmerLoader(
//         height: MediaQuery.of(context).size.width * 0.13,
//         width: double.infinity,
//       ),
//     );
//   }
// }


class BannerAdWidget extends StatefulWidget {
  final VoidCallback? onAdLoaded; 

  const BannerAdWidget({super.key, this.onAdLoaded});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    Future.delayed(const Duration(milliseconds: 500), () {});
    AllAdIdsModel allIdsModel = AllAdIdsModel.fromMap(
      'ad_ids',
      Map<String, dynamic>.from(
        jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
      ),
    );
    if (allIdsModel.nativeAdId.isEmpty) {
      return;
    }
    if (allIdsModel.isActiveAd) {
      _bannerAd = BannerAd(
        adUnitId: allIdsModel.fixedSizeBannerAdId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            setState(() {
              _isLoaded = true;
            });
            widget.onAdLoaded?.call(); 
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('Banner Ad failed to load: $error');
            ad.dispose();
            widget.onAdLoaded?.call(); 
          },
        ),
      )..load();
    } else {
      widget.onAdLoaded?.call(); // Trigger callback if no ad is active
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoaded && _bannerAd != null) {
      return Container(
        color: Colors.white,
        height: _bannerAd!.size.height.toDouble(),
        width: _bannerAd!.size.width.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30),
      child: shimmerLoader(
        height: MediaQuery.of(context).size.width * 0.13,
        width: double.infinity,
      ),
    );
  }
}