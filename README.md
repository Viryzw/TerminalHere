# TerminalHere

![Version 1.2.1](https://img.shields.io/badge/v1.2.1-2563EB?style=flat-square) ![Tested on macOS 26.5.1 (Tahoe)](https://img.shields.io/badge/macOS%2026.5.1-24292F?logo=apple&logoColor=white&style=flat-square) ![Apple silicon (M-series)](https://img.shields.io/badge/arm64-7C3AED?style=flat-square) ![Objective-C](https://img.shields.io/badge/Objective--C-0879BD?style=flat-square) ![Finder Sync](https://img.shields.io/badge/Finder%20Sync-16764F?style=flat-square) [![Download the latest release](https://img.shields.io/badge/Download-218739?logo=github&logoColor=white&style=flat-square)](https://github.com/Viryzw/TerminalHere/releases/latest)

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
