import Flutter
import GoogleMobileAds
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
      GeneratedPluginRegistrant.register(with: self)
      GADMobileAds.sharedInstance().start(completionHandler: nil)

      let factory = ListTileNativeAdFactory()
      if let flutterViewController = window?.rootViewController as? FlutterViewController {
          FLTGoogleMobileAdsPlugin.registerNativeAdFactory(
              flutterViewController.engine, factoryId: "listTile", nativeAdFactory: factory)
      }

      return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    override func applicationWillTerminate(_ application: UIApplication) {
      if let flutterViewController = window?.rootViewController as? FlutterViewController {
          FLTGoogleMobileAdsPlugin.unregisterNativeAdFactory(
              flutterViewController.engine, factoryId: "listTile")
      }
    }
}

