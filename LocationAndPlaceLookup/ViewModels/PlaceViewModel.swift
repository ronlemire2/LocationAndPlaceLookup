//
//  PlaceViewModel.swift
//  LocationAndPlaceLookup
//
//  Created by Ron Lemire on 10/27/25.
//

import Foundation
import MapKit

@MainActor
@Observable
class PlaceViewModel {
    var places: [Place] = []
    
    func search(text: String, region: MKCoordinateRegion) async throws {
        // Create a search request
        let searchRequest = MKLocalSearch.Request()
        // Pass in search text to the request
        searchRequest.naturalLanguageQuery = text
        // Establish a search region
        searchRequest.region = region
        // Now create the search object that performs the search
        let search = MKLocalSearch(request: searchRequest)
        // Run the search
        let response = try await search.start()
        if response.mapItems.isEmpty {
            throw NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "!? No locations found"])
        }
        self.places = response.mapItems.map(Place.init)
        //print("mapItems.map")
        //print(self.places.count)
        /* .map - Returns an array containing the results of mapping the given closure over the sequences's elements
         var names = ["Jon", "Kim", "Wayne", "Nas X"]
         var rappers = names.map {"Lil " + $0}
         // rappers = ["Lil Jon", "Lil Kim", "Lil Wayne", "Lil Nas X"]
         */
    }
}


 
 

