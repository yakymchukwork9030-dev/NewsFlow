//
//  SafariView.swift
//  NewsFlow
//
//  Created by Maksym Yakymchuk on 06.12.2026.
//

import SwiftUI
import SafariServices

@MainActor
struct SafariView: UIViewControllerRepresentable {

    let url: URL

    @Environment(\.dismiss)
    private var dismiss

    func makeUIViewController(context: Context) -> SFSafariViewController {

        let controller = SFSafariViewController(url: url)

        controller.delegate = context.coordinator
        controller.dismissButtonStyle = .done

        return controller
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController,context: Context) {}

    // MARK: - Coordinator

    func makeCoordinator() -> Coordinator { Coordinator { dismiss()}
    }

    @MainActor
    final class Coordinator: NSObject, SFSafariViewControllerDelegate {

        private let onDismiss: () -> Void

        init(onDismiss: @escaping () -> Void) {
            self.onDismiss = onDismiss
        }

        func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
            onDismiss()
        }
    }
}
