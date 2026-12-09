import SwiftUI

struct TripPlansView: View {
    @EnvironmentObject var tripData: TripData
    @State private var showingAddTrip = false

    var body: some View {
        NavigationStack {
            List {
                if tripData.trips.isEmpty {
                    Text("Nenhuma viagem planejada ainda.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(tripData.trips.indices, id: \.self) { index in
                        NavigationLink(destination: TripDetailView(tripPlan: $tripData.trips[index])) {
                            VStack(alignment: .leading) {
                                Text(tripData.trips[index].title)
                                    .font(.headline)
                                Text(tripData.trips[index].destination)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteTrip)
                }
            }
            .navigationTitle("Viagens")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddTrip = true
                    }) {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Adicionar nova viagem")
                }
            }
            .sheet(isPresented: $showingAddTrip) {
                AddTripView()
                    .environmentObject(tripData)
            }
        }
    }

    private func deleteTrip(at offsets: IndexSet) {
        offsets.forEach { index in
            let trip = tripData.trips[index]
            tripData.deleteTrip(trip)
        }
    }
}

#Preview {
    TripPlansView()
        .environmentObject(TripData())
}
