<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/banner-dark.png">
  <img src="docs/images/banner.png" alt="MacBuddy" width="420">
</picture>

<h3>Tiny friends for your Mac.</h3>

<p>
  MacBuddy puts tiny pixel versions of your favourite Apple gear on your desktop.<br>
  They follow your pointer, line up behind each other, take naps, panic when you pick them up<br>
  and fly back home on a parachute or a jetpack.
</p>

<p>
  <a href="https://github.com/sinqanz/macbuddy/releases/latest"><img src="https://img.shields.io/github/v/release/sinqanz/macbuddy?style=for-the-badge&label=Release&color=6C5CE7&labelColor=1E1B4B" alt="Latest release"></a>
  <a href="https://github.com/sinqanz/macbuddy/releases"><img src="https://img.shields.io/github/downloads/sinqanz/macbuddy/total?style=for-the-badge&label=Downloads&color=8B5CF6&labelColor=1E1B4B" alt="Downloads"></a>
  <a href="https://github.com/sinqanz/macbuddy/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/sinqanz/macbuddy/build.yml?branch=main&style=for-the-badge&label=Build&labelColor=1E1B4B" alt="Build status"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/sinqanz/macbuddy?style=for-the-badge&label=License&color=6C5CE7&labelColor=1E1B4B" alt="License"></a>
</p>

<p>
  <img src="https://img.shields.io/badge/Swift-5.8+-8B5CF6?style=flat-square&logo=swift&logoColor=white&labelColor=2E1065" alt="Swift 5.8+">
  <img src="https://img.shields.io/badge/SwiftUI_+_AppKit-native-8B5CF6?style=flat-square&logo=apple&logoColor=white&labelColor=2E1065" alt="SwiftUI and AppKit">
  <img src="https://img.shields.io/badge/macOS-13_Ventura+-8B5CF6?style=flat-square&logo=apple&logoColor=white&labelColor=2E1065" alt="macOS 13 Ventura or later">
  <img src="https://img.shields.io/badge/Intel_+_Apple_silicon-universal-8B5CF6?style=flat-square&labelColor=2E1065" alt="Universal app">
</p>

<p>
  <a href="#download"><b>Download</b></a>
  &nbsp;·&nbsp;
  <a href="#meet-the-buddies"><b>Meet the buddies</b></a>
  &nbsp;·&nbsp;
  <a href="#features"><b>Features</b></a>
  &nbsp;·&nbsp;
  <a href="#building-from-source"><b>Build from source</b></a>
</p>

<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/hero-dark.png">
  <img src="docs/images/hero-light.png" alt="Pixel buddies on a desktop: one dangling from the mouse pointer in a panic, others walking over, one floating down on a parachute and one flying on a jetpack, next to the MacBuddy settings window" width="920">
</picture>

<br>
<br>

<img src="docs/images/parade.gif" alt="All nine buddies walking in a line" width="720">

</div>

<br>

## Meet the buddies

<table>
  <tr>
    <td align="center" width="25%"><img src="docs/images/buddy-bondi.gif" width="96" alt="Bondi"><br><b>Bondi</b><br><sub>Translucent, blue and totally 1998.</sub></td>
    <td align="center" width="25%"><img src="docs/images/buddy-pod.gif" width="96" alt="Pod"><br><b>Pod</b><br><sub>Knows a thousand songs by heart.</sub></td>
    <td align="center" width="25%"><img src="docs/images/buddy-buds.gif" width="96" alt="Buds"><br><b>Buds</b><br><sub>Small case, big ears.</sub></td>
    <td align="center" width="25%"><img src="docs/images/buddy-watch.gif" width="96" alt="Watch"><br><b>Watch</b><br><sub>Counts every step you take.</sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/images/buddy-homey.gif" width="96" alt="Homey"><br><b>Homey</b><br><sub>Small speaker, big heart.</sub></td>
    <td align="center" width="25%"><img src="docs/images/buddy-book.gif" width="96" alt="Book"><br><b>Book</b><br><sub>Thin, light and full of ideas.</sub></td>
    <td align="center" width="25%"><img src="docs/images/buddy-pocket.gif" width="96" alt="Pocket"><br><b>Pocket</b><br><sub>Has an island at the top. Sound familiar?</sub></td>
    <td align="center" width="25%"><img src="docs/images/buddy-spinny.gif" width="96" alt="Spinny"><br><b>Spinny</b><br><sub>Please wait… it’s rolling your way.</sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/images/buddy-classic.gif" width="96" alt="Classic"><br><b>Classic</b><br><sub>Saying hello since 1984.</sub></td>
  </tr>
</table>

Every buddy is a 16 × 16 pixel sprite with its own walk, blink, nap, happy face and panic. They're original pixel characters inspired by Apple gear, made for MacBuddy. Got an idea for the next one? [Suggest a buddy](https://github.com/sinqanz/macbuddy/issues/new?template=buddy-idea.yml).

## Features

<table>
  <tr>
    <td width="33%" valign="top">
      <h3>Follows your pointer</h3>
      Your buddies walk over to the pointer and stop right next to it, never on top of it. Move fast and they break into a run.
    </td>
    <td width="33%" valign="top">
      <h3>Lines up</h3>
      Pick a few and they form a little conga line behind each other, in the order you chose them.
    </td>
    <td width="33%" valign="top">
      <h3>Takes naps</h3>
      Leave the pointer alone for a few seconds and they doze off, with a sleepy “z” floating up.
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <h3>Loves a pat</h3>
      Click a buddy and it jumps for joy with a little heart.
    </td>
    <td width="33%" valign="top">
      <h3>Roams freely</h3>
      Rather leave them to it? Switch to Roam Freely and they wander around the screen on their own.
    </td>
    <td width="33%" valign="top">
      <h3>Never in the way</h3>
      Clicks pass straight through everywhere except the buddies themselves. Control-Option-B hides them in a flash. No Dock icon, just a small pixel icon in the menu bar.
    </td>
  </tr>
</table>

### Pick them up

Grab a buddy with the pointer and drag it around. It panics: wide eyes, open mouth, arms flailing and legs dangling. Let go and it flies straight back to where it was. Going down, it opens a rainbow parachute. Going up or across the screen, it fires up its jetpack.

<p align="center">
  <img src="docs/images/lift.gif" alt="Bondi gets picked up by the pointer, panics, and floats back down on a rainbow parachute" height="240">
  &nbsp;&nbsp;&nbsp;
  <img src="docs/images/jetpack.gif" alt="Pocket flies back home on its jetpack" height="200">
</p>

## Download

<table>
  <tr>
    <td><b>macOS 13+</b></td>
    <td>
      <a href="https://github.com/sinqanz/macbuddy/releases/latest/download/MacBuddy-macos.dmg"><img src="https://img.shields.io/badge/Intel_+_Apple_silicon-.dmg-6C5CE7?style=for-the-badge&labelColor=1E1B4B" alt="Download MacBuddy for macOS"></a>
    </td>
  </tr>
</table>

### Is it safe to install?

MacBuddy isn't signed with a paid Apple developer certificate yet, so macOS shows a warning the first time you open it. Instead of a certificate, you get something you can check yourself:

- **The code is public.** Everything MacBuddy does is in this repository.
- **The disk image is built by GitHub.** Every release is built by [GitHub Actions](.github/workflows/release.yml) straight from this code, not on someone's computer.
- **Every download can be verified.** Releases come with a `SHA256SUMS.txt` file and a GitHub build attestation that proves the file came from this repository:

  ```sh
  gh attestation verify MacBuddy-macos.dmg --repo sinqanz/macbuddy
  ```

<details>
<summary><b>Opening MacBuddy the first time</b></summary>

<br>

1. Open the disk image and drag **MacBuddy** into **Applications**.
2. Open MacBuddy once and close the warning.
3. Go to **System Settings › Privacy & Security**, scroll down and click **Open Anyway**.

</details>

## Getting started

1. Open MacBuddy. Bondi shows up next to your pointer and the settings window opens.
2. Click the buddies you want. The numbers show the order they line up in.
3. Close the window. MacBuddy keeps running in the menu bar, where you can open the settings again, pat everyone or quit.
4. Click a buddy for a pat, or drag it somewhere and watch it fly home.

<div align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/settings-dark.png">
  <img src="docs/images/settings-light.png" alt="The MacBuddy settings window with a card for every buddy, the mode, and sliders for speed and size" width="560">
</picture>
</div>

## Privacy

MacBuddy runs entirely on your Mac. There are no accounts, no analytics and no network requests, and it doesn't ask for any permissions. It looks at where the pointer is so your buddies know where to walk, and only sees clicks that land on a buddy. Nothing is recorded or stored apart from your settings.

## Building from source

MacBuddy is written in Swift with SwiftUI and AppKit. You need macOS 13 or later and the Xcode Command Line Tools (`xcode-select --install`). No Xcode project, no dependencies.

```sh
git clone https://github.com/sinqanz/macbuddy.git
cd macbuddy
./build.sh
```

| Command | What it does |
|---------|--------------|
| `./build.sh` | Builds `MacBuddy.app` for Intel and Apple silicon and packs it into `dist/MacBuddy-macos.dmg` |
| `build/MacBuddy.app/Contents/MacOS/MacBuddy --check-sprites` | Checks that every sprite is the right size and only uses its own colours |
| `build/MacBuddy.app/Contents/MacOS/MacBuddy --render-sprites docs/images` | Draws the buddy GIFs and the parade in this README |
| `swiftc -O -o build/promo Tools/promo/main.swift Sources/Sprites.swift && build/promo docs/images build/icon-1024.png` | Draws the banner, the hero and the social preview |

### Adding a buddy

Every buddy lives in `Sources/Sprites.swift`: 14 rows of 16 characters for the body, a colour for each character, where its face sits and which row its arms come out of. MacBuddy draws the face, the feet and the arms, and with them every pose from blinking to the parachute. Run `--check-sprites` to make sure the new one is drawn right.

## Contributing

Buddy ideas, bug reports and pull requests are welcome. The easiest way to help is to [suggest a buddy](https://github.com/sinqanz/macbuddy/issues/new?template=buddy-idea.yml).

## License

MacBuddy is released under the [Apache License 2.0](LICENSE).

<br>

<div align="center">
  <sub>Apple, Mac, macOS, iMac, iPod, AirPods, Apple Watch, HomePod, MacBook and iPhone are trademarks of Apple Inc. MacBuddy is an independent fan project and isn't affiliated with or endorsed by Apple. The buddies are original pixel characters inspired by Apple gear.</sub>
</div>
