import SwiftUI
import MapKit

struct MapView: View {
    @EnvironmentObject var tripData: TripData
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 60, longitudeDelta: 60)
    )
    @State private var annotations: [MKPointAnnotation] = []

    func updateAnnotations() {
        var newAnnotations: [MKPointAnnotation] = []

        for trip in tripData.trips {
            for day in trip.dayPlans {
                for event in day.events {
                    let annotation = MKPointAnnotation()
                    annotation.title = event.title
                    annotation.subtitle = "\(trip.title) - \(day.date.formatted(date: .abbreviated, time: .omitted))"
                    annotation.coordinate = CLLocationCoordinate2D(latitude: event.latitude, longitude: event.longitude)
                    newAnnotations.append(annotation)
                }
            }
        }
        withAnimation {
            annotations = newAnnotations
            if let first = newAnnotations.first {
                region.center = first.coordinate
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Map(coordinateRegion: $region, annotationItems: annotations) { annotation in
                    MapAnnotation(coordinate: annotation.coordinate) {
                        VStack(spacing: 2) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title)
                                .foregroundStyle(.blue)
                            Text(annotation.title ?? "")
                                .font(.caption2)
                                .padding(4)
                                .background(Color.white.opacity(0.85))
                                .cornerRadius(6)
                        }
                    }
                }
                .ignoresSafeArea()

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            if let first = annotations.first {
                                withAnimation {
                                    region.center = first.coordinate
                                }
                            }
                        }) {
                            Image(systemName: "location.fill")
                                .padding()
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                                .shadow(radius: 5)
                        }
                        .padding()
                    }
                }
            }
            .onAppear(perform: updateAnnotations)
            .navigationTitle("Mapa")
        }
    }
}

#Preview {
    MapView()
        .environmentObject(TripData())
}
