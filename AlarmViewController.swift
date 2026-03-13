//
//  AlarmViewController.swift
//  Real Satellite Speed
//
//  Created by Txus C on 22/6/16.
//  Copyright © 2016 Nena Wapi Corp. All rights reserved.
//

import UIKit
import CoreLocation
import Firebase
import GoogleMobileAds

class AlarmViewController: UIViewController, UITextFieldDelegate {

    @IBOutlet var alarmSwitch: UISwitch!
    @IBOutlet var speedTextBox: UITextField!
    @IBOutlet var speedUpDown: UIStepper!
    @IBOutlet var leftBorderLayoutConstraint: NSLayoutConstraint!
    @IBOutlet var rightBorderLayoutConstraint: NSLayoutConstraint!

    private var bannerView: BannerView!

    private func makeBannerView() -> BannerView {
        let banner = BannerView(adSize: AdSizeBanner)
        banner.translatesAutoresizingMaskIntoConstraints = false
        return banner
    }

    // MARK: - Actions

    @IBAction func alarmSwitchValueChangedWithSender(_ sender: UISwitch) {
        Config.sharedInstance.alarmSet = alarmSwitch.isOn
        Config.sharedInstance.saveConfig()
    }

    @IBAction func dismissKeyboardWithSender(_ sender: UITapGestureRecognizer) {
        view.endEditing(true)
    }

    @IBAction func stepperValueChangedWithSender(_ sender: UIStepper) {
        speedTextBox.text = "\(Int(speedUpDown.value))"
        Config.sharedInstance.alarmSpeed = speedTextBox.text!
        Config.sharedInstance.saveConfig()
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        addDoneButtonOnKeyboard()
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

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        leftBorderLayoutConstraint.constant  += view.bounds.width
        rightBorderLayoutConstraint.constant -= view.bounds.width

        if let alarmSpeed = Double(Config.sharedInstance.alarmSpeed), alarmSpeed > 0 {
            speedTextBox.text  = Config.sharedInstance.alarmSpeed
            speedUpDown.value  = alarmSpeed
            alarmSwitch.isOn   = Config.sharedInstance.alarmSet
        } else {
            speedTextBox.text  = "100"
            speedUpDown.value  = 100.0
            alarmSwitch.isOn   = false
            Config.sharedInstance.alarmSpeed = "100"
            Config.sharedInstance.saveConfig()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        UIView.animate(withDuration: 0.8, delay: 0.0, options: .curveEaseOut) {
            self.leftBorderLayoutConstraint.constant  -= abs(self.leftBorderLayoutConstraint.constant)
            self.view.layoutIfNeeded()
        }
        UIView.animate(withDuration: 0.8, delay: 0.0, options: .curveEaseOut) {
            self.rightBorderLayoutConstraint.constant += abs(self.rightBorderLayoutConstraint.constant)
            self.view.layoutIfNeeded()
        }
    }

    // MARK: - Keyboard toolbar

    private func addDoneButtonOnKeyboard() {
        let toolbar = UIToolbar()
        toolbar.barStyle = .default

        let cancel    = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelKeybButtonAction))
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done      = UIBarButtonItem(title: "Done",   style: .done,  target: self, action: #selector(doneKeybButtonAction))

        toolbar.items = [cancel, flexSpace, done]
        toolbar.sizeToFit()
        speedTextBox.inputAccessoryView = toolbar
    }

    // MARK: - Ad banner

    private func loadGoogleAdBanner() {
        MobileAds.shared.requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        bannerView.adUnitID = "ca-app-pub-2234749939542398/1417181869"
        bannerView.rootViewController = self
        bannerView.load(Request())
    }

    // MARK: - Keyboard delegates

    @objc private func doneKeybButtonAction() {
        speedTextBox.resignFirstResponder()

        guard let text = speedTextBox.text,
              !text.isEmpty,
              let value = Double(text),
              value > 0 else { return }

        Config.sharedInstance.alarmSpeed = text
        speedUpDown.value = value
        Config.sharedInstance.saveConfig()
    }

    @objc private func cancelKeybButtonAction() {
        speedTextBox.text = Config.sharedInstance.alarmSpeed
        speedTextBox.resignFirstResponder()
    }
}
