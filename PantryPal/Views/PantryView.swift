//
//  PantryView.swift
//  PantryPal
//
//  Created by Dens Sumesh on 3/22/26.
//


import SwiftUI
import SwiftData

struct PantryView: View {
    @EnvironmentObject private var pantryVM: PantryViewModel
    @Query private var allItems: [PantryItem]
    @Environment(\.modelContext) private var context

    private var displayedItems: [PantryItem] {
        pantryVM.filtered(allItems)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                categoryFilter
                itemList
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("My Pantry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        pantryVM.showAddItem = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(.green)
                    }
                }
            }
            .sheet(isPresented: $pantryVM.showAddItem) {
                AddPantryItemView()
                    .environmentObject(pantryVM)
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .font(.system(size: 14))
            TextField("Search pantry...", text: $pantryVM.searchText)
                .font(.subheadline)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color(.separator).opacity(0.4), lineWidth: 0.5)
        )
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(FoodCategory.allCases, id: \.self) { cat in
                    CategoryChip(
                        label:    cat.rawValue,
                        selected: pantryVM.selectedCategory == cat
                    ) {
                        pantryVM.selectedCategory = cat
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
    }

    private var itemList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if displayedItems.isEmpty {
                    emptyState
                } else {
                    RoundedCard {
                        ForEach(Array(displayedItems.enumerated()), id: \.element.id) { idx, item in
                            if idx > 0 { Divider().padding(.leading, 16) }
                            PantryRow(item: item)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        if let i = displayedItems.firstIndex(where: { $0.id == item.id }) {
                                            pantryVM.deleteItems(at: IndexSet([i]), from: displayedItems, context: context)
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 24)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "basket")
                .font(.system(size: 44))
                .foregroundStyle(.green.opacity(0.5))
            Text("No items found")
                .font(.headline)
            Text("Try a different category or search term.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

struct PantryRow: View {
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
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.subheadline.weight(.medium))
                Text("\(item.quantity) · \(item.category.rawValue)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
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
        .padding(.vertical, 12)
    }
}

struct CategoryChip: View {
    let label:    String
    let selected: Bool
    let onTap:    () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(.system(size: 12, weight: selected ? .semibold : .regular))
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(selected ? Color.green : Color(.systemBackground))
                .foregroundStyle(selected ? .white : .primary)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(selected ? Color.green : Color(.separator).opacity(0.4), lineWidth: 0.5)
                )
        }
    }
}

struct AddPantryItemView: View {
    @EnvironmentObject private var pantryVM: PantryViewModel
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name:       String       = ""
    @State private var quantity:   String       = ""
    @State private var category:   FoodCategory = .produce
    @State private var expiryDate: Date         = Calendar.current.date(byAdding: .day, value: 7, to: .now)!

    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && !quantity.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Name", text: $name)
                    TextField("Quantity (e.g. 2 lbs)", text: $quantity)
                    Picker("Category", selection: $category) {
                        ForEach(FoodCategory.allCases.filter { $0 != .all }, id: \.self) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                }
                Section("Expiry") {
                    DatePicker("Expiry Date", selection: $expiryDate, displayedComponents: .date)
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        pantryVM.addItem(
                            name:       name,
                            quantity:   quantity,
                            category:   category,
                            expiryDate: expiryDate,
                            context:    context
                        )
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(isValid ? .green : .secondary)
                    .disabled(!isValid)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
