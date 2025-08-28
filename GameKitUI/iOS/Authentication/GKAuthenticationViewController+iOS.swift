#if os(iOS) || os(tvOS)

import os.log
import Foundation
import GameKit
import SwiftUI

public class GKAuthenticationViewController: UIViewController {

    let failed: (Error) -> Void
    let authenticated: (GKLocalPlayer) -> Void
    private let _loadingViewController = LoadingViewController()

    public init(failed: @escaping (Error) -> Void,
                authenticated: @escaping (GKLocalPlayer) -> Void) {
        self.failed = failed
        self.authenticated = authenticated
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.add(_loadingViewController)
        GKAuthentication.shared.authenticate { (authenticationViewController) in
            self.add(authenticationViewController)
        } failed: { (error) in
            os_log("Authentication failed %{public}@", log: OSLog.authentication, type: .error, error.localizedDescription)
            self.failed(error)
        } authenticated: { (player) in
            os_log("Player authenticated %{public}@", log: OSLog.authentication, type: .info, player.displayName)
            self.authenticated(player)
        }
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        self.removeAll()
    }
}

#endif
