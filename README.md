# Ebb

A small macOS menu bar app that shows how much of your Claude and Codex plan limits you have left.

<p align="center">
  <img src="assets/ebb-popover.png" alt="Ebb showing Claude and Codex usage">
</p>

Click the icon in the menu bar and a panel shows, for each provider:

- the plan limit windows (5 hours, 7 days, 30 days) and the percent left in each
- the time until each window resets
- a bar that turns red when a window drops under 10%

It is built with Swift, AppKit and SwiftUI, and it is light on resources: no polling, no background requests, about 70 MB and 0.1% CPU when idle.

To read how I use it to make one weekly Claude quota last the whole week, see [How I manage my AI usage in 2026](https://jordanjakisa.me/writing/how-i-manage-my-ai-usage-in-2026).

## Where the numbers come from

Ebb only uses documented sources and never reads, stores or sends your login tokens.

| Provider | Source | Documented at |
|---|---|---|
| Claude | The `rate_limits` JSON that Claude Code passes to its status line command. A small script saves it to `~/Library/Application Support/TicUsage/statusline.json`, and Ebb watches that file. | [Claude Code status line](https://code.claude.com/docs/en/statusline) |
| Codex | `account/rateLimits/read` from `codex app-server`, started on demand and then closed. Codex handles its own sign-in. | [Codex app-server](https://learn.chatgpt.com/docs/app-server.md) |

Anthropic's terms do not allow third-party tools to collect or reuse Claude subscription tokens, so Ebb does not call the undocumented usage endpoint behind `/usage`. The cost is that Claude numbers update only while Claude Code is running.

## Requirements

- macOS 14 or later and Xcode (for the Swift toolchain)
- Claude Code on a Pro, Max or Ultra plan, for the Claude section
- The Codex CLI signed in with ChatGPT (`codex login`), for the Codex section

Either provider is optional. A section appears once its data is available.

## Install

```sh
git clone https://github.com/jordan-jakisa/ebb.git
cd ebb
./scripts/install.sh
```

The script builds the app, copies it to `/Applications/Ebb.app` and starts it. It also adds a `statusLine` entry to `~/.claude/settings.json` (with a backup at `settings.json.bak-ticusage`) unless you already have one. If you use your own status line, call `scripts/statusline.sh` from it with the same JSON on stdin.

Send one message in Claude Code and the Claude section fills in.

## How it works

- `UsageFile` parses the Claude status line JSON. `CodexUsageClient` asks `codex app-server` for limits.
- `UsageStore` holds one entry per provider. Claude reloads when its file changes. Codex is asked when the panel opens, if the last answer is over 30 seconds old, and on refresh.
- `StatusController` owns the menu bar item and the popover. `UsageViews` is the SwiftUI panel.
- A window past its reset time is shown as full again, because the limit has rolled over.

## Limits

- Only the 5-hour and 7-day Claude windows are available from the status line. There is no per-model breakdown and no plan name.
- The Codex docs do not say which window is the 5-hour or weekly one, so Ebb labels each window by its length.
- Codex's `app-server` sign-in is documented as not permitted for commercial or hosted services. Ebb is a local personal tool. Check the current terms before building anything commercial on it.

## Brand assets

The Claude and OpenAI marks in `assets/` are downloaded unmodified from each company's own site (see `assets/SOURCES.md`). They are trademarks of Anthropic and OpenAI, used only to label each provider's usage. Ebb is not affiliated with or endorsed by either company.
