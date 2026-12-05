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
    @State private var showingDiscover = false
    @FocusState private var editingBudget: Bool
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .caption) private var waypointSize: CGFloat = 24
    @ScaledMetric(relativeTo: .body) private var budgetWidth: CGFloat = 48

    private let actionBlue = Color(red: 0, green: 0.31, blue: 0.82)
    private let supportingText = Color.primary.opacity(0.76)

    private var itineraryAnimation: Animation? {
        reduceMotion ? nil : .easeOut(duration: 0.24)
    }

    private var changedPlan: Bool {
        guard let trip else { return false }
        return validBudget != trip.cap || interest != trip.interest
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    tripHeader
                    settings

                    if let error {
                        Text(error)
                            .font(.subheadline.weight(.medium))
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.red.opacity(0.1), in: .rect(cornerRadius: 12))
                            .accessibilityIdentifier("plan-error")
                    } else if let trip {
                        result(for: trip)
                            .transition(reduceMotion ? .identity : .offset(y: 12).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .scrollDismissesKeyboard(.interactively)
            .navigationBarTitleDisplayMode(.inline)
            .tint(actionBlue)
            .sheet(isPresented: $showingDiscover) {
                DiscoverView(cap: validBudget, trip: error == nil && !changedPlan ? trip : nil) { stop in
                    if let updated = trip?.adding(stop) {
                        withAnimation(itineraryAnimation) { trip = updated }
                    }
                }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Image("RouteMark")
                            .resizable().scaledToFit().frame(width: 30, height: 30)
                            .accessibilityHidden(true)
                        Text("Damnaer").font(.headline)
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(trip == nil ? "Done" : "Apply") {
                        if trip == nil {
                            editingBudget = false
                        } else {
                            makePlan()
                        }
                    }
                    .accessibilityIdentifier("finish-budget")
                }
            }
        }
    }

    private var tripHeader: some View {
        let headerLayout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .bottom, spacing: 12))

        return headerLayout {
            VStack(alignment: .leading, spacing: 4) {
                Text("Siem Reap").font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                Text("\(Trip.availableMinutes / 60) hours available").font(.subheadline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)

            discoverButton
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
        .background {
            GeometryReader { bounds in
                Image("SiemReapRoute")
                    .resizable().scaledToFill()
                    .frame(width: max(0, bounds.size.width), height: max(0, bounds.size.height))
                    .overlay {
                        LinearGradient(colors: [.black.opacity(0.36), .clear], startPoint: .leading, endPoint: .trailing)
                    }
                    .accessibilityHidden(true)
            }
        }
        .background(Color(red: 0.06, green: 0.11, blue: 0.26))
        .clipShape(.rect(cornerRadius: 16))
    }

    @ViewBuilder
    private var discoverButton: some View {
        let button = Button {
            editingBudget = false
            showingDiscover = true
        } label: {
            Label("Discover", systemImage: "safari")
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 12)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.primary)
        .accessibilityIdentifier("discover")

        if #available(iOS 26.0, *) {
            button.glassEffect(.regular.interactive(), in: .capsule)
        } else {
            button.background(.regularMaterial, in: .capsule)
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                Text("Budget cap").font(.headline)
                Spacer(minLength: 8)
                HStack(spacing: 2) {
                    Text("$").foregroundStyle(supportingText).accessibilityHidden(true)
                    TextField("30", text: $budget)
                        .keyboardType(.numberPad)
                        .focused($editingBudget)
                        .monospacedDigit()
                        .accessibilityLabel("Budget cap in dollars")
                        .accessibilityIdentifier("budget")
                        .frame(width: budgetWidth)
                        .frame(minHeight: 44)
                }
                .padding(.horizontal, 9)
                .background(Color.primary.opacity(0.06), in: .rect(cornerRadius: 8))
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
            let interestPicker = Picker("Main interest", selection: $interest) {
                ForEach(Interest.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            if typeSize.isAccessibilitySize {
                interestPicker.pickerStyle(.menu)
            } else {
                interestPicker.pickerStyle(.segmented)
            }

            Button(action: makePlan) {
                Text(trip == nil ? "Plan my trip" : "Update plan")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, minHeight: 32)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("plan")
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
    }

    private func result(for trip: Trip) -> some View {
        let metricLayout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 8))

        return VStack(alignment: .leading, spacing: 12) {
            Text(changedPlan ? "Previous plan" : "Your itinerary")
                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            metricLayout {
                metric("Budget cap", usd(trip.cap * 100), id: "cap")
                metric("Estimated total", usd(trip.total), id: "estimate")
                metric("Est. duration", duration(trip.minutes), id: "time")
            }
            .padding(12)
            .background(actionBlue.opacity(0.09), in: .rect(cornerRadius: 12))

            if let before {
                Text("\(usd(before.total)) → \(usd(trip.total)) estimated")
                    .font(.subheadline.weight(.semibold)).monospacedDigit()
                    .accessibilityIdentifier("comparison")
                if let extra = before.extraStop, trip.extraStop == nil {
                    Text("\(extra.name) removed to fit the limits.")
                        .font(.footnote).foregroundStyle(supportingText)
                }
            }
            Text("Day 1").font(.headline).accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(trip.stops.enumerated()), id: \.element.id) { index, stop in
                    stopRow(stop, order: index + 1, isLast: index == trip.stops.count - 1)
                }
            }
            Text("Sample estimates").font(.footnote).foregroundStyle(supportingText)
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
    }

    private func stopRow(_ stop: Stop, order: Int, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(order)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: waypointSize, height: waypointSize)
                .background(actionBlue, in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(stop.name).font(.subheadline.weight(.semibold))
                Text("\(duration(stop.minutes)) · \(stop.cents == 0 ? "Free" : usd(stop.cents))")
                    .font(.subheadline).monospacedDigit().foregroundStyle(supportingText)
                if order == 2, let before, before.stops[1] != stop {
                    let reason = "Replaces \(before.stops[1].name) to fit the cap."
                    Text(reason)
                        .font(.footnote).foregroundStyle(supportingText)
                        .accessibilityLabel("\(stop.name). \(reason)")
                        .accessibilityIdentifier("swap")
                }
            }
            .padding(.bottom, isLast ? 0 : 10)
        }
        .background(alignment: .topLeading) {
            if !isLast {
                Rectangle()
                    .fill(actionBlue.opacity(0.32))
                    .frame(width: 2)
                    .padding(.leading, (waypointSize - 2) / 2)
                    .padding(.top, waypointSize / 2)
                    .accessibilityHidden(true)
            }
        }
    }

    private func metric(_ label: String, _ value: String, id: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundStyle(supportingText)
            Text(value)
                .font(.title3.bold()).monospacedDigit()
                .contentTransition(reduceMotion ? .identity : .numericText())
                .accessibilityIdentifier(id)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func makePlan() {
        editingBudget = false
        guard let cap = validBudget else {
            error = "Enter a whole-dollar cap from $0 to $500."
            return
        }
        guard var next = Trip.plan(cap: cap, interest: interest) else {
            error = "No sample route fits this budget. Try a higher cap."
            return
        }
        withAnimation(itineraryAnimation) {
            if let trip, trip.interest == next.interest {
                if trip.cap != next.cap { before = trip }
                if let extra = trip.extraStop {
                    next = next.adding(extra) ?? next
                }
            } else {
                before = nil
            }
            trip = next
            error = nil
        }
    }

    private var validBudget: Int? {
        guard let cap = Int(budget.trimmingCharacters(in: .whitespaces)), (0...500).contains(cap) else {
            return nil
        }
        return cap
    }
}
