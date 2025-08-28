import os.log
import Foundation

extension OSLog {
    private static var subsystem = "de.webblazer.GameKitUI"
    
    /// Logs the game kit authentication
    static let authentication = OSLog(subsystem: subsystem, category: "authentication")
    /// Logs the game kit invitiations
    static let invite = OSLog(subsystem: subsystem, category: "invite")
    /// Logs the game kit matchmaking
    static let matchmaking = OSLog(subsystem: subsystem, category: "matchmaking")
}
