import Foundation

enum Interest: String, CaseIterable {
    case culture = "Culture"
    case food = "Food"
    case outdoors = "Outdoors"

    var experiences: [Stop] {
        switch self {
        case .culture: [.init("Khmer craft workshop", 120, 1900), .init("Community craft gallery", 90, 450)]
        case .food: [.init("Khmer cooking class", 150, 2200), .init("Market tasting trail", 75, 550)]
        case .outdoors: [.init("Guided countryside ride", 150, 2000), .init("Garden walking loop", 60, 300)]
        }
    }
}

struct Stop: Identifiable, Equatable {
    var id: String { name }
    let name: String
    let minutes: Int
    let cents: Int

    init(_ name: String, _ minutes: Int, _ cents: Int) {
        self.name = name
        self.minutes = minutes
        self.cents = cents
    }
}

struct Trip {
    static let availableMinutes = 300
    let cap: Int
    let interest: Interest
    let stops: [Stop]
    var total: Int { stops.reduce(0) { $0 + $1.cents } }
    var minutes: Int { stops.reduce(0) { $0 + $1.minutes } }

    var extraStop: Stop? { stops.dropFirst(3).first }

    func adding(_ stop: Stop) -> Trip? {
        guard extraStop == nil, !stops.contains(stop),
              total + stop.cents <= cap * 100, minutes + stop.minutes <= Self.availableMinutes else {
            return nil
        }
        return Trip(cap: cap, interest: interest, stops: stops + [stop])
    }

    static func plan(cap: Int, interest: Interest) -> Trip? {
        let market = Stop("Old Market walk", 75, 350)
        let river = Stop("Siem Reap River", 60, 0)
        return interest.experiences
            .map { Trip(cap: cap, interest: interest, stops: [market, $0, river]) }
            .first { $0.total <= cap * 100 && $0.minutes <= availableMinutes }
    }
}

func usd(_ cents: Int) -> String {
    let value = Decimal(cents) / 100
    return value.formatted(.currency(code: "USD").precision(.fractionLength(cents % 100 == 0 ? 0 : 2)).locale(Locale(identifier: "en_US")))
}

func duration(_ minutes: Int) -> String {
    let hours = minutes / 60
    let remainder = minutes % 60
    return [hours > 0 ? "\(hours)h" : nil, remainder > 0 || hours == 0 ? "\(remainder)m" : nil]
        .compactMap { $0 }.joined(separator: " ")
}
