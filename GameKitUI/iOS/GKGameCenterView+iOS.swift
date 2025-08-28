#if os(iOS) || os(tvOS)

import Foundation
import GameKit
import SwiftUI

public struct GKGameCenterView: UIViewControllerRepresentable {

    let viewController: GKGameCenterViewController

    public init(viewController: GKGameCenterViewController = GKGameCenterViewController()) {
        self.viewController = viewController
    }

    public func makeUIViewController(context: Context) -> GKGameCenterViewController {
        let gkVC = viewController
        gkVC.gameCenterDelegate = context.coordinator
        return gkVC
    }

    public func updateUIViewController(_ uiViewController: GKGameCenterViewController, context: Context) {
        return
    }

    public func makeCoordinator() -> GKCoordinator {
        return GKCoordinator(self)
    }
}

public class GKCoordinator: NSObject, GKGameCenterControllerDelegate {
    var view: GKGameCenterView

    init(_ gkView: GKGameCenterView) {
        self.view = gkView
    }

    public func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
        gameCenterViewController.dismiss(animated: true, completion: nil)
    }
}

#endif
