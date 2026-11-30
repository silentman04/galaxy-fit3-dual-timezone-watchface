# Galaxy Fit3 Dual-Timezone Watch Face (UK ↔ India)

A `256×402` rounded-rectangle dual-timezone analog dial pack for the **Samsung Galaxy Fit3 (SM-R390)**, designed to work on **any Android phone** (including Google Pixel) via [FitFace Studio](https://github.com/satvikgosai/fitface-studio).

![Galaxy Fit3 Dual-Timezone Watch Face on Wrist](assets/preview.jpg)

## Why This Exists
Samsung restricts the Galaxy Fit3's native World Clock tile and World Clock watch faces to Samsung Galaxy smartphones. When paired with non-Samsung Android devices, there is no built-in way to sync a second time zone.

This project solves that purely through geometry in the watch face background image—no Samsung ecosystem plugins or custom firmware required.

## How to Read It
- **Inner white ring + 60-tick perimeter:** Local time (**UK**).
- **Outer colored ring (`1–12`):** Second timezone hours (**India**, rotated by `+5.5h` for GMT or `+4.5h` for BST).
- **Innermost colored numbers (`00–55`):** Second timezone minutes (`+30m` offset), so you read India minutes directly along the stock minute hand.

## Included Assets (`256×402` Bold Terminal Theme)
- `assets/gmt-plus530/` — **Winter / GMT (`+5:30`)** in Green, Amber, Red, and Blue
- `assets/bst-plus430/` — **Summer / BST (`+4:30`)** in Green, Amber, Red, and Blue

## Setup with FitFace Studio
1. Install [FitFace Studio](https://github.com/satvikgosai/fitface-studio/releases) on your Android phone and connect your Galaxy Fit3 over Bluetooth.
2. Open a **centered analog** stock watch face as your base.
3. Go to **Background** → replace with your chosen PNG (`Fit: Contain`, `X: 0`, `Y: 0`).
4. Resize/position the stock hands if needed, and move your date widget (e.g. `Mon 30`) to the bottom-left so it sits symmetrically opposite `IST +5:30`.
5. Run **Validate** and **Install**.

> **Seasonal note:** Swap between the `gmt-plus530` and `bst-plus430` PNGs when the UK switches between GMT and British Summer Time.

## Generate Custom Offsets or Colors (Windows)
You can generate a dial for any timezone offset or color on **Windows** using the PowerShell script `scripts/generate_watchface.ps1` (uses Windows `System.Drawing`):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\generate_watchface.ps1 `
  -OffsetHours 5.5 `
  -LocalLabel "UK LOCAL" `
  -RemoteLabel "IST +5:30" `
  -Color green `
  -OutPath .\custom.png
```

> **Note:** `generate_watchface.ps1` requires Windows (`System.Drawing`). macOS and Linux users can download and use all the pre-generated PNGs in `assets/` directly.

## Credits
- **[FitFace Studio](https://github.com/satvikgosai/fitface-studio)** by **[Satvik Gosai (`@satvikgosai`)](https://github.com/satvikgosai)** — for reverse-engineering the Galaxy Fit3 watch face format and making custom watch face editing & Bluetooth installation possible.
- Dial geometry, generator script, and documentation created with assistance from **Google Antigravity**.
