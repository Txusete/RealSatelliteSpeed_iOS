//
//  AlarmViewController.swift
//  Real Satellite Speed
//

import UIKit
import GoogleMobileAds

class AlarmViewController: UIViewController {

    // MARK: - UI

    private let gradientLayer: CAGradientLayer = {
        let g = CAGradientLayer()
        g.colors = [
            UIColor(red: 0.04, green: 0.09, blue: 0.22, alpha: 1).cgColor,
            UIColor(red: 0.00, green: 0.18, blue: 0.38, alpha: 1).cgColor,
            UIColor(red: 0.01, green: 0.04, blue: 0.10, alpha: 1).cgColor
        ]
        g.locations = [0, 0.5, 1]
        return g
    }()

    /// Card principal que agrupa tota la UI, per fer l'animació d'entrada
    private let mainCard: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.07)
        v.layer.cornerRadius = 28
        v.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        v.layer.borderWidth = 1
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    // ── Secció alarma activa ──
    private let bellIcon: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "bell.fill"))
        iv.tintColor = .white
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let alarmTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Speed Alarm"
        l.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        l.textColor = .white
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let alarmSubtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Alert me when I exceed"
        l.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        l.textColor = UIColor.white.withAlphaComponent(0.5)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let alarmSwitch: UISwitch = {
        let s = UISwitch()
        s.onTintColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1)
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    // ── Separador ──
    private let separator: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    // ── Secció velocitat màxima ──
    private let speedValueLabel: UILabel = {
        let l = UILabel()
        l.text = "100"
        l.font = UIFont.monospacedDigitSystemFont(ofSize: 72, weight: .thin)
        l.textColor = .white
        l.textAlignment = .center
        l.adjustsFontSizeToFitWidth = true
        l.minimumScaleFactor = 0.5
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let speedUnitLabel: UILabel = {
        let l = UILabel()
        l.text = "km/h"
        l.font = UIFont.systemFont(ofSize: 16, weight: .light)
        l.textColor = UIColor.white.withAlphaComponent(0.5)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let minusButton: UIButton = {
        var cfg = UIButton.Configuration.filled()
        cfg.image = UIImage(systemName: "minus")
        cfg.baseBackgroundColor = UIColor.white.withAlphaComponent(0.12)
        cfg.baseForegroundColor = .white
        cfg.cornerStyle = .capsule
        let b = UIButton(configuration: cfg)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let plusButton: UIButton = {
        var cfg = UIButton.Configuration.filled()
        cfg.image = UIImage(systemName: "plus")
        cfg.baseBackgroundColor = UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1)
        cfg.baseForegroundColor = .white
        cfg.cornerStyle = .capsule
        let b = UIButton(configuration: cfg)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    // ── Stepper ocult (manté la lògica de valor) ──
    private let speedStepper: UIStepper = {
        let s = UIStepper()
        s.minimumValue = 1
        s.maximumValue = 500
        s.stepValue = 1
        s.isHidden = true
        return s
    }()

    // ── TextField ocult (compatibilitat amb codi existent) ──
    private let speedTextBox: UITextField = {
        let tf = UITextField()
        tf.isHidden = true
        tf.keyboardType = .numberPad
        return tf
    }()

    // MARK: - Ad banner
    private var bannerView: BannerView!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupGradient()
        setupLayout()
        setupActions()
        addDoneButtonOnKeyboard()
        setupBannerPosition()

        if Config.sharedInstance.productionMode {
            loadGoogleAdBanner()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadValues()
        animateCardIn()
    }

    // MARK: - Setup

    private func setupGradient() {
        view.backgroundColor = .black
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func setupLayout() {
        view.addSubview(mainCard)

        // Icona + títol (fila horitzontal)
        let headerStack = UIStackView(arrangedSubviews: [bellIcon, alarmTitleLabel])
        headerStack.axis = .horizontal
        headerStack.spacing = 10
        headerStack.alignment = .center
        headerStack.translatesAutoresizingMaskIntoConstraints = false

        // Switch + subtítol (fila horitzontal)
        let switchRow = UIStackView(arrangedSubviews: [alarmSubtitleLabel, alarmSwitch])
        switchRow.axis = .horizontal
        switchRow.spacing = 12
        switchRow.alignment = .center
        switchRow.translatesAutoresizingMaskIntoConstraints = false

        // Botons +/- flanquejant el valor
        let controlRow = UIStackView(arrangedSubviews: [minusButton, speedValueLabel, plusButton])
        controlRow.axis = .horizontal
        controlRow.spacing = 20
        controlRow.alignment = .center
        controlRow.distribution = .fill
        controlRow.translatesAutoresizingMaskIntoConstraints = false

        // Stack vertical principal dins la card
        let mainStack = UIStackView(arrangedSubviews: [
            headerStack,
            switchRow,
            separator,
            speedUnitLabel,
            controlRow
        ])
        mainStack.axis = .vertical
        mainStack.spacing = 20
        mainStack.alignment = .center
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        // Separador a ample complet
        mainStack.setCustomSpacing(24, after: switchRow)
        mainStack.setCustomSpacing(4,  after: separator)
        mainStack.setCustomSpacing(16, after: speedUnitLabel)

        mainCard.addSubview(mainStack)

        NSLayoutConstraint.activate([
            // Card: centrada verticalment, marges horitzontals
            mainCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            mainCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            mainCard.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -30),

            // Stack dins la card
            mainStack.topAnchor.constraint(equalTo: mainCard.topAnchor, constant: 28),
            mainStack.bottomAnchor.constraint(equalTo: mainCard.bottomAnchor, constant: -28),
            mainStack.leadingAnchor.constraint(equalTo: mainCard.leadingAnchor, constant: 24),
            mainStack.trailingAnchor.constraint(equalTo: mainCard.trailingAnchor, constant: -24),

            // Icona
            bellIcon.widthAnchor.constraint(equalToConstant: 26),
            bellIcon.heightAnchor.constraint(equalToConstant: 26),

            // Separador
            separator.heightAnchor.constraint(equalToConstant: 1),
            separator.widthAnchor.constraint(equalTo: mainStack.widthAnchor),

            // Botons
            minusButton.widthAnchor.constraint(equalToConstant: 52),
            minusButton.heightAnchor.constraint(equalToConstant: 52),
            plusButton.widthAnchor.constraint(equalToConstant: 52),
            plusButton.heightAnchor.constraint(equalToConstant: 52),

            // Número de velocitat
            speedValueLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 120),
        ])
    }

    private func setupActions() {
        alarmSwitch.addTarget(self, action: #selector(alarmSwitchChanged), for: .valueChanged)
        minusButton.addTarget(self, action: #selector(minusTapped), for: .touchUpInside)
        plusButton.addTarget(self, action: #selector(plusTapped), for: .touchUpInside)

        // Tap al número obre el teclat
        let tap = UITapGestureRecognizer(target: self, action: #selector(speedValueTapped))
        speedValueLabel.isUserInteractionEnabled = true
        speedValueLabel.addGestureRecognizer(tap)

        // Tap fora tanca el teclat
        let bgTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(bgTap)
    }

    private func setupBannerPosition() {
        bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bannerView)
        NSLayoutConstraint.activate([
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    // MARK: - Animació d'entrada

    private func animateCardIn() {
        mainCard.transform = CGAffineTransform(translationX: 0, y: 60)
        mainCard.alpha = 0
        UIView.animate(withDuration: 0.55, delay: 0, usingSpringWithDamping: 0.82,
                       initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.mainCard.transform = .identity
            self.mainCard.alpha = 1
        }
    }

    // MARK: - Lògica

    private func loadValues() {
        let alarmSpeed = Double(Config.sharedInstance.alarmSpeed) ?? 100
        let safeSpeed  = alarmSpeed > 0 ? alarmSpeed : 100
        speedStepper.value   = safeSpeed
        speedValueLabel.text = "\(Int(safeSpeed))"
        alarmSwitch.isOn     = Config.sharedInstance.alarmSet
        updateSpeedUnitLabel()
    }

    private func updateSpeedUnitLabel() {
        let units = ["km/h", "mph", "m/s"]
        speedUnitLabel.text = units[Config.sharedInstance.unitSelected]
    }

    private func commitSpeedValue(_ value: Double) {
        let safe = max(1, min(500, value))
        speedStepper.value            = safe
        speedValueLabel.text          = "\(Int(safe))"
        Config.sharedInstance.alarmSpeed = "\(Int(safe))"
        Config.sharedInstance.saveConfig()
        animateValueChange()
    }

    private func animateValueChange() {
        UIView.animateKeyframes(withDuration: 0.25, delay: 0, options: []) {
            UIView.addKeyframe(withRelativeStartTime: 0,   relativeDuration: 0.5) {
                self.speedValueLabel.transform = CGAffineTransform(scaleX: 1.08, y: 1.08)
            }
            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) {
                self.speedValueLabel.transform = .identity
            }
        }
    }

    // MARK: - Actions

    @objc private func alarmSwitchChanged() {
        Config.sharedInstance.alarmSet = alarmSwitch.isOn
        Config.sharedInstance.saveConfig()

        // Anima la icona de campana
        UIView.animate(withDuration: 0.15, animations: {
            self.bellIcon.transform = CGAffineTransform(scaleX: 1.25, y: 1.25)
            self.bellIcon.tintColor = self.alarmSwitch.isOn
                ? UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1) : .white
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                self.bellIcon.transform = .identity
            }
        }
    }

    @objc private func minusTapped() {
        commitSpeedValue(speedStepper.value - speedStepper.stepValue)
    }

    @objc private func plusTapped() {
        commitSpeedValue(speedStepper.value + speedStepper.stepValue)
    }

    @objc private func speedValueTapped() {
        // Mostra el textField ocult per editar amb teclat
        view.addSubview(speedTextBox)
        speedTextBox.text = "\(Int(speedStepper.value))"
        speedTextBox.becomeFirstResponder()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    // MARK: - Keyboard toolbar

    private func addDoneButtonOnKeyboard() {
        let toolbar = UIToolbar()
        toolbar.barStyle = .default
        let cancel    = UIBarButtonItem(title: "Cancel", style: .plain,
                                        target: self, action: #selector(cancelKeybButtonAction))
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done      = UIBarButtonItem(title: "Done", style: .done,
                                        target: self, action: #selector(doneKeybButtonAction))
        toolbar.items = [cancel, flexSpace, done]
        toolbar.sizeToFit()
        speedTextBox.inputAccessoryView = toolbar
    }

    @objc private func doneKeybButtonAction() {
        speedTextBox.resignFirstResponder()
        guard let text = speedTextBox.text,
              let value = Double(text), value > 0 else { return }
        commitSpeedValue(value)
    }

    @objc private func cancelKeybButtonAction() {
        speedTextBox.resignFirstResponder()
    }

    // MARK: - Ad banner

    private func loadGoogleAdBanner() {
        MobileAds.shared.requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        bannerView.adUnitID = "ca-app-pub-2234749939542398/1417181869"
        bannerView.rootViewController = self
        bannerView.load(Request())
    }
}
