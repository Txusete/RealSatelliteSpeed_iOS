//
//  SpeedViewController.swift
//  Real Satellite Speed
//

import UIKit
import CoreLocation
import AVFoundation
import Firebase
import GoogleMobileAds

class SpeedViewController: UIViewController {

    // MARK: - IBOutlets (storyboard — només el segmented i el constraint d'animació d'entrada)
    @IBOutlet var leftMarginSelectorConstraint: NSLayoutConstraint!
    @IBOutlet var unitsSegmentedControl: UISegmentedControl!

    // MARK: - UI (creada per codi)

    private let gradientLayer: CAGradientLayer = {
        let g = CAGradientLayer()
        g.colors = [
            UIColor(red: 0.04, green: 0.09, blue: 0.22, alpha: 1).cgColor,  // blau nit fosc
            UIColor(red: 0.00, green: 0.18, blue: 0.38, alpha: 1).cgColor,  // blau mig
            UIColor(red: 0.01, green: 0.04, blue: 0.10, alpha: 1).cgColor   // quasi negre
        ]
        g.locations = [0, 0.5, 1]
        return g
    }()

    /// Cercle gran de fons darrere del número
    private let speedCircle: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        v.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        v.layer.borderWidth = 1.5
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    /// Número de velocitat principal
    private let speedLabel: UILabel = {
        let l = UILabel()
        l.text = "0.0"
        l.font = UIFont.monospacedDigitSystemFont(ofSize: 96, weight: .thin)
        l.textColor = .white
        l.textAlignment = .center
        l.adjustsFontSizeToFitWidth = true
        l.minimumScaleFactor = 0.4
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    /// Unitat (km/h, mph, m/s)
    private let unitLabel: UILabel = {
        let l = UILabel()
        l.text = "km/h"
        l.font = UIFont.systemFont(ofSize: 18, weight: .light)
        l.textColor = UIColor.white.withAlphaComponent(0.6)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    /// Card d'altitud
    private let altitudeCard: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        v.layer.cornerRadius = 16
        v.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        v.layer.borderWidth = 1
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let altitudeIcon: UIImageView = {
        let img = UIImage(systemName: "mountain.2.fill")
        let iv = UIImageView(image: img)
        iv.tintColor = UIColor.white.withAlphaComponent(0.7)
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let altitudeLabel: UILabel = {
        let l = UILabel()
        l.text = "— m"
        l.font = UIFont.monospacedDigitSystemFont(ofSize: 15, weight: .regular)
        l.textColor = UIColor.white.withAlphaComponent(0.85)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    /// Card de màxima velocitat de la sessió
    private let maxSpeedCard: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        v.layer.cornerRadius = 16
        v.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        v.layer.borderWidth = 1
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let maxSpeedIcon: UIImageView = {
        let img = UIImage(systemName: "gauge.with.needle.fill")
        let iv = UIImageView(image: img)
        iv.tintColor = UIColor(red: 1, green: 0.75, blue: 0.2, alpha: 1)
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let maxSpeedLabel: UILabel = {
        let l = UILabel()
        l.text = "Max: —"
        l.font = UIFont.monospacedDigitSystemFont(ofSize: 15, weight: .regular)
        l.textColor = UIColor.white.withAlphaComponent(0.85)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    // MARK: - Ad banner
    private var bannerView: BannerView!

    private func makeBannerView() -> BannerView {
        let banner = BannerView(adSize: AdSizeBanner)
        banner.translatesAutoresizingMaskIntoConstraints = false
        return banner
    }

    // MARK: - State
    private var maxSpeed: Double = 0
    private let unitNames = ["km/h", "mph", "m/s"]

    lazy var locationManager: CLLocationManager = {
        var manager = CLLocationManager()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.activityType = .fitness
        manager.distanceFilter = 3.0
        return manager
    }()

    let soundFileURL = Bundle.main.url(forResource: "incorrect", withExtension: "wav")
    var audioplayer: AVAudioPlayer?
    lazy var timer = Timer()

    // MARK: - Actions

    @IBAction func unitSegmentControlWithSender(_ sender: UISegmentedControl) {
        Config.sharedInstance.unitSelected = sender.selectedSegmentIndex
        Config.sharedInstance.saveConfig()
        unitLabel.text = unitNames[sender.selectedSegmentIndex]
        maxSpeed = 0
        maxSpeedLabel.text = "Max: —"
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupGradient()
        setupLayout()
        setupBannerPosition()
        setupSegmentedPosition()

        unitsSegmentedControl.selectedSegmentIndex = Config.sharedInstance.unitSelected
        unitLabel.text = unitNames[Config.sharedInstance.unitSelected]

        timer = Timer.scheduledTimer(timeInterval: 1, target: self,
                                     selector: #selector(eachSecond), userInfo: nil, repeats: true)

        if let soundFile = soundFileURL {
            do {
                audioplayer = try AVAudioPlayer(contentsOf: soundFile)
                audioplayer?.prepareToPlay()
                audioplayer?.numberOfLoops = 0
            } catch {
                print("Error loading sound: \(error.localizedDescription)")
            }
        }

        speedLabel.text = "0.0"
        // No cridem startLocationUpdates() aquí — el delegate ho gestiona
        // a locationManagerDidChangeAuthorization un cop l'usuari respon el diàleg

        if Config.sharedInstance.productionMode {
            loadGoogleAdBanner()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
        let diameter = min(view.bounds.width, view.bounds.height) * 0.72
        speedCircle.layer.cornerRadius = diameter / 2
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        unitsSegmentedControl.selectedSegmentIndex = Config.sharedInstance.unitSelected
        locationManager.requestAlwaysAuthorization()
        leftMarginSelectorConstraint.constant += view.bounds.width
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        UIView.animate(withDuration: 0.8, delay: 0, options: .curveEaseOut) {
            self.leftMarginSelectorConstraint.constant -= abs(self.leftMarginSelectorConstraint.constant)
            self.view.layoutIfNeeded()
        }

        // Si el permís de localització ja estava determinat (accept/deny prèviament),
        // iniciem el consentiment directament. Si no, esperem a locationManagerDidChangeAuthorization.
        let authStatus = locationManager.authorizationStatus
        if authStatus != .notDetermined {
            ConsentManager.shared.requestConsentAndStartAdsOnce(from: self)
        }
        // Si és .notDetermined, el diàleg de localització apareixerà i
        // locationManagerDidChangeAuthorization cridarà requestConsentAndStartAdsOnce
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer.invalidate()
    }

    // MARK: - Setup

    private func setupGradient() {
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func setupLayout() {
        // Eliminem el color de fons sòlid del storyboard
        view.backgroundColor = .black

        // ── Cercle de fons ──
        view.addSubview(speedCircle)
        let diameter = min(UIScreen.main.bounds.width, UIScreen.main.bounds.height) * 0.72
        NSLayoutConstraint.activate([
            speedCircle.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            speedCircle.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            speedCircle.widthAnchor.constraint(equalToConstant: diameter),
            speedCircle.heightAnchor.constraint(equalToConstant: diameter)
        ])

        // ── Número de velocitat ──
        view.addSubview(speedLabel)
        NSLayoutConstraint.activate([
            speedLabel.centerXAnchor.constraint(equalTo: speedCircle.centerXAnchor),
            speedLabel.centerYAnchor.constraint(equalTo: speedCircle.centerYAnchor, constant: -12),
            speedLabel.widthAnchor.constraint(equalTo: speedCircle.widthAnchor, multiplier: 0.82)
        ])

        // ── Unitat ──
        view.addSubview(unitLabel)
        NSLayoutConstraint.activate([
            unitLabel.centerXAnchor.constraint(equalTo: speedCircle.centerXAnchor),
            unitLabel.topAnchor.constraint(equalTo: speedLabel.bottomAnchor, constant: 4)
        ])

        // ── Card altitud ──
        altitudeCard.addSubview(altitudeIcon)
        altitudeCard.addSubview(altitudeLabel)
        view.addSubview(altitudeCard)
        NSLayoutConstraint.activate([
            altitudeIcon.leadingAnchor.constraint(equalTo: altitudeCard.leadingAnchor, constant: 12),
            altitudeIcon.centerYAnchor.constraint(equalTo: altitudeCard.centerYAnchor),
            altitudeIcon.widthAnchor.constraint(equalToConstant: 20),
            altitudeIcon.heightAnchor.constraint(equalToConstant: 20),

            altitudeLabel.leadingAnchor.constraint(equalTo: altitudeIcon.trailingAnchor, constant: 8),
            altitudeLabel.trailingAnchor.constraint(equalTo: altitudeCard.trailingAnchor, constant: -12),
            altitudeLabel.centerYAnchor.constraint(equalTo: altitudeCard.centerYAnchor),

            altitudeCard.heightAnchor.constraint(equalToConstant: 44),
            altitudeCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            altitudeCard.topAnchor.constraint(equalTo: speedCircle.bottomAnchor, constant: 20)
        ])

        // ── Card velocitat màxima ──
        maxSpeedCard.addSubview(maxSpeedIcon)
        maxSpeedCard.addSubview(maxSpeedLabel)
        view.addSubview(maxSpeedCard)
        NSLayoutConstraint.activate([
            maxSpeedIcon.leadingAnchor.constraint(equalTo: maxSpeedCard.leadingAnchor, constant: 12),
            maxSpeedIcon.centerYAnchor.constraint(equalTo: maxSpeedCard.centerYAnchor),
            maxSpeedIcon.widthAnchor.constraint(equalToConstant: 20),
            maxSpeedIcon.heightAnchor.constraint(equalToConstant: 20),

            maxSpeedLabel.leadingAnchor.constraint(equalTo: maxSpeedIcon.trailingAnchor, constant: 8),
            maxSpeedLabel.trailingAnchor.constraint(equalTo: maxSpeedCard.trailingAnchor, constant: -12),
            maxSpeedLabel.centerYAnchor.constraint(equalTo: maxSpeedCard.centerYAnchor),

            maxSpeedCard.heightAnchor.constraint(equalToConstant: 44),
            maxSpeedCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            maxSpeedCard.topAnchor.constraint(equalTo: speedCircle.bottomAnchor, constant: 20),
            maxSpeedCard.leadingAnchor.constraint(equalTo: altitudeCard.trailingAnchor, constant: 12),
            maxSpeedCard.widthAnchor.constraint(equalTo: altitudeCard.widthAnchor)
        ])
    }

    private func setupSegmentedPosition() {
        unitsSegmentedControl.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            unitsSegmentedControl.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
        ])
    }

    private func setupBannerPosition() {
        bannerView = makeBannerView()
        view.addSubview(bannerView)
        NSLayoutConstraint.activate([
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -4)
        ])
    }

    // MARK: - Helpers

    @objc private func eachSecond() {}

    private func startLocationUpdates() {
        locationManager.startUpdatingLocation()
    }

    private func loadGoogleAdBanner() {
        MobileAds.shared.requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        bannerView.adUnitID = "ca-app-pub-2234749939542398/1411155468"
        bannerView.rootViewController = self
        bannerView.load(Request())
    }

    private func formatSpeed(_ value: Double) -> String {
        value >= 10 ? String(format: "%.1f", value) : String(format: "%.2f", value)
    }

    /// Animació de pols quan arriba una nova velocitat alta
    private func pulseSpeedLabel() {
        UIView.animateKeyframes(withDuration: 0.3, delay: 0, options: []) {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) {
                self.speedLabel.transform = CGAffineTransform(scaleX: 1.06, y: 1.06)
            }
            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) {
                self.speedLabel.transform = .identity
            }
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension SpeedViewController: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        // S'executa quan l'usuari respon el diàleg de localització, o en l'arrencada
        // si el permís ja estava determinat.
        let status = manager.authorizationStatus
        guard status != .notDetermined else { return }

        // Arranquem la localització si tenim permís
        if status == .authorizedAlways || status == .authorizedWhenInUse {
            locationManager.startUpdatingLocation()
        }

        // Iniciem el consentiment UMP+ATT només si la vista ja és visible (viewDidAppear executat).
        // Si no, viewDidAppear ho farà. Això garanteix que el diàleg de localització
        // ha desaparegut COMPLETAMENT abans de mostrar UMP/ATT.
        guard isViewLoaded && view.window != nil else { return }
        ConsentManager.shared.requestConsentAndStartAdsOnce(from: self)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        Config.sharedInstance.currentLocation = location

        let rawSpeed = max(location.speed, 0)
        let displaySpeed: Double

        switch unitsSegmentedControl.selectedSegmentIndex {
        case 0: displaySpeed = rawSpeed * 3.6
        case 1: displaySpeed = rawSpeed * 2.236936
        case 2: displaySpeed = rawSpeed
        default: displaySpeed = rawSpeed * 3.6
        }

        let speedText = rawSpeed > 0 ? formatSpeed(displaySpeed) : "0.0"
        speedLabel.text = speedText

        // Actualitzar màxim
        if displaySpeed > maxSpeed {
            maxSpeed = displaySpeed
            maxSpeedLabel.text = "Max: \(formatSpeed(maxSpeed))"
            pulseSpeedLabel()
        }

        // Altitud
        altitudeLabel.text = "\(Int(location.altitude)) m"

        // Alarma
        if Config.sharedInstance.alarmSet,
           let s1 = Double(speedText),
           let s2 = Double(Config.sharedInstance.alarmSpeed),
           s1 >= s2 {
            audioplayer?.play()
        }
    }
}
