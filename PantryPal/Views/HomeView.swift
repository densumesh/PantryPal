//
//  HomeView.swift
//  PantryPal
//
//  Created by Dens Sumesh on 3/22/26.
//


import SwiftUI
import SwiftData

struct HomeView: View {
    @EnvironmentObject private var pantryVM: PantryViewModel
    @Query private var allItems: [PantryItem]
    @Environment(\.modelContext) private var context

    private var expiring: [PantryItem] { pantryVM.expiringSoon(allItems) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    greetingHeader
                    summaryCards
                    if !expiring.isEmpty {
                        expiringSoonSection
                    }
                    suggestedRecipesSection
                    quickLinksSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("PantryPal")
                        .font(.headline)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    avatarButton
                }
            }
        }
        .onAppear { pantryVM.seedIfNeeded(allItems, context: context) }
    }

    private var greetingHeader: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Good \(timeOfDay())!")
                .font(.title.bold())
            Text(Date.now.formatted(date: .long, time: .omitted))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private var summaryCards: some View {
        HStack(spacing: 10) {
            SummaryCard(
                value:    "\(allItems.count)",
                label:    "Pantry Items",
                badge:    "\(expiring.count) expiring",
                badgeColor: expiring.isEmpty ? .green : .yellow
            )
            SummaryCard(
                value:    "7",
                label:    "Grocery List",
                badge:    "2 checked",
                badgeColor: .green
            )
        }
    }

    private var expiringSoonSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "Expiring Soon", actionLabel: "View all") {
                // nav to pantry handled via tab
            }
            RoundedCard {
                ForEach(Array(expiring.enumerated()), id: \.element.id) { idx, item in
                    if idx > 0 { Divider().padding(.leading, 16) }
                    ExpiryRow(item: item)
                }
            }
        }
    }

    private var suggestedRecipesSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "Suggested Recipes", actionLabel: "See all") {}
            RoundedCard {
                ForEach(Array(suggestedRecipes.enumerated()), id: \.offset) { idx, r in
                    if idx > 0 { Divider().padding(.leading, 16) }
                    RecipeSuggestionRow(name: r.name, time: r.time, match: r.match)
                }
            }
        }
    }

    private var quickLinksSection: some View {
        HStack(spacing: 10) {
            QuickLinkButton(label: "Meal Plan",     icon: "calendar")
            QuickLinkButton(label: "Waste Tracker", icon: "leaf")
        }
    }

    private var avatarButton: some View {
        Circle()
            .fill(Color.green.opacity(0.15))
            .frame(width: 32, height: 32)
            .overlay(
                Text("D")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.green)
            )
    }

    private func timeOfDay() -> String {
        let h = Calendar.current.component(.hour, from: .now)
        switch h {
        case 0..<12:  return "morning"
        case 12..<17: return "afternoon"
        default:      return "evening"
        }
    }

    private var suggestedRecipes: [(name: String, time: String, match: String)] {
        [
            (name: "Spinach Omelette",  time: "10 min", match: "5/5 pantry"),
            (name: "Chicken Stir Fry",  time: "25 min", match: "4/5 pantry"),
        ]
    }
}

struct SummaryCard: View {
    let value:      String
    let label:      String
    let badge:      String
    let badgeColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 32, weight: .bold))
            Text(badge)
                .font(.caption2.bold())
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(badgeColor.opacity(0.15))
                .foregroundStyle(badgeColor == .yellow ? .orange : .green)
                .clipShape(Capsule())
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color(.separator).opacity(0.4), lineWidth: 0.5)
        )
    }
}

struct SectionHeader: View {
    let title:       String
    let actionLabel: String
    let action:      () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
            Spacer()
            Button(actionLabel, action: action)
                .font(.subheadline)
                .foregroundStyle(.green)
        }
        .padding(.bottom, 6)
    }
}

struct RoundedCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color(.separator).opacity(0.4), lineWidth: 0.5)
        )
    }
}

struct ExpiryRow: View {
    let item: PantryItem

    private var badgeColor: Color {
        switch item.expiryStatus {
        case .ok:      return .green
        case .warning: return .orange
        case .danger:  return .red
        }
    }

    var body: some View {
        HStack {
            Text(item.name)
                .font(.subheadline)
            Spacer()
            Text(item.expiryLabel)
                .font(.caption.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(badgeColor.opacity(0.12))
                .foregroundStyle(badgeColor)
                .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
    }
}

struct RecipeSuggestionRow: View {
    let name:  String
    let time:  String
    let match: String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline.weight(.medium))
                Text("\(time) · \(match)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
    }
}

struct QuickLinkButton: View {
    let label: String
    let icon:  String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(.green)
            Text(label)
                .font(.subheadline.weight(.medium))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color(.separator).opacity(0.4), lineWidth: 0.5)
        )
    }
}
