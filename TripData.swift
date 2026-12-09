import Foundation
import SwiftUI

@MainActor
class TripData: ObservableObject {
    @Published var trips: [TripPlan] = []
    @Published var wantCountries: [String] = []
    @Published var posts: [Post] = []

    init() {
        loadTrips()
        loadWantCountries()
        loadPosts()
    }

    func loadTrips() {
        // Aqui você pode carregar dados persistidos (UserDefaults, arquivo, CoreData etc).
        // Por enquanto, inicializa vazio.
        trips = []
    }

    func loadWantCountries() {
        // Inicializa lista de desejos vazia ou carrega persistência
        wantCountries = []
    }

    func loadPosts() {
        // Inicializa posts vazios ou carrega persistência
        posts = []
    }

    func addTrip(_ trip: TripPlan) {
        trips.append(trip)
    }

    func updateTrip(_ trip: TripPlan) {
        if let index = trips.firstIndex(where: { $0.id == trip.id }) {
            trips[index] = trip
        }
    }

    func deleteTrip(_ trip: TripPlan) {
        trips.removeAll(where: { $0.id == trip.id })
    }
}

struct TripPlan: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var dayPlans: [DayPlan] = []
}

struct DayPlan: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date
    var events: [Event] = []
}

struct Event: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var description: String
    var time: Date
}

struct Post: Identifiable, Codable, Equatable {
    var id = UUID()
    var imageData: Data
    var caption: String
}
