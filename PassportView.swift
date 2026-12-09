import SwiftUI
import MapKit

struct PassportView: View {
    @EnvironmentObject var tripData: TripData
    @State private var selectedTab = 0
    
    // Lista de países desejados agora é persistida em tripData
    @State private var newWantCountry: String = ""
    
    // Computed property que extrai países visitados únicos das viagens
    var visitedCountries: [String] {
        let countries = tripData.trips.map { $0.destination }
        let uniqueCountries = Array(Set(countries)).sorted()
        return uniqueCountries
    }
    
    let mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 20.0, longitude: 0.0),
        span: MKCoordinateSpan(latitudeDelta: 90, longitudeDelta: 180)
    )
    
    var body: some View {
        NavigationView {
            VStack {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Bruno")
                            .font(.title)
                            .bold()
                        Text("@baruno")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Button(action: {
                        // Compartilhar - implementar compartilhamento depois
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.title2)
                    }
                }
                .padding(.horizontal)
                .padding(.top)
                
                // Mapa com países visitados destacados (simplificado)
                Map(coordinateRegion: .constant(mapRegion))
                    .frame(height: 250)
                    .cornerRadius(12)
                    .padding(.horizontal)
                
                // Estatísticas atualizadas
                HStack {
                    VStack {
                        Text("\(visitedCountries.count) / 195")
                            .font(.headline)
                        Text("Countries")
                            .font(.caption)
                    }
                    Spacer()
                    VStack {
                        Text("3%")
                            .font(.headline)
                        Text("of the world")
                            .font(.caption)
                    }
                    Spacer()
                    VStack {
                        Text("4 / 10")
                            .font(.headline)
                        Text("Regions")
                            .font(.caption)
                    }
                    Spacer()
                    VStack {
                        Text("22")
                            .font(.headline)
                        Text("Cities")
                            .font(.caption)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                // Segment control para abas
                Picker("Tabs", selection: $selectedTab) {
                    Text("Visited").tag(0)
                    Text("Want").tag(1)
                    Text("Trips").tag(2)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // Conteúdo das abas
                Group {
                    if selectedTab == 0 {
                        List {
                            ForEach(visitedCountries, id: \.self) { country in
                                Text(country)
                            }
                        }
                    } else if selectedTab == 1 {
                        VStack {
                            HStack {
                                TextField("Adicionar país", text: $newWantCountry)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                Button("Adicionar") {
                                    let trimmed = newWantCountry.trimmingCharacters(in: .whitespacesAndNewlines)
                                    guard !trimmed.isEmpty, !tripData.wantCountries.contains(trimmed) else { return }
                                    tripData.wantCountries.append(trimmed)
                                    newWantCountry = ""
                                }
                                .disabled(newWantCountry.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                            .padding(.horizontal)

                            List {
                                ForEach(tripData.wantCountries, id: \.self) { country in
                                    Text(country)
                                }
                                .onDelete { indices in
                                    tripData.wantCountries.remove(atOffsets: indices)
                                }
                            }
                        }
                    } else {
                        List {
                            ForEach(tripData.trips) { trip in
                                NavigationLink(destination: TripDetailView(tripPlan: trip).environmentObject(tripData)) {
                                    VStack(alignment: .leading) {
                                        Text(trip.title)
                                            .font(.headline)
                                        Text("\(trip.destination) • \(trip.startDate.formatted(date: .abbreviated, time: .omitted)) to \(trip.endDate.formatted(date: .abbreviated, time: .omitted))")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
                
                Spacer()
            }
            .navigationTitle("Passport")
            .navigationBarHidden(true)
        }
    }
}
