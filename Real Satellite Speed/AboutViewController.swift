//
//  AboutViewController.swift
//  Real Satellite Speed
//
//  Created by Txus C on 21/6/16.
//  Copyright © 2016 Nena Wapi Corp. All rights reserved.
//

import UIKit

class AboutViewController: UIViewController {

    // MARK: - UI

    private let scrollView = UIScrollView()
    private let contentStack: UIStackView = {
        let s = UIStackView()
        s.axis = .vertical
        s.alignment = .center
        s.spacing = 24
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    // App icon
    private let appIconView: UIImageView = {
        let iv = UIImageView(image: UIImage(named: "AppIcon") ?? UIImage(systemName: "speedometer"))
        iv.contentMode = .scaleAspectFit
        iv.layer.cornerRadius = 22
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iv.widthAnchor.constraint(equalToConstant: 100),
            iv.heightAnchor.constraint(equalToConstant: 100)
        ])
        return iv
    }()

    // App name + version
    private let appNameLabel: UILabel = {
        let l = UILabel()
        l.text = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? "Real Satellite Speed"
        l.font = .systemFont(ofSize: 24, weight: .bold)
        l.textColor = .white
        l.textAlignment = .center
        return l
    }()

    private let versionLabel: UILabel = {
        let l = UILabel()
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
        let build   = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
        l.text = "Version \(version) (\(build))"
        l.font = .systemFont(ofSize: 15, weight: .regular)
        l.textColor = UIColor.white.withAlphaComponent(0.7)
        l.textAlignment = .center
        return l
    }()

    // Divider
    private func makeDivider() -> UIView {
        let v = UIView()
        v.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        v.translatesAutoresizingMaskIntoConstraints = false
        v.heightAnchor.constraint(equalToConstant: 1).isActive = true
        v.widthAnchor.constraint(equalToConstant: 280).isActive = true
        return v
    }

    // Credits
    private let creditsLabel: UILabel = {
        let l = UILabel()
        l.text = "© 2016–2026 Nena Wapi Corp.\nAll rights reserved."
        l.font = .systemFont(ofSize: 13)
        l.textColor = UIColor.white.withAlphaComponent(0.6)
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()

    private let fontCreditLabel: UILabel = {
        let l = UILabel()
        l.text = "Font: Fontmaker\nIcons: icons8.com"
        l.font = .systemFont(ofSize: 12)
        l.textColor = UIColor.white.withAlphaComponent(0.5)
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }()

    // GDPR button (only shown when required)
    private lazy var privacyButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Privacy Options / GDPR"
        config.baseBackgroundColor = UIColor.white.withAlphaComponent(0.15)
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 24, bottom: 12, trailing: 24)
        let btn = UIButton(configuration: config)
        btn.addTarget(self, action: #selector(privacyButtonTapped), for: .touchUpInside)
        return btn
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0, green: 0.251, blue: 0.502, alpha: 1) // blau del projecte

        setupScrollView()
        setupContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Mostra el botó de privacitat només si UMP ho requereix
        privacyButton.isHidden = !ConsentManager.shared.isPrivacyOptionsRequired
    }

    // MARK: - Layout

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    private func setupContent() {
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 40),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -40),
            contentStack.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])

        contentStack.addArrangedSubview(appIconView)
        contentStack.addArrangedSubview(appNameLabel)
        contentStack.addArrangedSubview(versionLabel)
        contentStack.addArrangedSubview(makeDivider())
        contentStack.addArrangedSubview(privacyButton)
        contentStack.addArrangedSubview(makeDivider())
        contentStack.addArrangedSubview(creditsLabel)
        contentStack.addArrangedSubview(fontCreditLabel)
    }

    // MARK: - Actions

    @objc private func privacyButtonTapped() {
        ConsentManager.shared.presentPrivacyForm(from: self)
    }
}
