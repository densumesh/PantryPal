//
//  PantryItem.swift
//  PantryPal
//
//  Created by Dens Sumesh on 3/22/26.
//


import Foundation
import SwiftData

enum FoodCategory: String, CaseIterable, Codable {
    case all     = "All"
    case produce = "Produce"
    case dairy   = "Dairy"
    case meat    = "Meat"
    case grains  = "Grains"
    case pantry  = "Pantry"
}

enum ExpiryStatus {
    case ok
    case warning   // 1–3 days
    case danger    // today or tomorrow

    var label: String {
        switch self {
        case .ok:      return "ok"
        case .warning: return "warn"
        case .danger:  return "danger"
        }
    }

    var color: String {
        switch self {
        case .ok:      return "ExpiryGreen"
        case .warning: return "ExpiryYellow"
        case .danger:  return "ExpiryRed"
        }
    }
}

@Model
final class PantryItem {
    var id:         UUID
    var name:       String
    var quantity:   String
    var category:   FoodCategory
    var expiryDate: Date

    init(name: String, quantity: String, category: FoodCategory, expiryDate: Date) {
        self.id         = UUID()
        self.name       = name
        self.quantity   = quantity
        self.category   = category
        self.expiryDate = expiryDate
    }

    var daysUntilExpiry: Int {
        Calendar.current.dateComponents([.day], from: .now, to: expiryDate).day ?? 0
    }

    var expiryStatus: ExpiryStatus {
        switch daysUntilExpiry {
        case ..<1:  return .danger
        case 1...3: return .warning
        default:    return .ok
        }
    }

    var expiryLabel: String {
        switch daysUntilExpiry {
        case ..<0:  return "Expired"
        case 0:     return "Today"
        case 1:     return "Tomorrow"
        default:    return "\(daysUntilExpiry) days"
        }
    }
}
