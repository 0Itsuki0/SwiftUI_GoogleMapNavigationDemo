//
//  GoogleNavigationApp.swift
//  GoogleNavigation
//
//  Created by Itsuki on 2026/04/30.
//

import SwiftUI
import GoogleMaps
import GoogleNavigation

let API_KEY = "<YOUR_API_KEY>"

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication
            .LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        GMSServices.provideAPIKey(API_KEY)
        return true
    }
}

@main
struct GoogleNavigationApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
