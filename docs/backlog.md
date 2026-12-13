# Backlog

## Open
- Confirm in the real menu bar that the ring, percent and popover render (screen capture permission not granted to Claude, so unseen). (2026-12-12)
- Antigravity: add via `agy usage --json` once installed (documented, CLI 1.5.22+). (2026-12-12)
- Copilot: documented usage endpoint needs a classic PAT and gives consumption only; not planned. (2026-12-12)

## Done
- 2026-12-13 · README links the blog post https://jordanjakisa.me/writing/how-i-manage-my-ai-usage-in-2026 (live, 200) under the intro.

## Decisions
- 2026-12-12 · Swift package, AppKit `NSStatusItem` + `NSPopover` with SwiftUI content. Shows percent remaining, matching Jordan's reference screenshot.
- 2026-12-12 · Data source is Claude Code's documented status line `rate_limits` JSON (code.claude.com/docs/en/statusline), written to `~/Library/Application Support/TicUsage/statusline.json` by `scripts/statusline.sh`. The first version read the OAuth token and called `/api/oauth/usage`; dropped because code.claude.com/docs/en/legal-and-compliance says developers may not "collect, store, or intermediate Claude.ai credentials or session tokens" or "route requests through Free, Pro, Max, or Ultra plan credentials", and no usage API is documented. Cost: only 5h and 7d windows (no per-model), and data updates only while Claude Code is active.
- 2026-12-12 · No polling: the app reloads when the file changes (directory watcher) and when the popover opens.
- 2026-12-12 · Codex data comes from `codex app-server` `account/rateLimits/read` (documented at learn.chatgpt.com/docs/app-server.md), spawned on launch, on panel open (if older than 30 s) and on refresh, then exited. Codex owns the sign-in; no token is read. Window labels come from `windowDurationMins` (the docs do not map primary/secondary to 5h or weekly). Docs say app-server auth is not permitted for commercial or hosted services; this is a local personal tool.
