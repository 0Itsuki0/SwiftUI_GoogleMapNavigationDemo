//
//  PermissionStatus.swift
//  GoogleNavigationDemo
//
//  Created by Itsuki on 2026/04/30.
//

import CoreLocation
import UserNotifications

struct PermissionStatus: Hashable {
    var location: CLAuthorizationStatus
    var notification: UNAuthorizationStatus
    var termsAccepted: Bool

    var allAccepted: Bool {
        (location == .authorizedAlways || location == .authorizedWhenInUse)
            && notification == .authorized
            && termsAccepted
    }
}
