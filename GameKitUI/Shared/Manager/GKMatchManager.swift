import os.log
import Combine
import Foundation
import GameKit
import SwiftUI

public final class GKMatchManager: NSObject {
    
    public static let shared = GKMatchManager()
    
    private override init() {
        super.init()
        
        NotificationCenter.default.addObserver(
            forName: Notification.Name("GKAcceptedGameInvite"),
            object: nil,
            queue: nil)
        { notification in
            self.invite.send(Invite.needsToAuthenticate)
        }
        
        NotificationCenter.default.addObserver(
            forName: Notification.Name("GKPlayerAuthenticationDidChangeNotificationName"),
            object: nil,
            queue: nil)
        { notification in
            self.localPlayer.send(GKLocalPlayer.local)
        }
        
        NotificationCenter.default.addObserver(
            forName: Notification.Name("GKPlayerDidChangeNotificationName"),
            object: nil,
            queue: nil)
        { notification in
            self.localPlayer.send(GKLocalPlayer.local)
        }
        GKLocalPlayer.local.register(self)
    }
    
    private(set) public var localPlayer = CurrentValueSubject<GKLocalPlayer, Never>(GKLocalPlayer.local)
    private(set) public var match = CurrentValueSubject<Match, Never>(Match.zero)
    private(set) public var invite = CurrentValueSubject<Invite, Never>(Invite.zero)
    
    private var canceled: () -> Void = {}
    private var failed: (Error) -> Void = { _ in }
    private var started: (GKMatch) -> Void = { _ in }
    
    internal func createInvite(invite: GKInvite,
                                 canceled: @escaping () -> Void,
                                 failed: @escaping (Error) -> Void,
                                 started: @escaping (GKMatch) -> Void) -> GKMatchmakerViewController? {
        self.canceled = canceled
        self.failed = failed
        self.started = started
        
        guard GKLocalPlayer.local.isAuthenticated,
              let matchmakerViewController = GKMatchmakerViewController(invite: invite) else {
            GKMatchmaker.shared().cancel()
            canceled()
            return nil
        }
        
        matchmakerViewController.matchmakerDelegate = self
        return matchmakerViewController
    }

    internal func createMatchmaker(invite: GKInvite) -> GKMatchmakerViewController? {
        guard GKLocalPlayer.local.isAuthenticated,
              let matchmakerViewController = GKMatchmakerViewController(invite: invite) else {
            GKMatchmaker.shared().cancel()
            return nil
        }
        
        matchmakerViewController.matchmakerDelegate = self
        return matchmakerViewController
    }
    
    internal func createMatchmaker(request: GKMatchRequest,
                                 canceled: @escaping () -> Void,
                                 failed: @escaping (Error) -> Void,
                                 started: @escaping (GKMatch) -> Void) -> GKMatchmakerViewController? {
        self.canceled = canceled
        self.failed = failed
        self.started = started
        guard GKLocalPlayer.local.isAuthenticated,
              let matchmakerViewController = GKMatchmakerViewController(matchRequest: request) else {
            GKMatchmaker.shared().cancel()
            canceled()
            return nil
        }
        
        matchmakerViewController.matchmakerDelegate = self
        return matchmakerViewController
    }
    
    public func cancel() {
        GKMatchmaker.shared().cancel()
        self.invite.send(Invite.zero)
        self.match.send(Match.zero)
    }
}

#if os(iOS) || os(tvOS)

extension GKMatchManager: GKMatchmakerViewControllerDelegate {

    public func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFind match: GKMatch) {
        viewController.dismiss(
            animated: true,
            completion: {
                os_log("Matchmaking successful!", log: OSLog.matchmaking, type: .info)
                self.match.send(Match(gkMatch: match))
                self.started(match)
                viewController.remove()
        })
    }
    
    public func matchmakerViewControllerWasCancelled(_ viewController: GKMatchmakerViewController) {
        viewController.dismiss(
            animated: true,
            completion: {
                os_log("Matchmaking cancelled!", log: OSLog.matchmaking, type: .error)
                self.invite.send(Invite.zero)
                self.match.send(Match.zero)
                self.canceled()
                viewController.remove()
        })
    }
    
    public func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFailWithError error: Error) {
        viewController.dismiss(
            animated: true,
            completion: {
                os_log("Matchmaking failed: %{public}@", log: OSLog.matchmaking, type: .error, error.localizedDescription)
                self.invite.send(Invite.zero)
                self.match.send(Match.zero)
                self.failed(error)
                viewController.remove()
        })
    }
}

#elseif os(macOS)

extension GKMatchManager: GKMatchmakerViewControllerDelegate {

    public func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFind match: GKMatch) {
        viewController.dismiss(self)
        os_log("Matchmaking successful!", log: OSLog.matchmaking, type: .info)
        self.match.send(Match(gkMatch: match))
        self.started(match)
    }
    
    public func matchmakerViewControllerWasCancelled(_ viewController: GKMatchmakerViewController) {
        viewController.dismiss(self)
        os_log("Matchmaking cancelled!", log: OSLog.matchmaking, type: .error)
        self.invite.send(Invite.zero)
        self.match.send(Match.zero)
        self.canceled()
    }
    
    public func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFailWithError error: Error) {
        viewController.dismiss(self)
        os_log("Matchmaking failed: %{public}@", log: OSLog.matchmaking, type: .error, error.localizedDescription)
        self.invite.send(Invite.zero)
        self.match.send(Match.zero)
        self.failed(error)
    }
}

#endif

extension GKMatchManager: GKLocalPlayerListener {
    
    public func player(_ player: GKPlayer,
                didAccept invite: GKInvite) {
        os_log("Player invited: %{public}@", log: OSLog.invite, type: .info, invite)
        self.invite.send(Invite(gkInvite: invite))
    }
}
