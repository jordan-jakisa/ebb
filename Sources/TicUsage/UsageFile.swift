import Foundation

enum UsageError: LocalizedError {
    case notConnected
    case malformed
    case codexMissing
    case codexSignedOut
    case timeout

    var errorDescription: String? {
        switch self {
        case .notConnected: "Send a message in any Claude Code session and your limits appear here."
        case .malformed: "Unexpected usage data."
        case .codexMissing: "Install the Codex CLI to see Codex limits."
        case .codexSignedOut: "Run codex login to see Codex limits."
        case .timeout: "Codex did not answer in time."
        }
    }
}

/// Reads the `rate_limits` JSON Claude Code passes to its documented status line command.
enum UsageFile {
    static let directory = FileManager.default.homeDirectoryForCurrentUser
        .appending(path: "Library/Application Support/TicUsage", directoryHint: .isDirectory)
    static let url = directory.appending(path: "statusline.json")

    private static let windows: [(key: String, id: String, label: String)] = [
        ("five_hour", "5h", "5h"),
        ("seven_day", "7d", "7d"),
    ]

    static func load(now: Date = .now) throws -> ProviderUsage {
        guard let data = try? Data(contentsOf: url) else { throw UsageError.notConnected }
        let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?
            .contentModificationDate ?? now
        return try parse(data, fetchedAt: modified, now: now)
    }

    static func parse(_ data: Data, fetchedAt: Date, now: Date) throws -> ProviderUsage {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let limits = root["rate_limits"] as? [String: Any]
        else { throw UsageError.malformed }

        let parsed: [UsageWindow] = windows.compactMap { spec in
            guard let entry = limits[spec.key] as? [String: Any],
                  let percent = (entry["used_percentage"] as? NSNumber)?.doubleValue
            else { return nil }
            let reset = (entry["resets_at"] as? NSNumber).map { Date(timeIntervalSince1970: $0.doubleValue) }
            // A window past its reset has rolled over and is empty again.
            let rolledOver = reset.map { $0 < now } ?? false
            return UsageWindow(id: spec.id, label: spec.label,
                               used: rolledOver ? 0 : max(0, min(1, percent / 100)),
                               resetsAt: rolledOver ? nil : reset)
        }
        guard !parsed.isEmpty else { throw UsageError.malformed }
        return ProviderUsage(name: "Claude", logo: "claude.svg", plan: nil, windows: parsed, fetchedAt: fetchedAt)
    }
}
