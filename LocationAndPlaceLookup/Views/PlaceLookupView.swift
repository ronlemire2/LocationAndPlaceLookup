//
//  PlaceLookupView.swift
//  LocationAndPlaceLookup
//
//  Created by Ron Lemire on 10/27/25.
//

import SwiftUI
import MapKit

struct PlaceLookupView: View {
    let locationManager: LocationManager // Passed in from parent
    @Binding var selectedPlace: Place? // Passed in from the parent view
    @State var placeVM = PlaceViewModel()
    @State private var searchText = ""
    @State private var searchTask: Task<Void, Never>?
    @State private var searchRegion = MKCoordinateRegion() // A rectangular geographic region that centers around a specific latitude and longitude.
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Group {
                if searchText.isEmpty {
                    ContentUnavailableView("No Results", systemImage: "mappin.slash")
                } else {
                    List(placeVM.places) { place in
                        NavigationLink(destination: MapItemDetailView(mapItem: place.mapItem)) {
                            VStack(alignment: .leading) {
                                Text(place.name)
                                    .font(.title2)
                                Text(place.address)
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                            }
                        }
// instead of Map
//                        .onTapGesture {
//                            selectedPlace = place
//                            dismiss()
//                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Location Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Dismiss") {
                        dismiss()
                    }
                }
            }
        }
        .searchable(text: $searchText)
        .autocorrectionDisabled()
        .onAppear() {
            // searchRegion is  rectangular geographic region that centers around a specific latitude and longitude.
            // Only need to get searchRegion when View appears.
            searchRegion = locationManager.getRegionAroundCurrentLocation() ?? MKCoordinateRegion()
        }
        .onDisappear {
            searchTask?.cancel() // Cancel any outstanding Tasks when View dismisses
        }
        .onChange(of: searchText) {oldValue, newValue in
            searchTask?.cancel()
            guard !newValue.isEmpty else {
                placeVM.places.removeAll()
                return
            }
            
            // Create a new search task
            searchTask = Task {
                do {
                    // Wait 300ms before running the current Task. Any typing before the Task has run cancels the old task. This prevents searches happening quickly if a user types fast, and will reduce chances that Apple cuts off search because too many searches execute too quickly.
                    try await Task.sleep(for: .milliseconds(300))  // Debouncing
                    // Check if task was called during sleep - if so, return & wait for new Task to run, or more typeing to happen.
                    if Task.isCancelled { return }
                    // Verify search text hasn't changed during delay.
                    if searchText == newValue {
                        try await placeVM.search(text: newValue, region: searchRegion)
                    }
                } catch {
                    if !Task.isCancelled {
                        print("ERROR: \(error.localizedDescription)")
                    }
                }
            }
        }
        
    }
}


//#Preview {
//    PlaceLookupView(locationManager: LocationManager(), selectedPlace: .constant(Place(mapItem: MkMapItem())))
//}
