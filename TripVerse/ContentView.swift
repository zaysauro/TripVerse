import SwiftUI

struct ContentView: View {
    @StateObject var tripData = TripData()

    var body: some View {
        TabViewRoot()
            .environmentObject(tripData)
    }
}

#Preview {
    ContentView()
}
