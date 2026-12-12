import Foundation

/// Reads Codex plan limits through the documented `codex app-server` JSON-RPC (`account/rateLimits/read`).
/// Codex owns the sign-in; this app never touches its credentials.
struct CodexUsageClient {
    private static let candidates = ["/opt/homebrew/bin/codex", "/usr/local/bin/codex"]

    func fetch() async throws -> ProviderUsage {
        guard let executable = Self.candidates.first(where: FileManager.default.isExecutableFile) else {
            throw UsageError.codexMissing
        }
        let process = Process()
        let input = Pipe(), output = Pipe()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = ["app-server"]
        process.standardInput = input
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        process.environment = ["PATH": "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin",
                               "HOME": NSHomeDirectory()]
        try process.run()
        defer { if process.isRunning { process.terminate() } }

        let requests = [
            #"{"method":"initialize","id":0,"params":{"clientInfo":{"name":"tic_usage","title":"TicUsage","version":"0.1.0"}}}"#,
            #"{"method":"initialized","params":{}}"#,
            #"{"method":"account/rateLimits/read","id":2}"#,
        ]
        try input.fileHandleForWriting.write(contentsOf: Data((requests.joined(separator: "\n") + "\n").utf8))

        return try await withThrowingTaskGroup(of: ProviderUsage.self) { group in
            group.addTask {
                for try await line in output.fileHandleForReading.bytes.lines {
                    guard let object = try? JSONSerialization.jsonObject(with: Data(line.utf8)) as? [String: Any],
                          (object["id"] as? Int) == 2 else { continue }
                    guard let result = object["result"] as? [String: Any] else { throw UsageError.codexSignedOut }
                    return try Self.parse(result, now: .now)
                }
                throw UsageError.malformed
            }
            group.addTask {
                try await Task.sleep(for: .seconds(15))
                process.terminate()
                throw UsageError.timeout
            }
            defer { group.cancelAll(); if process.isRunning { process.terminate() } }
            return try await group.next()!
        }
    }

    static func parse(_ result: [String: Any], now: Date) throws -> ProviderUsage {
        guard let limits = result["rateLimits"] as? [String: Any] else { throw UsageError.malformed }
        let windows: [UsageWindow] = ["primary", "secondary"].compactMap { key in
            guard let entry = limits[key] as? [String: Any],
                  let percent = (entry["usedPercent"] as? NSNumber)?.doubleValue,
                  let minutes = (entry["windowDurationMins"] as? NSNumber)?.intValue
            else { return nil }
            let reset = (entry["resetsAt"] as? NSNumber).map { Date(timeIntervalSince1970: $0.doubleValue) }
            let rolledOver = reset.map { $0 < now } ?? false
            let label = Format.window(minutes: minutes)
            return UsageWindow(id: label, label: label,
                               used: rolledOver ? 0 : max(0, min(1, percent / 100)),
                               resetsAt: rolledOver ? nil : reset)
        }
        guard !windows.isEmpty else { throw UsageError.malformed }
        let plan = (limits["planType"] as? String).map { $0.capitalized }
        return ProviderUsage(name: "Codex", logo: "openai.png", plan: plan, windows: windows, fetchedAt: now)
    }
}
