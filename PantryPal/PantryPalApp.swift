//
//  PantryPalApp.swift
//  PantryPal
//
//  Created by Dens Sumesh on 3/22/26.
//

import SwiftUI
import SwiftData

@main
struct PantryPalApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: PantryItem.self)
    }
}
 
