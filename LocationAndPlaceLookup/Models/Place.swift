//
//  Place.swift
//  LocationAndPlaceLookup
//
//  Created by Ron Lemire on 10/27/25.
//

import Foundation
import MapKit
import Contacts
/*
 Reverse geocoding is the process of converting a location as described by geographic coordinates (latitude, longitude) to a human-readable address or place name. It is the opposite of forward geocoding (often referred to as address geocoding or simply "geocoding"), hence the term reverse. Reverse geocoding permits the identification of nearby street addresses, places, and/or areal subdivisions such as neighbourhoods, county, state, or country. Combined with geocoding and routing services, reverse geocoding is a critical component of mobile location-based services and Enhanced 911 to convert a coordinate obtained by GPS to a readable street address which is easier to understand by the end user, but not necessarily with a better accuracy.
 
 The CLLocationManager object reports locations as a latitude/longitude pair. While these values uniquely represent any location on the planet, they are not values that users immediately associate with the location. Users are more familiar with names that describe a location, such as street names or city names. The CLGeocoder class lets you convert between geographic coordinates and the user-friendly names associated with that location. You can convert from either a latitude/longitude pair to a user friendly place name, or the other way around.
 
 MKMapItem - A map item includes a geographic location and any interesting data that might apply to that location, such as the address at that location and the name of a business at that address. You can also create a special MKMapItem object representing the user’s location.
 */

struct Place: Identifiable {
    let id = UUID().uuidString
    public var mapItem: MKMapItem // coordinates
    
    init(mapItem: MKMapItem) {
        self.mapItem = mapItem
    }
    
    // Initialize a place from just coordinates.
    // CLLocationManager object reports locations as a latitude/longitude pair.
    // MKMapItem includes geographic locations i.e. coordinates.
    // MKPlacemark is a user-friendly description of a location on the map i.e. place name.
    init(location: CLLocation) async {
        let geocoder = CLGeocoder()
        do {
            // reverseGeocoding means coordinates -> address or place name.
            // mapItem means coordinates.
            // geocoding means place name -> coordinates.
            // placemark means place name.
            guard let placemark = try await geocoder.reverseGeocodeLocation(location).first else { // location (coordinates) to placemark (place name)
                self.init(mapItem: MKMapItem())
                return
            }
//            print("placemark")
//            print(placemark)
            let mapItem = MKMapItem(placemark: MKPlacemark(placemark: placemark)) // placemark (place name) to mapItem (coordinates)
//            print("mapItem")
//            print(mapItem)
            self.init(mapItem: mapItem)
        } catch {
            print("GEOCODING ERROR: \(error.localizedDescription)")
            self.init(mapItem: MKMapItem()  )
        }
    }
    
    var name: String {
        self.mapItem.name ?? ""
    }
    
    var latitude: CLLocationDegrees {
        self.mapItem.placemark.coordinate.latitude
    }
    
    var longitude: Double {
        self.mapItem.placemark.coordinate.longitude
    }
    
    var address: String {
        // Make sure you import Contacts to use "CN" structures
        let postalAddress = mapItem.placemark.postalAddress ?? CNPostalAddress()
        // Get String that is a multiline formatted postal address
        var address = CNPostalAddressFormatter().string(from: postalAddress)
        // Remove line feeds from multiline String above
        address = address.replacingOccurrences(of: "\n", with: ", ")
        
        return address
    }
    
    /*
    var address: String {
        let placemark = self.mapItem.placemark
        var cityAndState = ""
        var address = ""
        
        cityAndState = placemark.locality ?? ""
        if let state = placemark.administrativeArea {
            // Show either state or city, state
            cityAndState = cityAndState.isEmpty ? state : "\(cityAndState), \(state)"
        }
        
        address = placemark.subThoroughfare ?? "" // address
        if let street = placemark.thoroughfare {
            // Just show the stree unless there is a street #, then add space + street
            address = address.isEmpty ? street : "\(address) \(street)"
        }
        
        if address.trimmingCharacters(in: .whitespaces).isEmpty && !cityAndState.isEmpty {
            address = cityAndState
        } else {
            address = cityAndState.isEmpty ? address : "\(address), \(cityAndState)"
        }
        
        return address
    }
     */
}
