//
//  NavigationManager.swift
//  GoogleNavigationDemo
//
//  Created by Itsuki on 2026/04/30.
//

import SwiftUI
import CoreLocation
import GoogleNavigation

// MARK: - NavigationManager
@Observable
class NavigationManager: NSObject {
    private(set) var navigating: Bool = false
    private(set) var selectedMarker: GMSMarker?
    private(set) var mapView: GMSMapView?

    private(set) var permissionStatus: PermissionStatus = .init(
        location: .notDetermined,
        notification: .notDetermined,
        termsAccepted: false
    )

    private let locationManager = CLLocationManager()
    private let notificationCenter = UNUserNotificationCenter.current()

    private var lastLocation: CLLocation?

    private let termsAndConditionsOptions =
        GMSNavigationTermsAndConditionsOptions(companyName: "Itsuki's World")

    override init() {
        super.init()
        self.locationManager.delegate = self
        self.notificationCenter.delegate = self

        let location = self.locationManager.authorizationStatus
        let termsAccepted =
            GMSNavigationServices.areTermsAndConditionsAccepted()
        if location == .authorizedAlways || location == .authorizedWhenInUse {
            self.locationManager.requestLocation()
        }
        self.permissionStatus.location = location
        self.permissionStatus.termsAccepted = termsAccepted
        Task {
            let notification = await self.notificationCenter
                .notificationSettings().authorizationStatus
            self.permissionStatus.notification = notification
        }

        initMapView()
        updateMapView()
    }

    // MARK: - GMSMapView set up
    private func initMapView() {
        guard self.permissionStatus.allAccepted else { return }
        let mapView = GMSMapView()
        mapView.settings.compassButton = true
        mapView.settings.isRecenterButtonEnabled = false
        mapView.settings.scrollGestures = true
        mapView.settings.zoomGestures = true
        mapView.settings.rotateGestures = true

        mapView.isNavigationEnabled = true
        mapView.isMyLocationEnabled = true
        mapView.isTrafficEnabled = false

        // won't show up unless isGuidanceActive is set to true
        mapView.settings.isNavigationHeaderEnabled = true
        mapView.settings.isNavigationFooterEnabled = true
        mapView.settings.navigationHeaderPrimaryBackgroundColor = .blue
        mapView.settings.navigationHeaderSecondaryBackgroundColor = .red

        mapView.delegate = self
        self.mapView = mapView
    }

    private func updateMapView() {
        if mapView == nil {
            self.initMapView()
        }
        guard let mapView else { return }
        let location = self.lastLocation ?? mapView.myLocation
        if let location {
            self.mapView?.camera = .init(target: location.coordinate, zoom: 18)
        }

        mapView.backgroundColor = .white
        mapView.tintColor = .red
        mapView.mapType = .normal
    }

    // MARK: - Request for permission
    // 1. Google Navigation terms and condition (need to be accepted before setting isNavigationEnabled to true on map view
    // 2. location permission (authorizedAlways needed for background guidance)
    // 3. push notification: only needed if enabling background guidance
    func requestNecessaryPermissions() {
        Task {
            // Authorize alert notifications for background guidance
            let accepted = await withCheckedContinuation { continuation in
                GMSNavigationServices.showTermsAndConditionsDialogIfNeeded(
                    with: termsAndConditionsOptions,
                    callback: {
                        continuation.resume(returning: $0)
                    }
                )
            }

            if !accepted {
                self.permissionStatus.termsAccepted = accepted
                return
            }

            // Authorize location services
            // permission status will be delivered to the delegate function
            // To call this method, both NSLocationAlwaysUsageDescription and NSLocationWhenInUseUsageDescription keys must be present in Info.plist file.
            self.locationManager.requestAlwaysAuthorization()

            do {
                try await self.notificationCenter.requestAuthorization(
                    options: [.alert, .sound])
            } catch (let error) {
                print(error)
            }
            let notification = await self.notificationCenter
                .notificationSettings().authorizationStatus
            self.permissionStatus.notification = notification

            self.initMapView()
            self.updateMapView()
        }
    }

    // MARK: - Navigation related functions
    func startNavigation(
        to destinations: [GMSNavigationWaypoint],
        with options: NavigationOptions = .init()
    ) {
        guard let mapView else { return }

        mapView.isNavigationEnabled = true
        mapView.travelMode = options.travelMode
        mapView.navigator?.avoidsTolls = options.avoidsTolls
        mapView.navigator?.avoidsHighways = options.avoidsHighways
        mapView.camera = .camera(withTarget: mapView.camera.target, zoom: 15)
        mapView.followingZoomLevel = 20

        // prevent the screen from dimming or turning off while navigating
        UIApplication.shared.isIdleTimerDisabled = true

        mapView.navigator?.setDestinations(
            destinations,
            callback: { routeStatus in
                print("Navigation Started: \(routeStatus.description)")

                if routeStatus != .OK {
                    return
                }

                self.navigating = true

                // MARK: - IMPORTANT
                // 1. Setting `isGuidanceActive` to true *seems* to (?) requires FULL location access, ie: authorizedAlways.
                // If we only have authorizedWhenInUse access and try to  set `isGuidanceActive` to true:
                // App Crash with: EXC_BAD_ACCESS (code=2, address=0x2800000)
                // Even when setting to `authorizedAlways`, still crashes sometimes...
                //
                // This problem has nothing to do with
                // - the thread: Tried both explicit main and background
                // - Device: Crash on Both simulator and real device.
                //
                // 2. background mode > location updates required.
                // Otherwise: App Crashes with Thread 1: "Invalid parameter not satisfying: !stayUp || CLClientIsBackgroundable(internal->fClient) || _CFMZEnabled()"
                //
                // mapView.navigator?.audioDeviceType = .builtInOnly
                // mapView.navigator?.voiceGuidance = .alertsAndGuidance
                if self.permissionStatus.location == .authorizedAlways {
                    mapView.navigator?.isGuidanceActive = true
                    mapView.navigator?.stopGuidanceAtArrival = true
                }
                mapView.locationSimulator?
                    .simulateLocationsAlongExistingRoute()
                mapView.cameraMode = options.cameraMode
                mapView.followingPerspective = options.perspective
            }
        )
    }

    func stopNavigation() {
        UIApplication.shared.isIdleTimerDisabled = false
        mapView?.navigator?.clearDestinations()
        self.navigating = false
        self.mapView?.selectedMarker = nil
        self.selectedMarker = nil
    }
}

// MARK: - NavigationManager + UNUserNotificationCenterDelegate
// for showing notification (alerts) for background guidance
extension NavigationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [[.badge, .banner, .list, .sound]]
    }
}

// MARK: - NavigationManager + UNUserNotificationCenterDelegate
// for watching for auth status change and getting the result of location request
extension NavigationManager: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        self.permissionStatus.location = manager.authorizationStatus
        self.initMapView()
        self.updateMapView()
        if self.permissionStatus.location == .authorizedAlways
            || self.permissionStatus.location == .authorizedWhenInUse
        {
            self.locationManager.requestLocation()
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        self.lastLocation = locations.first
        if self.mapView == nil {
            return
        }
        if let first = locations.first {
            self.mapView?.camera = .init(target: first.coordinate, zoom: 18)
        }
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: any Error
    ) {
        print("\(#function): \(error)")
    }
}

// MARK: - NavigationManager + GMSMapViewDelegate
// for creating markers and handling marker tapped
extension NavigationManager: GMSMapViewDelegate {
    func mapView(
        _ mapView: GMSMapView,
        didTapAt coordinate: CLLocationCoordinate2D
    ) {
        let marker = GMSMarker(position: coordinate)
        marker.map = self.mapView
        marker.title = "Destination"
        marker.tracksInfoWindowChanges = true
        marker.infoWindowAnchor = CGPoint(x: 0.5, y: 0.5)
    }

    func mapView(_ mapView: GMSMapView, didTap marker: GMSMarker) -> Bool {
        self.selectedMarker = marker
        // return false so that the SDK can highlight the marker (perform the default selection behavior)
        return false
    }
}
