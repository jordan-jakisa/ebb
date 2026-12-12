import SwiftUI

struct UsagePanel: View {
    @ObservedObject var store: UsageStore
    let quit: () -> Void

    private var loaded: [ProviderUsage] {
        store.entries.compactMap { if case .loaded(let usage) = $0.state { usage } else { nil } }
    }

    private var messages: [String] {
        store.entries.compactMap { if case .failed(let message) = $0.state { message } else { nil } }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !loaded.isEmpty {
                ForEach(loaded, id: \.name) { ProviderSection(usage: $0) }
            } else if messages.isEmpty {
                ProgressView().controlSize(.small).frame(maxWidth: .infinity, minHeight: 90)
            } else {
                EmptyUsage(message: messages.joined(separator: "\n"))
            }
            Divider().opacity(0.5)
            Footer(store: store, updated: loaded.map(\.fetchedAt).max(), quit: quit)
        }
        .padding(16)
        .frame(width: 320)
    }
}

private struct ProviderSection: View {
    let usage: ProviderUsage

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ProviderLogo(file: usage.logo).frame(width: 16, height: 16)
                Text(usage.name).font(.system(size: 15, weight: .semibold))
                if let plan = usage.plan {
                    Text(plan).font(.system(size: 12)).foregroundStyle(.secondary)
                }
            }
            VStack(spacing: 0) {
                ForEach(usage.windows) { window in
                    UsageRow(window: window)
                }
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 12)
            .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}

private enum Palette {
    static let bar = Color(red: 0.36, green: 0.52, blue: 0.55)
    static let low = Color(red: 0.72, green: 0.27, blue: 0.25)
}

private struct UsageRow: View {
    let window: UsageWindow
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isLow: Bool { window.remaining < 0.1 }

    var body: some View {
        HStack(spacing: 10) {
            Text(window.label).font(.system(size: 13))
            Spacer(minLength: 4)
            Text(Format.countdown(to: window.resetsAt) ?? "")
                .font(.system(size: 12).monospacedDigit())
                .foregroundStyle(.secondary)
            Meter(fraction: shown ? window.remaining : 0, tint: isLow ? Palette.low : Palette.bar)
                .frame(width: 52, height: 5)
            Text(Format.percent(window.remaining))
                .font(.system(size: 13, weight: .medium).monospacedDigit())
                .foregroundStyle(isLow ? Palette.low : .primary)
                .frame(width: 40, alignment: .trailing)
        }
        .frame(height: 30)
        .onAppear {
            if reduceMotion { shown = true; return }
            withAnimation(.easeOut(duration: 0.35)) { shown = true }
        }
    }
}

private struct Meter: View {
    let fraction: Double
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(.primary.opacity(0.1))
                Capsule().fill(tint)
                    .frame(width: max(fraction > 0 ? proxy.size.height : 0, proxy.size.width * fraction))
            }
        }
    }
}

private struct EmptyUsage: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle")
            .font(.system(size: 13))
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 90)
    }
}

private struct Footer: View {
    @ObservedObject var store: UsageStore
    let updated: Date?
    let quit: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            if let updated {
                Text("Updated \(updated, style: .relative) ago")
                    .font(.system(size: 12)).foregroundStyle(.secondary)
            }
            Spacer()
            FooterButton(symbol: "arrow.clockwise", help: "Refresh", spinning: store.isRefreshing) {
                Task { await store.refresh() }
            }
            FooterButton(symbol: "power", help: "Quit", action: quit)
        }
    }
}

private struct FooterButton: View {
    let symbol: String
    let help: String
    var spinning = false
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(hovering ? .primary : .secondary)
                .opacity(spinning ? 0.4 : 1)
                .frame(width: 26, height: 26)
                .background(.primary.opacity(hovering ? 0.08 : 0), in: Circle())
        }
        .buttonStyle(.plain)
        .help(help)
        .accessibilityLabel(help)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.12), value: hovering)
    }
}

/// Official provider mark bundled unmodified in Resources.
private struct ProviderLogo: View {
    let file: String

    var body: some View {
        if let url = Bundle.main.url(forResource: file, withExtension: nil),
           let image = NSImage(contentsOf: url) {
            Image(nsImage: image).resizable().scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        }
    }
}
