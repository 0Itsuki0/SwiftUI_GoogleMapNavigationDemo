//
//  NavigationOptions.swift
//  GoogleNavigationDemo
//
//  Created by Itsuki on 2026/04/30.
//

import GoogleNavigation

struct NavigationOptions {
    // The mode of the camera which determines its behavior when the navigationEnabled property is set
    var cameraMode: GMSNavigationCameraMode = .following
    var perspective: GMSNavigationCameraPerspective = .topDownNorthUp
    var travelMode: GMSNavigationTravelMode = .driving
    var avoidsTolls: Bool = false
    var avoidsHighways: Bool = false
}
