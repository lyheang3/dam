import SwiftUI

@main
struct DamnaerApp: App {
    var body: some Scene {
        WindowGroup { TripView() }
    }
}

struct TripView: View {
    @State private var budget = "30"
    @State private var interest = Interest.culture
    @State private var trip: Trip?
    @State private var before: Trip?
    @State private var error: String?
    @FocusState private var editingBudget: Bool

    private var changedPlan: Bool {
        guard let trip else { return false }
        return Int(budget) != trip.cap || interest != trip.interest
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Siem Reap").font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                        Text("5 hours available").foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Budget cap").font(.headline)
                            Spacer()
                            Text("$").foregroundStyle(.secondary)
                            TextField("30", text: $budget)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .focused($editingBudget)
                                .accessibilityLabel("Budget cap in dollars")
                                .accessibilityIdentifier("budget")
                                .frame(minWidth: 50, minHeight: 44)
                            if editingBudget && !budget.isEmpty {
                                Button {
                                    budget = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                                        .frame(width: 44, height: 44)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Clear budget")
                            }
                        }
                        Divider()
                        Picker("Interest", selection: $interest) {
                            ForEach(Interest.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)
                    }

                    Button(action: makePlan) {
                        Text(trip == nil ? "Plan my trip" : "Update plan")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity, minHeight: 32)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("plan")

                    if let error {
                        Text(error).foregroundStyle(.primary).accessibilityIdentifier("plan-error")
                    } else if let trip {
                        result(for: trip)
                    }
                }
                .padding(24)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Damnaer")
            .navigationBarTitleDisplayMode(.inline)
            .tint(Color(red: 0.03, green: 0.35, blue: 0.51))
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { editingBudget = false }
                }
            }
        }
    }

    private func result(for trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(changedPlan ? "Previous plan" : "Your itinerary")
                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            HStack(alignment: .top, spacing: 16) {
                metric("Estimate", usd(trip.total), id: "estimate")
                metric("Time", duration(trip.minutes), id: "time")
                metric("Cap", usd(trip.cap * 100), id: "cap")
            }
            if let before {
                Text("\(usd(before.total)) → \(usd(trip.total)) estimated")
                    .font(.headline).accessibilityIdentifier("comparison")
                if before.stops[1] != trip.stops[1] {
                    Text("Swapped \(before.stops[1].name) for \(trip.stops[1].name) to fit the cap.")
                        .font(.subheadline).foregroundStyle(.secondary)
                        .accessibilityIdentifier("swap")
                }
            }
            ForEach(trip.stops) { stop in
                Divider()
                HStack(alignment: .firstTextBaseline) {
                    Text(stop.name).font(.headline)
                    Spacer(minLength: 12)
                    Text("\(duration(stop.minutes)) · \(usd(stop.cents))")
                        .font(.subheadline).monospacedDigit().foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
            }
            Text("Sample estimates").font(.footnote).foregroundStyle(.secondary)
        }
    }

    private func metric(_ label: String, _ value: String, id: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title3.bold()).monospacedDigit().accessibilityIdentifier(id)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func makePlan() {
        editingBudget = false
        guard let cap = Int(budget.trimmingCharacters(in: .whitespaces)), (0...500).contains(cap) else {
            error = "Enter a whole-dollar cap from $0 to $500."
            return
        }
        guard let next = Trip.plan(cap: cap, interest: interest) else {
            error = "No sample route fits this budget. Try a higher cap."
            return
        }
        if let trip, trip.interest == next.interest {
            if trip.cap != next.cap { before = trip }
        } else {
            before = nil
        }
        trip = next
        error = nil
    }
}
