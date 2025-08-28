#if os(iOS) || os(tvOS)

import Foundation
import GameKit
import SwiftUI

public struct GKAuthenticationView: UIViewControllerRepresentable {

    private let failed: ((Error) -> Void)
    private let authenticated: ((GKPlayer) -> Void)

    public init(failed: @escaping ((Error) -> Void),
                authenticated: @escaping ((GKPlayer) -> Void)) {
        self.failed = failed
        self.authenticated = authenticated
    }

    public func makeUIViewController(
        context: UIViewControllerRepresentableContext<GKAuthenticationView>) -> GKAuthenticationViewController {
        let authenticationViewController = GKAuthenticationViewController { (failed) in
            self.failed(failed)
        } authenticated: { (player) in
            self.authenticated(player)
        }
        return authenticationViewController
    }

    public func updateUIViewController(
        _ uiViewController: GKAuthenticationViewController,
        context: UIViewControllerRepresentableContext<GKAuthenticationView>) {
    }
}

#endif
