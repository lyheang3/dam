import SwiftUI

private enum PlaceKind: String, CaseIterable {
    case all = "All"
    case cafe = "Cafés"
    case food = "Food"
    case sights = "Sights"
}

private struct Place: Identifiable {
    let kind: PlaceKind
    let visit: Stop
    var id: String { visit.id }

    static let samples: [Place] = [
        .init(kind: .cafe, visit: Stop("Garden Coffee Corner", 30, 300)),
        .init(kind: .cafe, visit: Stop("Riverside Iced Coffee", 25, 200)),
        .init(kind: .food, visit: Stop("Market Noodle Kitchen", 35, 450)),
        .init(kind: .food, visit: Stop("Courtyard Khmer Lunch", 45, 700)),
        .init(kind: .sights, visit: Stop("Shaded riverside gardens", 40, 0)),
        .init(kind: .sights, visit: Stop("Neighborhood craft courtyard", 30, 150))
    ]
}

struct DiscoverView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var category = PlaceKind.all
    @State private var fitsOnly = true
    let cap: Int?
    let trip: Trip?
    let add: (Stop) -> Void

    private var moneyLeft: Int? {
        cap.map { $0 * 100 - (trip?.total ?? 0) }
    }

    private var timeLeft: Int {
        Trip.availableMinutes - (trip?.minutes ?? 0)
    }

    private func fits(_ stop: Stop) -> Bool {
        guard let moneyLeft else { return false }
        return stop.cents <= moneyLeft && stop.minutes <= timeLeft
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if let moneyLeft {
                        LabeledContent(trip == nil ? "Budget cap" : "Budget left", value: usd(moneyLeft))
                        LabeledContent("Time available", value: duration(timeLeft))
                    } else {
                        Text("Enter a valid budget in Plan to check what fits.")
                    }
                    Picker("Category", selection: $category) {
                        ForEach(PlaceKind.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    if cap != nil {
                        Toggle("Only show places that fit", isOn: $fitsOnly)
                    }
                }

                Section {
                    let visible = Place.samples.filter {
                        (category == .all || $0.kind == category) && (!fitsOnly || cap == nil || fits($0.visit))
                    }
                    if visible.isEmpty {
                        Text("No places fit these limits. Try another category.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(visible) { place in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(place.visit.name).font(.headline)
                            Text("\(place.visit.cents == 0 ? "Free" : usd(place.visit.cents) + " est.") · \(duration(place.visit.minutes))")
                                .font(.subheadline).foregroundStyle(.secondary)
                            if let trip, trip.stops.contains(place.visit) {
                                Text("Added to itinerary").font(.caption).foregroundStyle(.secondary)
                            } else if let trip, trip.adding(place.visit) != nil {
                                Button("Add to itinerary") {
                                    add(place.visit)
                                    dismiss()
                                }
                                .buttonStyle(.borderless)
                                .accessibilityIdentifier("add-\(place.visit.id)")
                            } else if let moneyLeft, !fits(place.visit) {
                                Text(shortfall(for: place.visit, moneyLeft: moneyLeft))
                                    .font(.caption).foregroundStyle(.secondary)
                            } else if trip != nil {
                                Text("One extra stop per plan").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 3)
                    }
                } header: {
                    Text("Sample places")
                } footer: {
                    Text(trip == nil ? "Sample estimates. Build a plan to add a place." : "Sample estimates.")
                }
            }
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func shortfall(for stop: Stop, moneyLeft: Int) -> String {
        let amount = stop.cents - moneyLeft
        let minutes = stop.minutes - timeLeft
        var limits: [String] = []
        if amount > 0 { limits.append(usd(amount)) }
        if minutes > 0 { limits.append(duration(minutes)) }
        return "Needs \(limits.joined(separator: " and ")) more"
    }
}
