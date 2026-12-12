import Foundation

enum Format {
    static func countdown(to date: Date?, now: Date = .now) -> String? {
        guard let date else { return nil }
        let minutes = max(0, Int(date.timeIntervalSince(now) / 60))
        let (days, hours, mins) = (minutes / 1440, minutes % 1440 / 60, minutes % 60)
        if days > 0 { return "\(days)d \(hours)h" }
        if hours > 0 { return "\(hours)h \(mins)m" }
        return "\(mins)m"
    }

    static func percent(_ fraction: Double) -> String {
        "\(Int((fraction * 100).rounded()))%"
    }

    /// Short label for a quota window length, e.g. 300 -> "5h", 43200 -> "30d".
    static func window(minutes: Int) -> String {
        if minutes % 1440 == 0 { return "\(minutes / 1440)d" }
        if minutes % 60 == 0 { return "\(minutes / 60)h" }
        return "\(minutes)m"
    }
}
