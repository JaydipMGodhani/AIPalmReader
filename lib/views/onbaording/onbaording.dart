import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:palmreaderapp/models/all_ad_id_model.dart';
import 'package:palmreaderapp/utils/app_pref.dart';
import 'package:palmreaderapp/utils/pref_key.dart';
import 'package:palmreaderapp/utils/shimmer.dart';
import '../mainscrens/mainscreen.dart';

// class OnboardingContent {
//   final String imagePath;
//   final String title;
//   final String subtitle;

//   const OnboardingContent({
//     required this.imagePath,
//     required this.title,
//     required this.subtitle,
//   });
// }

// final List<OnboardingContent> onboardingContents = [
//   const OnboardingContent(
//     imagePath: 'images/image_1.png',
//     title: 'Title 1',
//     subtitle: 'Subtitle 1',
//   ),
//   const OnboardingContent(
//     imagePath: 'images/image_2.png',
//     title: 'Title 2',
//     subtitle: 'Subtitle 2',
//   ),
//   const OnboardingContent(
//     imagePath: 'images/image_3.png',
//     title: 'Title 3',
//     subtitle: 'Subtitle 3',
//   ),
// ];

// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({super.key});

//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }

// class _OnboardingScreenState extends State<OnboardingScreen> {
//   final PageController _pageController = PageController();
//   int _currentIndex = 0;

//   NativeAd? _nativeAd;
//   bool _isAdLoaded = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadAd();
//   }

//   void _loadAd() {
//     _nativeAd = NativeAd(
//       adUnitId: 'ca-app-pub-3940256099942544/2247696110',
//       factoryId: 'listTile',
//       request: const AdRequest(),
//       listener: NativeAdListener(
//         onAdLoaded: (ad) {
//           setState(() => _isAdLoaded = true);
//         },
//         onAdFailedToLoad: (ad, error) {
//           ad.dispose();
//           debugPrint('Ad failed to load: $error');
//         },
//       ),
//     )..load();
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     _nativeAd?.dispose();
//     super.dispose();
//   }

//   void _onPageChanged(int index) {
//     setState(() => _currentIndex = index);
//   }

//   void _nextPage() {
//     if (_currentIndex < onboardingContents.length - 1) {
//       _pageController.nextPage(
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     } else {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const MainScreen()),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     SystemChrome.setSystemUIOverlayStyle(
//       const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.dark,
//       ),
//     );
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Column(
//           children: [
//             // Title + Subtitle + Image in PageView
//             Expanded(
//               flex: 7,
//               child: PageView.builder(
//                 controller: _pageController,
//                 itemCount: onboardingContents.length,
//                 onPageChanged: _onPageChanged,
//                 itemBuilder: (context, index) {
//                   final content = onboardingContents[index];
//                   return Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         // Title
//                         Text(
//                           content.title,
//                           textAlign: TextAlign.center,
//                           style: const TextStyle(
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: Color(0xFF6A1B9A),
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         // Subtitle
//                         Text(
//                           content.subtitle,
//                           textAlign: TextAlign.center,
//                           style: const TextStyle(
//                             fontSize: 16,
//                             color: Colors.black54,
//                           ),
//                         ),
//                         const SizedBox(height: 24),
//                         // Image
//                         Expanded(
//                           child: ClipRRect(
//                             borderRadius: BorderRadius.circular(12),
//                             child: Image.asset(
//                               content.imagePath,
//                               fit: BoxFit.contain,
//                               width: double.infinity,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),

//             // ✅ Native Ad Below Onboarding
//             if (_isAdLoaded)
//               SizedBox(
//                 height: 120,
//                 child: AdWidget(ad: _nativeAd!),
//               ),

//             // Indicators (left) + Next text (right)
//             Expanded(
//               flex: 2,
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     // Indicators (left)
//                     Row(
//                       children: List.generate(
//                         onboardingContents.length,
//                             (index) => AnimatedContainer(
//                           duration: const Duration(milliseconds: 300),
//                           margin: const EdgeInsets.symmetric(horizontal: 4),
//                           width: _currentIndex == index ? 24 : 8,
//                           height: 8,
//                           decoration: BoxDecoration(
//                             color: _currentIndex == index
//                                 ? const Color(0xFF6A1B9A)
//                                 : const Color(0xFFE0E0E0),
//                             borderRadius: BorderRadius.circular(4),
//                           ),
//                         ),
//                       ),
//                     ),
//                     // Next / Get Started (right)
//                     GestureDetector(
//                       onTap: _nextPage,
//                       child: Text(
//                         _currentIndex == onboardingContents.length - 1
//                             ? "Get Started"
//                             : "Next",
//                         style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w600,
//                           color: Color(0xFF6A1B9A),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  InterstitialAd? _interstitialAd;
  bool _isInterstitialReady = false;
  final List<NativeAd?> _nativeAds = [];
  final List<bool> _isNativeLoaded = [];
  Color primary = Color(0xFF9C27B0);

  final List<Map<String, String>> _pages = [
    {
      "image":
          "https://plus.unsplash.com/premium_photo-1700081739364-e05c32449dfb?q=80&w=1738&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D",
      "title": "Welcome to BetCloud",
      "subtitle": "Unlock Your Future in the Palm of Your Hand.",
    },
    {
      "image":
          "https://images.unsplash.com/photo-1582744709859-2d89c6920cfb?q=80&w=2940&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D",
      "title": "Upload Images & Videos",
      "subtitle": "AI Palm Scanner – Decode Your Destiny.",
    },
    {
      "image":
          "https://images.unsplash.com/photo-1711299011128-9e9b8f3f97b8?q=80&w=1740&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D",
      "title": "Create Your Channel",
      "subtitle": "Smart AI. Ancient Wisdom. Your Future Revealed.",
    },
  ];

  @override
  void initState() {
    super.initState();
    isAdActive();
  }

  isAdActive() {
    AllAdIdsModel alladIds = AllAdIdsModel.fromMap(
      'ad_ids',
      Map<String, dynamic>.from(
        jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
      ),
    );
    if (alladIds.isActiveAd) {
      _nativeAds.clear();
      _isNativeLoaded.clear();
      for (int i = 0; i < _pages.length; i++) {
        _nativeAds.add(null);
        _isNativeLoaded.add(false);
        _loadAd(i);
      }
      _loadInterstitialAd();
    } else {
      return;
    }
  }

  void _loadAd(int index) {
    AllAdIdsModel alladIds = AllAdIdsModel.fromMap(
      'ad_ids',
      Map<String, dynamic>.from(
        jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
      ),
    );
    _nativeAds[index]?.dispose();
    _nativeAds[index] = NativeAd(
      adUnitId: alladIds.nativeAdId,
      factoryId: "listTile",
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          debugPrint("✅ Native Ad at index $index loaded successfully");
          setState(() {
            _isNativeLoaded[index] = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint("❌ Native Ad at index $index failed to load: $error");
          ad.dispose();
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              _loadAd(index);
            }
          });
        },
      ),
    )..load();
  }

  void _loadInterstitialAd() {
    AllAdIdsModel alladIds = AllAdIdsModel.fromMap(
      'ad_ids',
      Map<String, dynamic>.from(
        jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
      ),
    );

    InterstitialAd.load(
      adUnitId: alladIds.interstitialAdId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialReady = true;
          _interstitialAd!
              .fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              _isInterstitialReady = false;
              log('Ad dismissed, current page: $_currentPage');
              if (_currentPage == 1) {
                // After page 1 ad, go to page 2
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeIn,
                );
              } else if (_currentPage == 2) {
                // After last page ad, go to login screen
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) =>  MainScreen()),
                );
              }
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              _isInterstitialReady = false;
              log('Ad failed to show: $error');
              if (_currentPage == 1) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeIn,
                );
              } else if (_currentPage == 2) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) =>  MainScreen()),
                );
              }
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint("❌ Interstitial failed to load: $error");
          _isInterstitialReady = false;
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              _loadInterstitialAd();
            }
          });
        },
      ),
    );
  }

  void _showInterstitialAd() {
    if (_isInterstitialReady && _interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
      _isInterstitialReady = false;
    } else {
      // If ad isn't ready, proceed with navigation
      if (_currentPage == 1) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      } else if (_currentPage == 2) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) =>  MainScreen()),
        );
      }
      debugPrint("⚠️ Interstitial not ready yet");
    }
  }

  void _nextPage() {
    AllAdIdsModel alladIds = AllAdIdsModel.fromMap(
      'ad_ids',
      Map<String, dynamic>.from(
        jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
      ),
    );
    log('Current page :::: $_currentPage');
    if (alladIds.isActiveAd) {
      if (_currentPage < _pages.length - 1) {
        if (_currentPage + 1 < _pages.length &&
            !_isNativeLoaded[_currentPage + 1]) {
          _loadAd(_currentPage + 1);
        }
        if (_currentPage == 1) {
          // Show ad after page 1
          _showInterstitialAd();
        } else {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeIn,
          );
        }
      } else {
        // Show ad before login screen
        _showInterstitialAd();
      }
    } else {
      if (_currentPage < _pages.length - 1) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      } else {
        AppPreference().setBool(PrefKeys.isGetStarted, true);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) =>  MainScreen()),
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _interstitialAd?.dispose();
    for (var nativeAd in _nativeAds) {
      nativeAd?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PageView.builder(
          controller: _pageController,
          physics: NeverScrollableScrollPhysics(),
          itemCount: _pages.length,
          onPageChanged: (index) {
            setState(() => _currentPage = index);
          },
          itemBuilder: (context, index) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    children: [
                      SizedBox(height: 10),
                      Text(
                        _pages[index]["subtitle"]!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 10),
                      Stack(
                        fit: StackFit.loose,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              imageUrl: _pages[index]["image"]!,
                              height: MediaQuery.of(context).size.height * 0.38,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Center(
                                child: CircularProgressIndicator(
                                  color: primary,
                                ),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            left: 10,
                            right: 10,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: List.generate(
                                    _pages.length,
                                    (dotIndex) => Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _currentPage == dotIndex
                                            ? primary
                                            : Colors.grey[300],
                                      ),
                                    ),
                                  ),
                                ),

                                InkWell(
                                  onTap: _nextPage,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: primary,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 17,
                                      vertical: 4,
                                    ),
                                    child: Text(
                                      _currentPage == _pages.length - 1
                                          ? "Get Started"
                                          : "Next",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _nativeAds.isEmpty
                    ? Container()
                    : ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: 100,
                          maxHeight: MediaQuery.of(context).size.height * 0.46,
                        ),
                        child: Container(
                          width: double.infinity,

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.white,
                          ),
                          child:
                              (_nativeAds[index] != null &&
                                  _isNativeLoaded[index])
                              ? AdWidget(ad: _nativeAds[index]!)
                              : shimmerLoader(
                                  height:
                                      MediaQuery.of(context).size.height * 0.46,
                                  width: double.infinity,
                                ),
                        ),
                      ),
              ],
            );
          },
        ),
      ),
    );
  }
}
