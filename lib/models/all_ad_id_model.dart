class AllAdIdsModel {
  final String id;
  final String appOpenAdId;
  final String adaptiveBannerAdId;
  final String fixedSizeBannerAdId;
  // final String channelVideo;
  final String interstitialAdId;
  final String rewardAdsId;
  final String rewardInterstitialAdId;
  final String nativeAdId;
  final String nativeVideoAdId;
  final String metaBannerAdId;
  final String metaNativeBannerAdId;
  final String metaInterstitialAdId;
  final String metaRewardedInterstitialAdId;
  final String metaRewardVideoAdId;
  final String metaNativeAdId;
  final String webAdId;
  final int googleOrMeta;
  final String interstitialAdCounter;
  final bool isActiveAd;

  AllAdIdsModel({
    required this.id,
    required this.appOpenAdId,
    required this.adaptiveBannerAdId,
    required this.fixedSizeBannerAdId,
    required this.interstitialAdId,
    required this.rewardAdsId,
    required this.rewardInterstitialAdId,
    required this.nativeAdId,
    required this.nativeVideoAdId,
    required this.metaBannerAdId,
    required this.metaNativeBannerAdId,
    required this.metaInterstitialAdId,
    required this.metaRewardedInterstitialAdId,
    required this.metaRewardVideoAdId,  
    required this.metaNativeAdId,
    required this.webAdId,
    required this.isActiveAd,
    required this.googleOrMeta,
    required this.interstitialAdCounter,
  });
  Map<String, dynamic> toMap() => {
        'id': id,
        'app_open_ad_id': appOpenAdId,
      'adaptive_banner_ad_id': adaptiveBannerAdId,
      'fixed_size_banner_ad_id': fixedSizeBannerAdId,
      'interstitial_ad_id': interstitialAdId,
      'reward_ads_id': rewardAdsId,
      'reward_interstitial_ad_id': rewardInterstitialAdId,
      'native_ad_id': nativeAdId,
      'native_video_ad_id': nativeVideoAdId,
      'meta_banner_ad_id': metaBannerAdId,
      'meta_native_banner_ad_id': metaNativeBannerAdId,
      'meta_interstitial_ad_id': metaInterstitialAdId,
      'meta_rewarded_interstitial_ad_id': metaRewardedInterstitialAdId,
      'meta_reward_video_ad_id': metaRewardVideoAdId,
      'meta_native_ad_id': metaNativeAdId,
      'web_ad_id': webAdId,
      'is_active_ad': isActiveAd,
      'interstitial_ad_counter' : interstitialAdCounter,
      'google_or_meta': googleOrMeta,
      };
  factory AllAdIdsModel.fromMap(String id, Map<String, dynamic> map) =>
      AllAdIdsModel(
        id: id,
        appOpenAdId: map['app_open_ad_id'] ?? '',
        adaptiveBannerAdId: map['adaptive_banner_ad_id'] ?? '',
        fixedSizeBannerAdId: map['fixed_size_banner_ad_id'] ?? '',
        interstitialAdId: map['interstitial_ad_id'] ?? '',
        rewardAdsId: map['reward_ads_id'] ?? '',
        rewardInterstitialAdId: map['reward_interstitial_ad_id'] ?? '',
        nativeAdId: map['native_ad_id'] ?? '',
        nativeVideoAdId: map['native_video_ad_id'] ?? '',
        metaBannerAdId: map['meta_banner_ad_id'] ?? '',
        metaNativeBannerAdId: map['meta_native_banner_ad_id'] ?? '',
        metaInterstitialAdId: map['meta_interstitial_ad_id'] ?? '',
        metaRewardedInterstitialAdId: map['meta_rewarded_interstitial_ad_id'] ?? '',
        metaRewardVideoAdId: map['meta_reward_video_ad_id'] ?? '',
        metaNativeAdId: map['meta_native_ad_id'] ?? '',
        webAdId: map['web_ad_id'] ?? '',
        isActiveAd: map['is_active_ad'] ?? false,
        googleOrMeta: map['google_or_meta'] ?? 1, /// / 1= Google 2= Meta 3= web
        interstitialAdCounter: map['interstitial_ad_counter'] ?? '0',
      );
}
