//
//  Status+Extensions.swift
//  GoogleNavigationDemo
//
//  Created by Itsuki on 2026/04/30.
//

import GoogleNavigation

// MARK: - GMSRouteStatus description
// for debug print
extension GMSRouteStatus {
    var description: String {
        switch self {
        case .internalError:
            "internalError"
        case .OK:
            "OK"
        case .noRouteFound:
            "noRouteFound"
        case .networkError:
            "networkError"
        case .quotaExceeded:
            "quotaExceeded"
        case .apiKeyNotAuthorized:
            "apiKeyNotAuthorized"
        case .canceled:
            "canceled"
        case .duplicateWaypointsError:
            "duplicateWaypointsError"
        case .noWaypointsError:
            "noWaypointsError"
        case .locationUnavailable:
            "locationUnavailable"
        case .waypointError:
            "waypointError"
        case .travelModeUnsupported:
            "travelModeUnsupported"
        @unknown default:
            "unknown"
        }
    }
}
