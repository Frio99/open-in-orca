<p align="center"><img src="icon.png" width="128" alt="Open in Orca"></p>

# Open in Orca

[中文](README.md)

By [@0xEcho99](https://x.com/0xEcho99)

> One click in Finder opens the current folder in [Orca](https://github.com/stablyai/orca) and starts a new chat.

This is an unofficial tool. It is not affiliated with the Orca team.

## What it does

- **Click the toolbar button**: opens the folder of the front Finder window
- **Drop folders on the button**: opens the dropped folders, several at once if you like

A folder that is not yet an Orca project is added as one. A folder that already is gets reused, never added twice. A project you hid from the sidebar shows again. Then a new Claude Code chat starts in that project and Orca switches to it. If Orca is not running, it is started first.

## Requirements

| Item | Requirement |
|---|---|
| System | macOS 13 or later |
| Chip | Apple silicon or Intel |
| Orca | The desktop app, latest recommended (tested on v1.4.283) |
| Agent | Claude Code installed and signed in inside Orca |

You do not need to install the `orca` command. The tool uses the one bundled with Orca. Windows and Linux are not supported.

## Download

**[Download the latest version (macOS)](https://github.com/Frio99/open-in-orca/releases/latest/download/Open.in.Orca.macOS.zip)**

## Install

1. Unzip and drag `Open in Orca.app` into Applications
2. Double-click it once in Applications and allow it as described below
3. Hold `⌘` and drag it from Applications onto the toolbar of a Finder window

### If macOS blocks it

The app is not signed with a paid Apple certificate, so macOS blocks the first launch. This is expected.

**macOS 15 or later**

1. When it is blocked, click **Done**. Do not click Move to Trash
2. Open **System Settings → Privacy & Security** and scroll to Security
3. Click **Open Anyway** next to Open in Orca and enter your password

Open Anyway only shows for about an hour after the block. If you do not see it, double-click the app again.

**macOS 14 or earlier**

Right-click the app, choose **Open**, then click **Open** again in the dialog.

**Or allow it from Terminal**

```bash
xattr -dr com.apple.quarantine "/Applications/Open in Orca.app"
```

This only removes the download quarantine flag from this app. It does not turn off Gatekeeper.

### Allow Finder access

On the first click, macOS asks whether it may control Finder. Choose Allow. It only uses this to read the path of the current folder. After an update macOS may ask again.

## FAQ

**It opened a different folder than I expected**

A click uses the folder of the front Finder window, not the selected folder. To open a selected folder, drop it on the button.

**Every click adds another chat**

Yes. Orca cannot yet switch to a folder project from its command line, so each click starts a new chat. To continue an old chat, open it from the Orca sidebar.

**"Finder access is needed"**

In System Settings → Privacy & Security → Automation, turn on Finder under Open in Orca.

**Recents or search results do not open**

They are not real folders. Open an actual folder first.

**"Could not open in Orca"**

Update Orca to the latest version, make sure it starts normally, and that Claude Code is signed in inside Orca.

## Security

- The tool makes no network requests, collects no data, and changes no Orca or system settings.
- What the agent may do in the new chat depends on the permissions you set in Orca. Only open folders you trust.

## How it works

A tiny native app: it reads the current Finder path, finds Orca on this Mac, and calls Orca's bundled `orca` command. `orca repo add` adds the project, `orca repo unhide` shows it again if it was hidden, then `orca agent launch` starts the chat. Source is in [`src/`](src).

## Build from source

Requires the Xcode Command Line Tools.

```bash
./tests/run.sh
./build.sh
```

## License

[MIT](LICENSE). The mark in the icon comes from Orca and is copyright Lovecast Inc. See the [third-party notices](THIRD_PARTY_NOTICES.md).
