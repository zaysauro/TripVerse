//
//  TabView.swift
//  TripVerse
//
//  Created by Melissa Ywahashi on 2025/07/22.
//

import SwiftUI

struct TabViewRoot: View {
    var body: some View {
        TabView {
            ExploreView()
                .tabItem {
                    Label("Explore", systemImage: "binoculars")
                }

            MapView()
                .tabItem {
                    Label("Map", systemImage: "map")
                }

            PassportView()
                .tabItem {
                    Label("Passport", systemImage: "passport")
                }

            PhotoFeedView()
                .tabItem {
                    Label("Feed", systemImage: "photo.on.rectangle.angled")
                }
        }
    }
}

#Preview {
    TabViewRoot()
}
