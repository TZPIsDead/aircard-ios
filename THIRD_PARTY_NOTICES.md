# Third-party notices

AirCard for iOS embeds a subset of **WQ Files** (also called Worse Query Files) by kolbicz, used under GPL-3.0-or-later.

- Project: <https://github.com/kolbicz/WQFiles>
- Version used: 0.9.75, commit `a5fb9c70839e4774e9614929529cb3bad83ba60e` (2026-12-19)
- Copyright/credit: WQ Files and its contributors; see the upstream README for the full credits.
- License: GNU General Public License v3.0 or later — full text is in [`LICENSE`](LICENSE) and [`Vendor/WQAccess/LICENSE`](Vendor/WQAccess/LICENSE).
- Copied files (unmodified): `WQAccess.h/m`, `WQAccessSafety.h`, `WQCore.h/m`, `WQHotdog.h/m`, `WQLocalization.h/m`, `WQScanJournal.h`, `WQLaunchServices.h/m`.

The copied layer itself credits these upstream sandbox-access projects, both GPL-3.0-or-later:

- **hotd0g** by Simon Münch (lostfnm): <https://github.com/lostfnm/hotd0g>. The Siri Shortcuts XPC / PhotosFileProvider / LocalStorage bookmark technique used by `WQHotdog.m`.
- **worse_query** by Taj C (forcequit): <https://github.com/forcequitOS/worse_query>. The App Group token technique and its cache layout, used by `WQAccess.m`.

The iOS app's own additions — the card-only AirCard engine (Wallet card scanning/filtering, flashing, backup discovery and original-artwork restore), UIKit interface, app icon, tests, and build scripts — are also released under GPL-3.0-or-later.

The iOS integration, app structure and build pipeline were implemented with reference to **SimLink** by missuo (<https://github.com/missuo/SimLink>, GPL-3.0-or-later). No SimLink app code is bundled; the shared dependency is the upstream WQ Files access layer credited above.

Apple, iPhone, iOS, Apple Pay and Apple Wallet are trademarks of Apple Inc. This project is not affiliated with or endorsed by Apple.
