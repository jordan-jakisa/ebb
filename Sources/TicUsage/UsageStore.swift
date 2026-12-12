import Foundation
import Combine

@MainActor
final class UsageStore: ObservableObject {
    @Published private(set) var entries: [ProviderEntry] = [
        ProviderEntry(id: "claude", state: .loading),
        ProviderEntry(id: "codex", state: .loading),
    ]
    @Published private(set) var isRefreshing = false

    private let codex = CodexUsageClient()
    private let codexStaleAfter: TimeInterval = 30
    private var watcher: DispatchSourceFileSystemObject?
    private var codexTask: Task<Void, Never>?

    /// Claude reloads when Claude Code rewrites its file; Codex is asked when the panel opens. No polling.
    func start() {
        try? FileManager.default.createDirectory(at: UsageFile.directory, withIntermediateDirectories: true)
        reload()
        let descriptor = open(UsageFile.directory.path(percentEncoded: false), O_EVTONLY)
        guard descriptor >= 0 else { return }
        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: descriptor, eventMask: .write, queue: .main)
        source.setEventHandler { [weak self] in self?.reloadClaude() }
        source.setCancelHandler { close(descriptor) }
        source.resume()
        watcher = source
    }

    func reload() {
        reloadClaude()
        if case .loaded(let usage) = state(of: "codex"),
           Date.now.timeIntervalSince(usage.fetchedAt) < codexStaleAfter { return }
        reloadCodex()
    }

    func refresh() async {
        isRefreshing = true
        reloadClaude()
        reloadCodex()
        await codexTask?.value
        try? await Task.sleep(for: .milliseconds(400))
        isRefreshing = false
    }

    private func state(of id: String) -> UsageState? { entries.first { $0.id == id }?.state }

    private func set(_ id: String, _ state: UsageState) {
        guard let index = entries.firstIndex(where: { $0.id == id }), entries[index].state != state else { return }
        entries[index].state = state
    }

    private func reloadClaude() {
        do {
            set("claude", .loaded(try UsageFile.load()))
        } catch {
            if case .loaded = state(of: "claude"), case UsageError.malformed = error { return }
            set("claude", .failed(error.localizedDescription))
        }
    }

    private func reloadCodex() {
        guard codexTask == nil else { return }
        codexTask = Task { [weak self] in
            guard let self else { return }
            defer { codexTask = nil }
            do {
                set("codex", .loaded(try await codex.fetch()))
            } catch {
                if case .loaded = state(of: "codex"), case UsageError.timeout = error { return }
                set("codex", .failed(error.localizedDescription))
            }
        }
    }
}
