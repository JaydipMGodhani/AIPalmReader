
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:palmreaderapp/ads/banner_ad.dart';
import 'package:palmreaderapp/models/all_ad_id_model.dart';
import 'package:palmreaderapp/utils/app_pref.dart';
import 'package:palmreaderapp/utils/pref_key.dart';

// class CommonBottomAd extends StatelessWidget {
//   const CommonBottomAd({super.key});

//   @override
//   Widget build(BuildContext context) {
//     try {
      
//       // final allIdsModel = AllAdIdsModel.fromMap(
//       //   'ad_ids',
//       //   Map<String, dynamic>.from(
//       //     jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
//       //   ),
//       // );

      
//       // if (!allIdsModel.isActiveAd || allIdsModel.fixedSizeBannerAdId.isEmpty) {
//       //   return const SizedBox.shrink();
//       // }

//       return const BannerAdWidget();
//     } catch (e) {
//       return const SizedBox.shrink();
//     }
//   }
// }


class CommonBottomAd extends StatelessWidget {
  final VoidCallback? onAdLoaded; 

  const CommonBottomAd({super.key, this.onAdLoaded});

  @override
  Widget build(BuildContext context) {
    try {
      final allIdsModel = AllAdIdsModel.fromMap(
        'ad_ids',
        Map<String, dynamic>.from(
          jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
        ),
      );

      if (!allIdsModel.isActiveAd || allIdsModel.fixedSizeBannerAdId.isEmpty) {
        return const SizedBox.shrink();
      }

      return BannerAdWidget(onAdLoaded: onAdLoaded); 
    } catch (e) {
      return const SizedBox.shrink();
    }
  }
}