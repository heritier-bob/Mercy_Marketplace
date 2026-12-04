import UIKit
import Flutter
import Firebase
import UserNotifications
import Braintree
import GoogleMaps
import google_mobile_ads
import app_links

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // Firebase
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }

        // Google Maps
        GMSServices.provideAPIKey("AIzaSyATAyoY0jwNqHA281sFD9JkgBYaqgF6KHE")

        // Braintree
        BTAppContextSwitcher.setReturnURLScheme(
            "com.mercy.mercymarketplace.payments"
        )

        // Notifications
        if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().delegate = self
        }

        return super.application(
            application,
            didFinishLaunchingWithOptions: launchOptions
        )
    }

    // Initialisation du moteur Flutter implicite
    func didInitializeImplicitFlutterEngine(
        _ engineBridge: FlutterImplicitEngineBridge
    ) {
        // Enregistrement des plugins Flutter
        GeneratedPluginRegistrant.register(
            with: engineBridge.pluginRegistry
        )

        // Publicité native
        let listTileFactory = ListTileNativeAdFactory()

        FLTGoogleMobileAdsPlugin.registerNativeAdFactory(
            engineBridge.pluginRegistry,
            factoryId: "listTile",
            nativeAdFactory: listTileFactory
        )
    }

    // Enregistrement du token APNs pour Firebase
    override func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        Auth.auth().setAPNSToken(
            deviceToken,
            type: AuthAPNSTokenType.unknown
        )

        super.application(
            application,
            didRegisterForRemoteNotificationsWithDeviceToken: deviceToken
        )
    }

    // Gestion des notifications reçues
    override func application(
        _ application: UIApplication,
        didReceiveRemoteNotification userInfo: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        if Auth.auth().canHandleNotification(userInfo) {
            print(userInfo)
            completionHandler(.noData)
            return
        }

        super.application(
            application,
            didReceiveRemoteNotification: userInfo,
            fetchCompletionHandler: completionHandler
        )
    }
}
