//
//  HorseDetailView.swift
//  HorseHQ
//
//  Created by Bryan on 1/5/26.
//


import SwiftUI
import SwiftData

struct HorseDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var horse: Horse

    @State private var tab: Int = 0
    @State private var showEdit = false

    // Seven tabs do not fit a segmented control on a phone, so they scroll as chips.
    private struct DetailTab: Identifiable {
        let id: Int
        let title: LocalizedStringKey
    }

    private static let tabs: [DetailTab] = [
        DetailTab(id: 0, title: "Overview"),
        DetailTab(id: 1, title: "Care"),
        DetailTab(id: 2, title: "Health"),
        DetailTab(id: 3, title: "Rides"),
        DetailTab(id: 4, title: "Expenses"),
        DetailTab(id: 5, title: "Docs"),
        DetailTab(id: 6, title: "Contacts")
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Self.tabs) { item in
                        Button {
                            tab = item.id
                        } label: {
                            Text(item.title)
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    tab == item.id ? Color.accentColor.opacity(0.22) : Color.primary.opacity(0.08),
                                    in: Capsule()
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(tab == item.id ? .isSelected : [])
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }

            Group {
                switch tab {
                case 0: HorseOverviewTab(horse: horse)
                case 1: HorseCareTab(horse: horse)
                case 2: HorseHealthTab(horse: horse)
                case 3: HorseRidesTab(horse: horse)
                case 4: HorseExpensesTab(horse: horse)
                case 5: HorseDocsTab(horse: horse)
                case 6: HorseContactsTab(horse: horse)
                default: HorseOverviewTab(horse: horse)
                }
            }
        }
        .navigationTitle(horse.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    Button {
                        horse.isFavorite.toggle()
                    } label: {
                        Image(systemName: horse.isFavorite ? "star.fill" : "star")
                    }
                    .accessibilityLabel(horse.isFavorite ? "Remove favorite" : "Mark favorite")

                    Button { showEdit = true } label: { Image(systemName: "pencil") }
                        .accessibilityLabel("Edit horse")
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            AddEditHorseView(horse: horse)
        }
    }
}
