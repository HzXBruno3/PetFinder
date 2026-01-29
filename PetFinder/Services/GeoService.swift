//
//  GeoService.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 22/01/2026.
//

import Foundation
import CoreLocation

struct UserLocation {
    let latitude: Double
    let longitude: Double
    let city: String
}

final class GeoService: NSObject, CLLocationManagerDelegate {
    static let shared = GeoService()
    private let locationManager = CLLocationManager()
    private var locationContinuation: CheckedContinuation<UserLocation?, Never>?
    
    private override init() {
        super.init()
        locationManager.delegate = self
    }
    
    func getCurrentLocation() async -> UserLocation? {
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        return await withCheckedContinuation { continuation in
            self.locationContinuation = continuation
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else {
            locationContinuation?.resume(returning: nil)
            locationContinuation = nil
            return
        }
        // Reverse geocode para obter cidade
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { placemarks, _ in
            let city = placemarks?.first?.locality ?? ""
            let userLocation = UserLocation(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude, city: city)
            self.locationContinuation?.resume(returning: userLocation)
            self.locationContinuation = nil
        }
        locationManager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        locationContinuation?.resume(returning: nil)
        locationContinuation = nil
    }
}
