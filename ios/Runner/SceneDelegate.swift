import Flutter
import UIKit
import Braintree

class SceneDelegate: FlutterSceneDelegate {

    // Ouverture initiale de l'application par une URL
    override func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        for context in connectionOptions.urlContexts {
            if context.url.scheme?.localizedCaseInsensitiveCompare(
                "com.mercy.mercymarketplace.payments"
            ) == .orderedSame {
                BTAppContextSwitcher.handleOpenURLContext(context)
            }
        }

        super.scene(
            scene,
            willConnectTo: session,
            options: connectionOptions
        )
    }

    // Retour vers l'application après un paiement
    override func scene(
        _ scene: UIScene,
        openURLContexts URLContexts: Set<UIOpenURLContext>
    ) {
        for context in URLContexts {
            if context.url.scheme?.localizedCaseInsensitiveCompare(
                "com.mercy.mercymarketplace.payments"
            ) == .orderedSame {
                BTAppContextSwitcher.handleOpenURLContext(context)
            }
        }

        super.scene(scene, openURLContexts: URLContexts)
    }
}
