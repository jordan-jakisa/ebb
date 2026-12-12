import Foundation

struct UsageWindow: Identifiable, Equatable {
    let id: String
    let label: String
    /// Share of the limit already consumed, 0...1.
    let used: Double
    let resetsAt: Date?

    var remaining: Double { max(0, min(1, 1 - used)) }
}

struct ProviderUsage: Equatable {
    let name: String
    /// File name of the provider's official mark in Resources.
    let logo: String
    let plan: String?
    let windows: [UsageWindow]
    let fetchedAt: Date

    var primary: UsageWindow? { windows.first }
}

struct ProviderEntry: Identifiable, Equatable {
    let id: String
    var state: UsageState
}

enum UsageState: Equatable {
    case loading
    case loaded(ProviderUsage)
    case failed(String)
}
