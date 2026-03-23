//
//  PantryViewModel.swift
//  PantryPal
//
//  Created by Dens Sumesh on 3/22/26.
//


import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
final class PantryViewModel: ObservableObject {

    @Published var selectedCategory: FoodCategory = .all
    @Published var searchText: String = ""
    @Published var showAddItem: Bool = false

    func filtered(_ items: [PantryItem]) -> [PantryItem] {
        items
            .filter { selectedCategory == .all || $0.category == selectedCategory }
            .filter { searchText.isEmpty || $0.name.localizedCaseInsensitiveContains(searchText) }
            .sorted { $0.daysUntilExpiry < $1.daysUntilExpiry }
    }

    func expiringSoon(_ items: [PantryItem]) -> [PantryItem] {
        items
            .filter { $0.expiryStatus == .danger || $0.expiryStatus == .warning }
            .sorted { $0.daysUntilExpiry < $1.daysUntilExpiry }
            .prefix(3)
            .map { $0 }
    }

    func addItem(name: String,
                 quantity: String,
                 category: FoodCategory,
                 expiryDate: Date,
                 context: ModelContext) {
        let item = PantryItem(name: name, quantity: quantity,
                              category: category, expiryDate: expiryDate)
        context.insert(item)
        try? context.save()
    }

    func deleteItems(at offsets: IndexSet, from items: [PantryItem], context: ModelContext) {
        offsets.forEach { context.delete(items[$0]) }
        try? context.save()
    }

    func seedIfNeeded(_ items: [PantryItem], context: ModelContext) {
        guard items.isEmpty else { return }
        let now = Date.now
        let cal = Calendar.current
        let seeds: [(String, String, FoodCategory, Date)] = [
            ("Chicken Breast", "2 lbs",  .meat,    cal.date(byAdding: .day, value: 2,   to: now)!),
            ("Baby Spinach",   "5 oz",   .produce, cal.date(byAdding: .day, value: 1,   to: now)!),
            ("Greek Yogurt",   "32 oz",  .dairy,   cal.date(byAdding: .day, value: 5,   to: now)!),
            ("Brown Rice",     "3 cups", .grains,  cal.date(byAdding: .day, value: 60,  to: now)!),
            ("Olive Oil",      "500 ml", .pantry,  cal.date(byAdding: .day, value: 180, to: now)!),
            ("Large Eggs",     "8",      .dairy,   cal.date(byAdding: .day, value: 10,  to: now)!),
            ("Garlic",         "1 head", .produce, cal.date(byAdding: .day, value: 14,  to: now)!),
        ]
        seeds.forEach { context.insert(PantryItem(name: $0, quantity: $1, category: $2, expiryDate: $3)) }
        try? context.save()
    }
}
