//
//  SceneDelegate.swift
//  Real Satellite Speed
//
//  Created by Txus C on 21/6/16.
//  Copyright © 2016 Nena Wapi Corp. All rights reserved.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var consentRequested = false

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // UIWindow ja es crea automàticament des del Main.storyboard
        guard let _ = (scene as? UIWindowScene) else { return }
    }

    func sceneDidDisconnect(_ scene: UIScene) {}

    func sceneDidBecomeActive(_ scene: UIScene) {
        UIApplication.shared.isIdleTimerDisabled = true

        // Demanem consentiment UMP+ATT només la primera vegada que l'escena s'activa
        guard !consentRequested else { return }
        consentRequested = true

        if let rootVC = window?.rootViewController {
            ConsentManager.shared.requestConsentAndStartAds(from: rootVC)
        }
    }

    func sceneWillResignActive(_ scene: UIScene) {}

    func sceneWillEnterForeground(_ scene: UIScene) {}

    func sceneDidEnterBackground(_ scene: UIScene) {}
}
