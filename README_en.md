<p align="center">
  <img src="assets/image/icon_512.png" width="120" alt="ApkInfoToolPlus">
</p>

<h1 align="center">ApkInfoToolPlus</h1>

<p align="center">
  <strong>A fork of <a href="https://github.com/huanfeng/ApkInfoTool">huanfeng/ApkInfoTool</a> with a few additional features, independently maintained by a different maintainer.</strong><br>
</p>

<p align="center">
  <strong>Lightweight yet powerful cross-platform Android package analyzer and installer</strong><br>
  Drag, drop, done — simple and intuitive.
</p>

<p align="center">
  <a href="https://github.com/venti1112/ApkInfoToolPlus/releases/latest"><img src="https://img.shields.io/github/v/release/venti1112/ApkInfoToolPlus?style=flat-square&color=28a745" alt="Release"></a>
  <a href="https://github.com/venti1112/ApkInfoToolPlus/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/venti1112/ApkInfoToolPlus/build.yml?style=flat-square" alt="Build"></a>
  <a href="https://github.com/venti1112/ApkInfoToolPlus/blob/main/LICENSE"><img src="https://img.shields.io/github/license/venti1112/ApkInfoToolPlus?style=flat-square" alt="License"></a>
  <img src="https://img.shields.io/badge/Platform-Windows%20%7C%20macOS%20%7C%20Linux-blue?style=flat-square" alt="Platform">
  <a href="https://github.com/venti1112/ApkInfoToolPlus/stargazers"><img src="https://img.shields.io/github/stars/venti1112/ApkInfoToolPlus?style=flat-square" alt="Stars"></a>
</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README_en.md">English</a>
</p>

---

## Highlights

📦 **All Formats** — APK / XAPK / APKM / APKS with automatic split structure and OBB detection

🔍 **Deep Analysis** — Package name, version, SDK levels, permissions, activities, signatures, file hashes (MD5/SHA1)

📋 **Split Package Details** — Clear view of split APK lists and OBB file lists for XAPK/APKM/APKS

🎨 **Icon Preview & Export** — Renders PNG / WebP / XML adaptive icons (including gradient vectors), multi-candidate switching, export as PNG / SVG / raw, configurable icon display size (2 or 3 rows)

📝 **File Renaming** — Rename APK / XAPK / APKM / APKS files by custom rules

🚀 **One-Click ADB Install** — Handles split APK installs and OBB push automatically

⬇️ **One-Click Dependency Download** — Download adb / aapt2 / apksigner directly from Settings, no manual Android SDK setup needed

🧩 **Built-in Parser** — Pure Dart APK parser, no aapt2 dependency needed — faster parsing with obfuscated APK support

🌍 **Multi-Language & Themes** — Simplified Chinese, Traditional Chinese, English, Japanese, Korean; customizable theme colors

## Screenshots

<!-- Add screenshots or GIF demos here -->
<!-- <p align="center">
  <img src="screenshots/main.png" width="800" alt="Main UI">
</p> -->

> Screenshots coming soon — download and try it out!

## Installation

### Package Managers

> ApkInfoToolPlus does not yet publish an independent Scoop bucket or Homebrew tap. The upstream package sources do not install this project.

### Manual Download

Grab the latest release for your platform from [Releases](https://github.com/venti1112/ApkInfoToolPlus/releases/latest):

| Platform | Format | Notes |
|----------|--------|-------|
| Windows x64 | `.exe` | Installer |
| Windows x64 | `.zip` | Portable, run directly |
| Windows ARM64 | `.zip` | Portable, run directly |
| macOS | `.dmg` | Disk image (universal by default, plus an ARM64-only build) |
| Linux x64 | `.AppImage` | Executable |
| Linux ARM64 | `.AppImage` | Executable |

## Built-in APK Parser

The **built-in parser engine** is implemented entirely in Dart and can parse APK files without requiring any external tools:

- Binary XML decompression and structured AndroidManifest.xml parsing
- Full resources.arsc parsing (string pools, resource values, type configs, etc.)
- BCP-47 packed locale support (e.g., `ast`, `sr-Latn`, `zh-Hans-CN`)
- Deep compatibility with obfuscated APKs (invalid path filtering, non-standard attribute tolerance)
- aapt2 dump badging style text output

> You can switch between aapt2 and the built-in engine in Settings. Advanced features like signature verification still require Android SDK tools.

> The built-in parser is still being actively improved. If you encounter any issues, please provide feedback.

## Comparison

| Capability | ApkInfoToolPlus | CLI aapt | Other GUI Tools |
|------------|:---:|:---:|:---:|
| XAPK / APKM / APKS support | ✅ | ❌ | ⚠️ Partial |
| Full adaptive icon rendering | ✅ | ❌ | ❌ |
| Built-in parsing (no aapt2) | ✅ | — | ❌ |
| Drag & drop | ✅ | ❌ | ✅ |
| Cross-platform (Win/Mac/Linux) | ✅ | ✅ | ⚠️ Partial |
| One-click ADB install | ✅ | ❌ | ⚠️ Partial |
| Icon export PNG/SVG | ✅ | ❌ | ❌ |

## Development

This project is built with [Flutter](https://flutter.dev/). With Flutter SDK installed:

```bash
# Get dependencies
flutter pub get

# Run code generation
dart run build_runner build

# Run in debug mode
flutter run

# Build release
flutter build windows   # Windows
flutter build macos     # macOS
flutter build linux     # Linux
```

## Internationalization

The app supports the following languages. Language files are located in `assets/i18n`:

| Language | Code |
|----------|------|
| Simplified Chinese | `zh-CN` |
| Traditional Chinese (Hong Kong, China) | `zh-HK` |
| Traditional Chinese (Taiwan, China) | `zh-TW` |
| English | `en` |
| Japanese | `ja` |
| Korean | `ko` |

## Platform Notes

**macOS**
- Not fully tested — please [open an issue](https://github.com/venti1112/ApkInfoToolPlus/issues) if you encounter problems
- Sandbox restrictions limit the rename feature; only built-in adb/aapt2 can be used
- apksigner requires Java Runtime and is not bundled on macOS
- No developer certificate — first launch requires manual trust: `System Settings → Privacy & Security → Open Anyway`

**Icon Display**
- Rendering of XML adaptive icons may differ slightly from the actual device display

## Android SDK Tools (Optional)

The built-in parser covers most use cases. For ADB installation or signature verification, you can download the required tools (adb / aapt2 / apksigner) with one click in the app **Settings** — no manual Android SDK setup needed.

On Linux arm64, the app automatically downloads aarch64 static tools built from AOSP source by the community. apksigner still requires a Java runtime on the system.

## Contributing

Contributions are welcome!

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Upstream & Acknowledgments

- Derived from [huanfeng/ApkInfoTool](https://github.com/huanfeng/ApkInfoTool); thanks to the original author and contributors for their open-source work
- App icon created with [AppIcon Forge](https://github.com/zhangyu1818/appicon-forge)

## License

This project is licensed under the [MIT License](LICENSE).

**Copyright**: © 2024 huanfeng and © 2026 venti1112. All rights reserved.
