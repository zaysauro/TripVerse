import SwiftUI

struct ExploreView: View {
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    TextField("Explore a country...", text: $searchText)
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        .padding(.horizontal)

                    Text("Popular Guides")
                        .font(.headline)
                        .padding(.horizontal)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(["Historical Sites", "Natural Wonders", "Beaches", "Cultural"], id: \.self) { guide in
                                Button(action: {
                                    // Action to show guide
                                }) {
                                    Text(guide)
                                        .padding(.vertical, 8)
                                        .padding(.horizontal, 16)
                                        .background(Color.blue.opacity(0.2))
                                        .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    Text("Explore by Continent")
                        .font(.headline)
                        .padding(.horizontal)

                    VStack(spacing: 12) {
                        let continents = ["Europe", "Asia", "Africa", "North America", "South America", "Oceania"]
                        ForEach(continents.filter { searchText.isEmpty || $0.localizedCaseInsensitiveContains(searchText) }, id: \.self) { continent in
                            NavigationLink(destination: ContinentDetailView(continent: continent)) {
                                HStack {
                                    Text(continent)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color(.systemGray5))
                                .cornerRadius(8)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Explore")
        }
    }
}

#Preview {
    ExploreView()
}
