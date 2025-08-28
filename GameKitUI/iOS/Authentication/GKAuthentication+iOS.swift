#if os(iOS) || os(tvOS)

import os.log
import Combine
import Foundation
import GameKit

public final class GKAuthentication: NSObject, GKLocalPlayerListener {

    public static let shared = GKAuthentication()
    
    private override init() {
        self.isAuthenticated.value = GKLocalPlayer.local.isAuthenticated
        super.init()
        // Setup internal observer for GameKit authentication changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(GKAuthentication.authenticationChanged),
            name: Notification.Name.GKPlayerAuthenticationDidChangeNotificationName,
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private(set) var authenticationError: Error?
    private(set) public var isAuthenticated = CurrentValueSubject<Bool, Never>(false)
    
    @objc fileprivate func authenticationChanged() {
        self.isAuthenticated.value = GKLocalPlayer.local.isAuthenticated
    }
    
    public func authenticate(authenticationViewController: @escaping (UIViewController) -> Void,
                             failed: @escaping (Error) -> Void,
                             authenticated: @escaping (GKLocalPlayer) -> Void) {
        
        if GKLocalPlayer.local.isAuthenticated {
            authenticated(GKLocalPlayer.local)
            return
        }
        
        if let authenticationError = self.authenticationError {
            failed(authenticationError)
            return
        }
        
        GKLocalPlayer.local.authenticateHandler = { viewController, error in

            if GKLocalPlayer.local.isAuthenticated {
                authenticated(GKLocalPlayer.local)
                return
            }

            if let error = error {
                os_log("Authentication failed %{public}@", log: OSLog.authentication, type: .error, error.localizedDescription)
                self.authenticationError = error
                failed(error)
                return
            }
            authenticationViewController(viewController!)
        }
    }
}

#endif
