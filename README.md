# AirCard

> After iOS 27.2, AirCard became history, but I revived it with hotd0g and worse_query.

**Native on-device Apple Wallet card skinner for iOS — pure UIKit, 0% SwiftUI.**

AirCard runs directly on your iPhone and customizes Apple Wallet / Apple Pay card faces without a Mac, USB cable, or jailbreak. It reads and writes Wallet card artwork through the embedded **hotd0g** / **worse_query** sandbox-access layer (a subset of WQ Files).

> **Disclaimer:** This project is not affiliated with, endorsed by, or sponsored by Apple Inc. Use at your own risk. Modifying Wallet pass files may affect system stability. Keep backups before applying skins.

---

## Features

- 🎨 **Custom card skins** — pick any photo, pan/zoom to frame the 1536×969 card artwork, and write `cardBackgroundCombined@3x.png`, `@2x.png` and `.pdf` into the card's `.pkpass` folder. Wallet's `FrontFace`, `PlaceHolder` and `Preview` caches are cleared so the face is rebuilt.
- ⚡ **Bulk customization** — apply one design to every listed card at once.
- 📱 **Direct card detection** — reads `/var/mobile/Library/Passes/Cards` directly; no Mac, USB cable, or device log streaming required. Card names and last-four digits come from each pass's `pass.json` when available.
- 🧹 **Card-face filtering** — only payment and transit card faces are listed. Boarding passes, event tickets, coupons, generic passes and keys are filtered out.
- ♻️ **Restore original card face** — original files are backed up before overwriting (and created-file state is recorded). Each card's detail page has **Restore Original**, which writes the original artwork back (or removes files AirCard created) and clears Wallet's render cache.
- 🖼 **Built-in card artwork fallbacks** — reads `cardBackgroundCombined` assets, alternate card background names, PDF card faces, and Wallet's rendered `.cache` / `.pkcache` face images so transit cards like JR East / JR West show their original artwork.
- 🛠 **Access diagnostics** — choose the access route (`Automatic`, `Prefer hotd0g`, `worse_query only`), pick a hotd0g relay folder under **On My iPhone**, inspect the access log, and copy diagnostics.
- 📂 **Visible backups** — backups live in AirCard's Documents folder and are visible in the system Files app under **On My iPhone → AirCard → Backups**; Settings shows the backup count and path.

---

## System Support

**Hotd0g is a sandbox escape for iOS 15.0 to 27.3 (RC).**

| iOS Version | Access Route | Notes |
| --- | --- | --- |
| **iOS 15.0 – 18.x** | `hotd0g` | Needs a relay folder on devices where no FileProvider carrier is found automatically |
| **iOS 26 – 27.3 beta 1** | `worse_query` (with App Group) → `hotd0g` fallback | Standard build uses an App Group for `worse_query`; hotd0g-only build has no App Group |
| **iOS 27.3 beta 2+** | `hotd0g` | `worse_query` is patched on these builds |
| **TrollStore devices** | Direct no-sandbox access | Use the `AirCard-trollstore.tipa` build |

- **Minimum deployment target:** iOS 15.0 (arm64), built for iPhone.
- **Access layer:** `hotd0g` works on iOS 15.0 – 27.3 (RC); `worse_query` works on iOS 26 – 27.3 beta 1 when an App Group is signed.
- If **hotd0g Carrier** shows **Needs relay folder** in Settings, choose any regular folder under **On My iPhone** (e.g. create a folder named `AirCard` in the Files app).

---

## Which Build to Install

| Package | When to use | How to install |
| --- | --- | --- |
| `AirCard.ipa` | Standard build (`worse_query` first, `hotd0g` fallback) | Sideload with AltStore / SideStore / Sideloadly with App Group `group.sb.moe.aircard` enabled |
| `AirCard-hotd0g-only.ipa` | Sideloaders that cannot sign App Groups (`hotd0g` only) | Sideload normally |
| `AirCard-trollstore.tipa` | TrollStore devices (direct no-sandbox access) | Install with TrollStore only |
| `AirCard-unsigned.ipa` | Raw unsigned IPA (no `_CodeSignature`) | Sign with your own certificate / signing tool |

---

## How to Use

### First launch / file access

1. Install one of the builds above. For the standard build, make sure your sideloader signs the App Group `group.sb.moe.aircard`.
2. Open the **Settings** tab to check the current access mode.
   - If **hotd0g Carrier** says **Needs relay folder**, tap **Choose Relay Folder…** and select any regular folder under **On My iPhone**.
   - If access fails on a standard build, try setting **Access Route** to `Automatic` or `Prefer hotd0g`.

### Customize Wallet cards

1. Open **Wallet** once so iOS populates its card cache, then open **AirCard → Cards** and pull to refresh.
2. Tap a card (or the stack button to apply one design to all cards).
3. Choose **Choose Artwork…**, frame the image, and tap **Use Photo**.
4. Tap **Apply Skin** and confirm.
5. Force-close the **Wallet** app from the App Switcher (or reboot) to see the new card design.

The status icon in the top-right of the Cards screen shows a green check when access is ready, or an orange warning triangle when access needs attention (tap it to open Settings).

Only payment and transit card faces are listed; boarding passes, event tickets, coupons, keys and generic passes are hidden.

> **Apple Card:** The Apple Card uses dynamic vector rendering based on spending categories and cannot be skinned. Custom skins apply to standard debit/credit cards and transit cards.

### Restore the original card face

1. Open **AirCard → Cards** and tap the card.
2. Tap **Restore Original** and confirm.
3. Force-close **Wallet** (or reboot) to see the original card face.

Backups are stored in AirCard's Documents folder and can also be viewed in the system Files app:

**Files → On My iPhone → AirCard → Backups**

Backups are created when AirCard overwrites existing artwork files or removes Wallet cache files. If a card was never modified by AirCard, Restore Original is unavailable. Keep the AirCard app installed if you may want to restore later — uninstalling the app deletes its backup folder.

### Artwork format

Card artwork is rendered at **1536 × 969**. Whenever possible, provide an image with **square corners** — AirCard automatically crops and frames it for you, and Apple Wallet applies its own rounded card mask. Avoid pre-rounded corners or transparent edges (transparent corners can let the original card color show through); opaque PNG/JPEG works best.

#### Sample artwork

You can save the sample card face below to test AirCard ([`examples/suica-chiikawa-park.jpg`](examples/suica-chiikawa-park.jpg)):

<img src="examples/suica-chiikawa-park.jpg" alt="Sample Suica Chiikawa Park card artwork" width="420">

---

## Build From Source

Requires Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
xcodegen generate
./Scripts/build_ipa.sh
```

Built packages are written to `dist/`:

- `dist/AirCard.ipa`
- `dist/AirCard-hotd0g-only.ipa`
- `dist/AirCard-trollstore.tipa`
- `dist/AirCard-unsigned.ipa`
- `dist/SHA256SUMS.txt`, `dist/BUILD-INFO.txt`

To regenerate the app icon (macOS AppKit script):

```bash
swift Scripts/make_icon.swift AirCard/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon1024.png
```

---

## Architecture

| Path | Responsibility |
| --- | --- |
| `AirCard/App/AppDelegate.swift`, `SceneDelegate.swift` | UIKit scene lifecycle |
| `AirCard/App/RootTabBarController.swift` | 2-tab shell: **Cards**, **Settings** |
| `AirCard/App/CardsViewController.swift`, `CardDetailViewController.swift` | Card list, bulk apply, per-card artwork selection, flashing and original restore |
| `AirCard/App/ImageCropperViewController.swift` | Pan/zoom artwork framing rendered at 1536×969 |
| `AirCard/App/SettingsViewController.swift`, `LogViewController.swift`, `AboutViewController.swift` | Access setup, relay folder picker, route selection, backup summary, diagnostics, credits |
| `AirCard/App/PhotoPicker.swift`, `UI.swift` | Photo picker and shared UIKit helpers |
| `AirCard/Engine/AirCardEngine.swift` | Card scan/filter, flash, artwork fallbacks, backup discovery, restore, access status and low-level file helpers |
| `AirCard/Engine/CardAssets.swift` | PNG/PDF card artwork rendering |
| `Vendor/WQAccess/` | WQ Files sandbox-access subset (`worse_query` / `hotd0g`) |

All UI is built with UIKit programmatically — there is no SwiftUI import anywhere in the app.

---

## Credits & License

This app embeds GPL-3.0-or-later code from **WQ Files** and is released under **GPL-3.0-or-later** — see [`LICENSE`](LICENSE) and [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

- **hotd0g** by Simon Münch (lostfnm) — sandbox escape for iOS 15.0 to 27.3 (RC): <https://github.com/lostfnm/hotd0g>
- **worse_query** by Taj C (forcequit) — App Group token technique: <https://github.com/forcequitOS/worse_query>
- **WQ Files** by kolbicz — embedded sandbox-access layer: <https://github.com/kolbicz/WQFiles>
- **SimLink** by missuo — iOS integration, app structure and build pipeline reference: <https://github.com/missuo/SimLink>

Apple, iPhone, iOS, Apple Pay and Apple Wallet are trademarks of Apple Inc.
