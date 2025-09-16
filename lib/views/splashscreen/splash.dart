import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:palmreaderapp/ads/common_bottom_ad.dart';
import 'package:palmreaderapp/models/all_ad_id_model.dart';
import 'package:palmreaderapp/utils/app_pref.dart';
import 'package:palmreaderapp/utils/pref_key.dart';
import 'package:palmreaderapp/views/mainscrens/mainscreen.dart';
import 'dart:async';

import '../language/language_design.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   SplashScreenState createState() => SplashScreenState();
// }

// class SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
//   late AnimationController _mainAnimationController;
//   late Animation<double> _fadeAnimation;
//   late AnimationController _spinnerController;

//   @override
//   void initState() {
//     super.initState();
//     _initializeAnimations();
//     _navigateToNextScreen();
//   }

//   void _initializeAnimations() {
//     _mainAnimationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1800),
//     );

//     _fadeAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _mainAnimationController,
//         curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
//       ),
//     );

//     _spinnerController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1200),
//     );

//     _mainAnimationController.repeat(reverse: true);
//     _spinnerController.repeat();
//   }

//   void _navigateToNextScreen() async {
//     await Future.delayed(const Duration(seconds: 5));
//     if (mounted) {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => LanguageSelectionScreen()),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     _mainAnimationController.dispose();
//     _spinnerController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Container(
//         height: MediaQuery.sizeOf(context).height,
//         width: MediaQuery.sizeOf(context).width,
//         color: Color(0xFF9C27B0),
//         child: Center(
//           child: Text(
//             "AI Palm Reader",
//             style: TextStyle(
//               fontSize: 35,
//               color: Colors.white,
//               fontWeight: FontWeight.w600,
//               letterSpacing: 2,
//             ),
//           ),
//         ),
//       ),
//       bottomNavigationBar: CommonBottomAd(),
//     );
//   }
// }

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainAnimationController;
  // late Animation<double> _fadeAnimation;
  late AnimationController _spinnerController;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    isShowAd();
    _initializeAnimations();
    // setAdsConfig();
  }

  // Future<void> setAdsConfig() async {
  //   final configData = {
  //     "adaptive_banner_ad_id": "ca-app-pub-3940256099942544/9214589741",
  //     "app_open_ad_id": "ca-app-pub-3940256099942544/9257395921",
  //     "fixed_size_banner_ad_id": "ca-app-pub-3940256099942544/6300978111",
  //     "google_or_meta": 3,
  //     "interstitial_ad_counter": "'",
  //     "interstitial_ad_id": "ca-app-pub-3940256099942544/1033173712",
  //     "is_active_ad": true,
  //     "meta_banner_ad_id": "''",
  //     "meta_interstitial_ad_id": "''",
  //     "meta_native_ad_id": "''",
  //     "meta_native_banner_ad_id": "''",
  //     "meta_reward_video_ad_id": "''",
  //     "meta_rewarded_interstitial_ad_id": "''",
  //     "native_ad_id": "ca-app-pub-3940256099942544/2247696110",
  //     "native_video_ad_id": "ca-app-pub-3940256099942544/1044960115",
  //     "reward_ads_id": "ca-app-pub-3940256099942544/5224354917",
  //     "reward_interstitial_ad_id": "ca-app-pub-3940256099942544/5354046379",
  //     "web_ad_id": "https://en.wikipedia.org/wiki/HH",
  //   };
  //   await FirebaseFirestore.instance
  //       .collection("all_ads_id")
  //       .doc('ads_config')
  //       .set(configData);
  //   print("✅ Ads config saved to Firestore!");
  // }

  isShowAd() {
    bool isGetStarted = AppPreference().getBool(PrefKeys.isGetStarted) ?? false;
    final allIdsModel = AllAdIdsModel.fromMap(
      'ad_ids',
      Map<String, dynamic>.from(
        jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
      ),
    );

    if (!allIdsModel.isActiveAd || allIdsModel.fixedSizeBannerAdId.isEmpty) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          if (isGetStarted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MainScreen()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => LanguageSelectionScreen(),
              ),
            );
          }
        }
      });
    } else {
      return;
    }
  }

  void _initializeAnimations() {
    _mainAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // _fadeAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
    //   CurvedAnimation(
    //     parent: _mainAnimationController,
    //     curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
    //   ),
    // );

    _spinnerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _mainAnimationController.repeat(reverse: true);
    _spinnerController.repeat();
  }

  // Callback to update ad loading status
  void _onAdLoaded() {
    if (mounted) {
      setState(() {
        _isAdLoaded = true;
      });
      _navigateToNextScreen();
    }
  }

  void _navigateToNextScreen() async {
    log('Ad Loaded: $_isAdLoaded');
    bool isGetStarted = AppPreference().getBool(PrefKeys.isGetStarted) ?? false;
    if (_isAdLoaded) {
      await Future.delayed(const Duration(seconds: 3)); // Optional delay
      if (mounted) {
        if (isGetStarted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => MainScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => LanguageSelectionScreen(),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _mainAnimationController.dispose();
    _spinnerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        height: MediaQuery.sizeOf(context).height,
        width: MediaQuery.sizeOf(context).width,

        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(70),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                height: MediaQuery.sizeOf(context).height * 0.3,
                width: MediaQuery.sizeOf(context).height * 0.3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset('images/app_logo.jpeg', fit: BoxFit.cover),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "AI Palm Reader",
                style: TextStyle(
                  fontSize: 35,
                  color: const Color(0xFF9C27B0),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CommonBottomAd(onAdLoaded: _onAdLoaded),
    );
  }
}
