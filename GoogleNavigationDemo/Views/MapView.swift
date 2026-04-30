//
//  MapView.swift
//  GoogleNavigationDemo
//
//  Created by Itsuki on 2026/04/30.
//

import GoogleNavigation
import SwiftUI

struct MapView: UIViewRepresentable {
    init(mapView: GMSMapView) {
        self.mapView = mapView
    }

    var mapView: GMSMapView

    func makeUIView(context: Context) -> GMSMapView {

        return mapView
    }

    func updateUIView(_ uiView: GMSMapView, context: Context) {}
}
