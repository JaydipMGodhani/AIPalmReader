import UIKit
import GoogleMobileAds

class ListTileNativeAdFactory : FLTNativeAdFactory {
  func createNativeAd(
    _ nativeAd: GADNativeAd,
    customOptions: [AnyHashable : Any]? = nil
  ) -> GADNativeAdView? {
    
    let nibView = Bundle.main.loadNibNamed("NativeAdView", owner: nil, options: nil)?.first
    guard let adView = nibView as? GADNativeAdView else { return nil }

    if let headlineView = adView.headlineView as? UILabel {
      headlineView.text = nativeAd.headline
    }

    adView.nativeAd = nativeAd
    return adView
  }
}

