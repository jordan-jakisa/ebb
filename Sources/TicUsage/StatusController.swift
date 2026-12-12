import AppKit
import SwiftUI

@MainActor
final class StatusController: NSObject, NSPopoverDelegate {
    private let store = UsageStore()
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let popover = NSPopover()

    func start() {
        popover.behavior = .transient
        popover.animates = true
        popover.delegate = self

        if let button = item.button {
            button.target = self
            button.action = #selector(toggle)
            button.image = StatusIcon.ebb()
            button.setAccessibilityLabel("Ebb, AI usage")
        }
        store.start()
    }

    @objc private func toggle() {
        if popover.isShown { popover.performClose(nil); return }
        guard let button = item.button else { return }
        // Fresh content each open so the bars animate in; released on close.
        let host = NSHostingController(rootView: UsagePanel(store: store) { NSApp.terminate(nil) })
        popover.contentViewController = host
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
        store.reload()
    }

    func popoverDidClose(_ notification: Notification) {
        popover.contentViewController = nil
    }
}
