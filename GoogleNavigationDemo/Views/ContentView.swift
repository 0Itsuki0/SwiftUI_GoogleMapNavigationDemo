//
//  ContentView.swift
//  GoogleNavigation
//
//  Created by Itsuki on 2026/04/30.
//

import GoogleNavigation
import SwiftUI

struct ContentView: View {
    @State private var manager = NavigationManager()

    var body: some View {
        VStack {
            // NOTE: make sure permission are granted (specifically, Google Navigation terms and conditions accepted) before showing maps
            // otherwise, we will get the warning: The Google Navigation terms and conditions dialog must be shown to the user and accepted before navigation features can be used. See the showTermsAndConditionsDialogIfNeededWithCallback method of GMSNavigationServices.
            if manager.permissionStatus.allAccepted,
                let mapView = manager.mapView
            {
                MapView(mapView: mapView)
                    .ignoresSafeArea()
                    .overlay(
                        alignment: .topTrailing,
                        content: {
                            if let marker = self.manager.selectedMarker {
                                Button(
                                    action: {
                                        if manager.navigating {
                                            manager.stopNavigation()
                                            return
                                        }
                                        guard
                                            let waypoint =
                                                GMSNavigationWaypoint(
                                                    location: marker.position,
                                                    title: marker.title
                                                        ?? "Destination"
                                                )
                                        else {
                                            return
                                        }
                                        manager.startNavigation(to: [waypoint])
                                    },
                                    label: {
                                        Text(
                                            manager.navigating
                                                ? "Stop" : "Navigate"
                                        )
                                    }
                                )
                                .buttonStyle(.glassProminent)
                                .padding()
                            }
                        }
                    )
            } else {
                Button(
                    action: {
                        manager.requestNecessaryPermissions()
                    },
                    label: {
                        Text("Grant Permission")
                    }
                )
                .buttonStyle(.glassProminent)
            }
        }
        .id(self.manager.permissionStatus)
    }
}
