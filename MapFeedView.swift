import SwiftUI
import MapKit

struct MapPost: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let imageName: String
    let caption: String
}

struct MapFeedView: View {
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 100, longitudeDelta: 100)
    )

    // Exemplo de posts com coordenadas reais
    let posts: [MapPost] = [
        MapPost(
            coordinate: CLLocationCoordinate2D(latitude: 48.8584, longitude: 2.2945),
            imageName: "paris",
            caption: "Eiffel Tower, Paris"
        ),
        MapPost(
            coordinate: CLLocationCoordinate2D(latitude: 35.6586, longitude: 139.7454),
            imageName: "tokyo",
            caption: "Tokyo Tower, Japan"
        ),
        MapPost(
            coordinate: CLLocationCoordinate2D(latitude: -22.9519, longitude: -43.2105),
            imageName: "rio",
            caption: "Cristo Redentor, Rio"
        )
    ]

    @State private var selectedPost: MapPost?

    var body: some View {
        Map(coordinateRegion: $region, annotationItems: posts) { post in
            MapAnnotation(coordinate: post.coordinate) {
                Button(action: {
                    selectedPost = post
                }) {
                    Image(systemName: "photo.circle.fill")
                        .resizable()
                        .frame(width: 32, height: 32)
                        .foregroundColor(.blue)
                }
            }
        }
        .edgesIgnoringSafeArea(.all)
        .sheet(item: $selectedPost) { post in
            VStack {
                Image(post.imageName)
                    .resizable()
                    .scaledToFit()
                Text(post.caption)
                    .padding()
            }
        }
    }
}
