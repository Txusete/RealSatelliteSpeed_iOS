//
//  ConsentManager.swift
//  Real Satellite Speed
//
//  Gestiona el consentiment GDPR (Google UMP) i el tracking ATT (AppTrackingTransparency).
//

import UIKit
import AppTrackingTransparency
import UserMessagingPlatform
import GoogleMobileAds

class ConsentManager {

    static let shared = ConsentManager()
    private init() {}

    private var consentRequested = false

    // MARK: - Public API

    /// Crida això des del viewDidAppear del primer ViewController visible.
    /// Es garanteix que s'executa una sola vegada per sessió.
    func requestConsentAndStartAdsOnce(from viewController: UIViewController) {
        guard !consentRequested else { return }
        consentRequested = true

        // Sempre usem el rootViewController de la finestra principal
        // per garantir que el diàleg es presenta correctament a iOS 17+
        let presenter = rootViewController() ?? viewController
        requestConsentAndStartAds(from: presenter)
    }

    /// Mostra el formulari de privacitat UMP per revisar/modificar el consentiment GDPR.
    func presentPrivacyForm(from viewController: UIViewController, completion: (() -> Void)? = nil) {
        ConsentForm.presentPrivacyOptionsForm(from: viewController) { error in
            if let error {
                print("UMP privacy form error: \(error.localizedDescription)")
            }
            completion?()
        }
    }

    /// Indica si el botó de privacitat s'ha de mostrar (usuari a zona GDPR o consentiment pendent).
    var isPrivacyOptionsRequired: Bool {
        return ConsentInformation.shared.privacyOptionsRequirementStatus == .required
    }

    // MARK: - Private helpers

    private func requestConsentAndStartAds(from viewController: UIViewController) {
        let params = RequestParameters()
        params.isTaggedForUnderAgeOfConsent = false

        ConsentInformation.shared.requestConsentInfoUpdate(with: params) { [weak self] error in
            guard let self else { return }

            if let error {
                print("UMP info update error: \(error.localizedDescription)")
                self.requestATT { self.startAdsIfPossible() }
                return
            }

            // Presentem el formulari UMP des del main thread
            DispatchQueue.main.async {
                ConsentForm.loadAndPresentIfRequired(from: viewController) { [weak self] formError in
                    if let formError {
                        print("UMP form error: \(formError.localizedDescription)")
                    }
                    // Després de UMP (es mostri o no), demanem ATT
                    self?.requestATT {
                        self?.startAdsIfPossible()
                    }
                }
            }
        }
    }

    private func requestATT(completion: @escaping () -> Void) {
        guard #available(iOS 14, *) else {
            completion()
            return
        }

        let status = ATTrackingManager.trackingAuthorizationStatus
        guard status == .notDetermined else {
            print("ATT already determined: \(status.rawValue)")
            completion()
            return
        }

        // Esperem que qualsevol presentació (UMP) hagi acabat completament
        // i que la finestra sigui activa abans de mostrar ATT
        waitForWindowActiveAndPresent(completion: completion)
    }

    /// Espera en polling fins que no hi hagi cap VC presentat i la finestra sigui activa,
    /// llavors crida ATTrackingManager.requestTrackingAuthorization
    private func waitForWindowActiveAndPresent(retries: Int = 0, completion: @escaping () -> Void) {
        guard #available(iOS 14, *) else { completion(); return }

        // Màxim 20 intents (10 segons)
        guard retries < 20 else {
            print("ATT: max retries reached, showing anyway")
            ATTrackingManager.requestTrackingAuthorization { status in
                DispatchQueue.main.async {
                    print("ATT status: \(status.rawValue)")
                    completion()
                }
            }
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self else { return }

            let root = self.rootViewController()
            // Comprova que no hi ha cap VC presentat a sobre (p.ex. el formulari UMP)
            let isPresenting = root?.presentedViewController != nil

            if isPresenting {
                // Encara hi ha alguna cosa presentada, esperem més
                self.waitForWindowActiveAndPresent(retries: retries + 1, completion: completion)
            } else {
                // La finestra és neta, podem mostrar ATT
                ATTrackingManager.requestTrackingAuthorization { status in
                    DispatchQueue.main.async {
                        print("ATT status: \(status.rawValue)")
                        completion()
                    }
                }
            }
        }
    }

    /// Retorna el rootViewController de la finestra principal activa
    private func rootViewController() -> UIViewController? {
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?
            .rootViewController
    }

    private func startAdsIfPossible() {
        DispatchQueue.main.async {
            MobileAds.shared.start(completionHandler: nil)
        }
    }
}
