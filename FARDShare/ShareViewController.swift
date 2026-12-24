//
//  ShareViewController.swift
//  FARDShare
//

import SwiftUI
import UIKit

/// The first thing iOS opens when the user picks FARD in the share sheet.
/// Share extensions still start from UIKit, so this only shows our SwiftUI
/// screen and tells iOS when we are done.
final class ShareViewController: UIViewController {
    private let viewModel = ShareViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        view.backgroundColor = UIColor(ShareColors.background)
        showShareView()

        let items = (extensionContext?.inputItems ?? []).compactMap { $0 as? NSExtensionItem }
        Task { await viewModel.load(items) }
    }

    private func showShareView() {
        let shareView = ShareView(
            viewModel: viewModel,
            onCancel: { [weak self] in
                self?.extensionContext?.cancelRequest(withError: CocoaError(.userCancelled))
            },
            onFinish: { [weak self] in
                self?.extensionContext?.completeRequest(returningItems: nil)
            }
        )
        // Arabic only, like the app: always right-to-left.
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.locale, Locale(identifier: "ar"))

        let host = UIHostingController(rootView: shareView)
        addChild(host)
        host.view.frame = view.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(host.view)
        host.didMove(toParent: self)
    }
}
