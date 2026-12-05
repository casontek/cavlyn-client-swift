import Foundation

internal enum EventType: String, Sendable {
    case install = "INSTALL"
    case appOpen = "APP_OPEN"
    case conversion = "CONVERSION"
}
