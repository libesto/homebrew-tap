# Libesto Homebrew Tap

[![Update Casks](https://github.com/libesto/homebrew-tap/actions/workflows/update-casks.yml/badge.svg?branch=master)](https://github.com/libesto/homebrew-tap/actions/workflows/update-casks.yml)

An unofficial Homebrew tap maintained by `libesto`. It provides macOS apps from their respective publishers.

## Install

Add and trust the tap once:

```sh
brew tap libesto/tap
brew trust libesto/tap
```

Install an app with its cask token:

```sh
brew install --cask gifski
```

## Available apps

| App | Description | Compatibility | Install |
| --- | --- | --- | --- |
| [Gifski](https://github.com/sindresorhus/Gifski) | Convert videos to high-quality GIFs. | macOS 26 (Tahoe) or later | `brew install --cask gifski` |
| [LangSwitcher](https://github.com/reg2005/langSwitcher) | Convert text typed with the wrong keyboard layout. | macOS 13 (Ventura) or later | `brew install --cask langswitcher` |
| [Open Tangerine](https://github.com/sintaxerrorpvtltd/Open-Tangerine) | Local file converter and toolbox. | macOS 15 (Sequoia) or later | `brew install --cask open-tangerine` |
| [UnblockPro](https://github.com/by-sonic/unblock-pro) | DPI bypass for Discord and YouTube. | Apple silicon and Intel; see the publisher for macOS requirements. | `brew install --cask unblock-pro` |

### Open Tangerine first launch

The available Open Tangerine build is an ad-hoc-signed developer trial and is not notarized. macOS may block it on first launch. Follow the publisher's per-app opening instructions; do not disable Gatekeeper globally.

Gifski is distributed here using its non-App-Store build. The publisher updates that build manually; this tap follows the version and download link published in the Gifski README.

## Updates

The tap checks upstream GitHub releases every six hours and updates cask versions and checksums when new releases are available. Gifski is checked against its published non-App-Store download instead. The workflow badge above shows the latest update workflow result.

To upgrade installed casks:

```sh
brew upgrade --cask
```

Homebrew does not automatically upgrade every installed cask when a new version becomes available. Run the command above to check for and install updates. For details about a specific cask, use `brew info --cask <token>`.
