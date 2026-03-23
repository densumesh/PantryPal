//
//  ContentView.swift
//  PantryPal
//
//  Created by Dens Sumesh on 3/22/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @StateObject private var pantryVM = PantryViewModel()

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            PantryView()
                .tabItem {
                    Label("Pantry", systemImage: "leaf.fill")
                }
        }
        .tint(.green)
        .environmentObject(pantryVM)
    }
}


#Preview {
    ContentView()
        .modelContainer(for: PantryItem.self, inMemory: true)
}
