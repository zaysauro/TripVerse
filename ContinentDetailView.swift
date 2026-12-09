import SwiftUI

struct ContinentDetailView: View {
    let continent: String
    @EnvironmentObject var tripData: TripData
    @State private var countries: [String] = []

    var body: some View {
        List {
            ForEach(countries, id: \.self) { country in
                HStack {
                    Text(country)
                    Spacer()
                    if tripData.wantCountries.contains(country) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    } else {
                        Button(action: {
                            tripData.wantCountries.append(country)
                        }) {
                            Image(systemName: "plus.circle")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
        .navigationTitle(continent)
        .onAppear {
            countries = countriesForContinent(continent)
        }
    }

    func countriesForContinent(_ continent: String) -> [String] {
        switch continent {
        case "Europe": return ["France", "Germany", "Spain"]
        case "Asia": return ["Japan", "Thailand", "India"]
        case "Africa": return ["Morocco", "Kenya", "South Africa"]
        case "North America": return ["USA", "Canada", "Mexico"]
        case "South America": return ["Brazil", "Argentina", "Peru"]
        case "Oceania": return ["Australia", "New Zealand", "Fiji"]
        default: return []
        }
    }
}
