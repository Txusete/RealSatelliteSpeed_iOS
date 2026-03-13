//
//  SpeedViewController.swift
//  Real Satellite Speed
//
//  Created by Txus C on 21/6/16.
//  Copyright © 2016 Nena Wapi Corp. All rights reserved.
//

import UIKit
import CoreLocation
import AVFoundation
import Firebase
import GoogleMobileAds

class SpeedViewController: UIViewController {

    @IBOutlet var leftMarginSelectorConstraint: NSLayoutConstraint!
    @IBOutlet var speedLabel: UILabel!
    @IBOutlet var altitudeLabel: UILabel!
    @IBOutlet var unitsSegmentedControl: UISegmentedControl!

    private var bannerView: BannerView!

    private func makeBannerView() -> BannerView {
        let banner = BannerView(adSize: AdSizeBanner)
        banner.translatesAutoresizingMaskIntoConstraints = false
        return banner
    }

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
        Config.sharedInstance.unitSelected = unitsSegmentedControl.selectedSegmentIndex
        Config.sharedInstance.saveConfig()
    }

    // MARK: - Lifecycle

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        unitsSegmentedControl.selectedSegmentIndex = Config.sharedInstance.unitSelected
        locationManager.requestAlwaysAuthorization()

        leftMarginSelectorConstraint.constant += view.bounds.width
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        UIView.animate(withDuration: 0.8, delay: 0.0, options: .curveEaseOut, animations: {
            self.leftMarginSelectorConstraint.constant -= abs(self.leftMarginSelectorConstraint.constant)
            self.view.layoutIfNeeded()
        })
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        timer = Timer.scheduledTimer(timeInterval: 1,
                                     target: self,
                                     selector: #selector(eachSecond),
                                     userInfo: nil,
                                     repeats: true)

        if let soundFile = soundFileURL {
            do {
                audioplayer = try AVAudioPlayer(contentsOf: soundFile)
                audioplayer?.prepareToPlay()
                audioplayer?.numberOfLoops = 0
            } catch {
                print("Error loading sound file: \(error.localizedDescription)")
            }
        }

        speedLabel.text = "0.00"
        altitudeLabel.text = "0.0"
        startLocationUpdates()

        setupBannerPosition()
        if Config.sharedInstance.demoMode {
            loadGoogleAdBanner()
        }
    }

    /// Afegeix el banner a la vista i l'ancora al safe area bottom
    private func setupBannerPosition() {
        bannerView = makeBannerView()
        view.addSubview(bannerView)
        NSLayoutConstraint.activate([
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer.invalidate()
    }

    // MARK: - Calculations

    @objc private func eachSecond() {
        // reserved for future per-second logic
    }

    private func startLocationUpdates() {
        locationManager.startUpdatingLocation()
    }

    private func loadGoogleAdBanner() {
        MobileAds.shared.requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        bannerView.adUnitID = "ca-app-pub-2234749939542398/1411155468"
        bannerView.rootViewController = self
        bannerView.load(Request())
    }
}

// MARK: - CLLocationManagerDelegate

extension SpeedViewController: CLLocationManagerDelegate {

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let location = locations.last!
        let altitude = Int(location.altitude)

        Config.sharedInstance.currentLocation = location

        if location.speed > 0 {
            let speed = location.speed

            switch unitsSegmentedControl.selectedSegmentIndex {
            case 0: // km/h
                speedLabel.text = formatSpeed(speed * 3.6)
            case 1: // miles/h
                speedLabel.text = formatSpeed(speed * 2.236936)
            case 2: // m/s
                speedLabel.text = formatSpeed(speed)
            default:
                break
            }
        } else {
            speedLabel.text = "0.00"
        }

        altitudeLabel.text = "Altitude: \(altitude) m"

        if Config.sharedInstance.alarmSet,
           let speed1 = Double(speedLabel.text!),
           let speed2 = Double(Config.sharedInstance.alarmSpeed),
           speed1 >= speed2 {
            audioplayer?.play()
        }
    }

    /// Returns a speed value formatted to 2 decimal places, or 1 decimal if >= 10
    private func formatSpeed(_ value: Double) -> String {
        if value >= 10 {
            return String(format: "%.1f", value)
        } else {
            return String(format: "%.2f", value)
        }
    }
}
