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

    // MARK: - Public API

    /// Crida això des del SceneDelegate quan la UI ja és visible.
    /// 1. Mostra el formulari UMP (GDPR) si cal.
    /// 2. Un cop tancat UMP, demana permís ATT si cal.
    /// 3. Finalment, arranca les ads si hi ha consentiment suficient.
    func requestConsentAndStartAds(from viewController: UIViewController) {
        let params = RequestParameters()
        params.isTaggedForUnderAgeOfConsent = false

        ConsentInformation.shared.requestConsentInfoUpdate(with: params) { [weak self] error in
            guard let self else { return }

            if let error {
                print("UMP info update error: \(error.localizedDescription)")
                // Intentem carregar ads igualment
                self.startAdsIfPossible()
                return
            }

            ConsentForm.loadAndPresentIfRequired(from: viewController) { formError in
                if let formError {
                    print("UMP form error: \(formError.localizedDescription)")
                }
                // Després de UMP (es mostri o no), demanem ATT
                self.requestATT {
                    self.startAdsIfPossible()
                }
            }
        }
    }

    /// Mostra el formulari de privacitat UMP per revisar/modificar el consentiment GDPR.
    /// Crida'l des de l'AboutViewController.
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

    private func requestATT(completion: @escaping () -> Void) {
        guard #available(iOS 14, *) else {
            completion()
            return
        }
        // Esperem un tick perquè UIKit estigui llest
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            ATTrackingManager.requestTrackingAuthorization { status in
                DispatchQueue.main.async {
                    print("ATT status: \(status.rawValue)")
                    completion()
                }
            }
        }
    }

    private func startAdsIfPossible() {
        DispatchQueue.main.async {
            MobileAds.shared.start(completionHandler: nil)
        }
    }
}
