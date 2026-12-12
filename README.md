# TerminalHere

![Version 1.2.1](https://img.shields.io/badge/version-1.2.1-2563EB?style=flat-square) ![Tested on macOS 26.5.1 (Tahoe)](https://img.shields.io/badge/macOS-26.5.1-111827?style=flat-square&logo=apple&logoColor=white) ![Apple silicon (M-series)](https://img.shields.io/badge/Apple%20silicon-M--series-7C3AED?style=flat-square) ![Language: Objective-C](https://img.shields.io/badge/language-Objective--C-0284C7?style=flat-square) ![Extension: Finder Sync](https://img.shields.io/badge/extension-Finder%20Sync-168558?style=flat-square)

Right-click empty space in a Finder folder and choose **TerminalHere** to open Terminal there.

**Tested on** Apple silicon (M-series) running macOS 26.5.1 (Tahoe).

Feel free to fork this repository to add support for Intel Macs or other macOS versions.

## Install

1. Open the DMG and drag **TerminalHere** to **Applications**.
2. Eject the DMG and launch **TerminalHere** from **Applications**.
3. Click **Open System Settings**, enable **TerminalHere** under **File Providers**, then click **Done**.

The app is not notarized. If macOS blocks it, [build from source](#build-from-source).

## Build from source

Install the Xcode Command Line Tools if needed.

```bash
xcode-select --install
```

Build from the repository root.

```bash
bash build.sh
```

Move `build/TerminalHere.app` to **Applications** and follow the activation steps above.

## Finder menu

Disable the menu.

```bash
pluginkit -e ignore -i io.github.viryzw.TerminalHere.Menu
```

Enable the menu.

```bash
pluginkit -e use -i io.github.viryzw.TerminalHere.Menu
```

## Uninstall

Disable the menu, then unregister the extension.

```bash
pluginkit -r /Applications/TerminalHere.app/Contents/PlugIns/TerminalHereMenu.appex
```

Move `/Applications/TerminalHere.app` to the Trash.
