# CleanFlow — Sample Screens (described)

Text mockups of each screen so you can picture the running app. Layout is
`Sidebar | Content | Inspector` in a single resizable window (min 960×600).

---

## Sidebar (always visible)

```
┌──────────────────┐
│ 🌀 CleanFlow      │   ← brand lockup pinned above the list (not a title bar)
├──────────────────┤
│ ▦  Dashboard      │
│ ✨ Smart Clean    │
│ ▢▢ Duplicates     │
│ 🖴  Large Files    │
│ ▣  Applications   │
│  Storage          │   ← section header
│ 📦 Quarantine     │
│ 🕘 History        │
│                   │
│ ⚙︎ Settings        │
└──────────────────┘
```

Each row is an SF Symbol tinted with its semantic color, system `.sidebar` list style.

---

## Dashboard

```
┌───────────────────────────────────────────── Inspector ─┐
│  Reclaimable space                         ⟳ ◜◝          │
│  12.3 GB                                   ◟ 78 ◞  Good  │   ← glass hero card + health ring
│  Across caches, logs and developer junk.                │
│  [ ✨ Run Smart Clean ]                                  │
├──────────────┬──────────────┬──────────────┬───────────┤
│ 🖴 12.3 GB    │ 📄 248,113   │ 📦 0 bytes    │ 🕘 just now│   ← adaptive stat tiles
│ Reclaimable  │ Files scanned│ In quarantine │ Last scan │
├─────────────────────────────────────────────────────────┤
│ Quick actions                                           │
│ [▢▢ Find duplicates] [🖴 Large files] [▣ Uninstall] [📦] │
│ Storage breakdown                                       │
│  🟧 System Caches      3 items   2.4 GB                  │
│  🟩 Developer Junk     3 items  10.7 GB                  │
│ Recent activity                                View all │
│  ✅ Smart Clean • caches & logs     1 day ago    4.2 GB │
└─────────────────────────────────────────────────────────┘
```

---

## Smart Clean — scanning

```
                    ⟳  ◜◝
                   ◟ 64% ◞          ← phase-animated scan orb (breathing pulse)
                   Scanning…
        ~/Library/Caches/com.spotify.client
        ▓▓▓▓▓▓▓▓▓▓▓▓░░░░░░░░  64%
                 [ Cancel ]
```

## Smart Clean — preview / confirm

```
┌─────────────────────────────────────────────┐
│ Ready to clean                               │
│ 14.8 GB            [ ✨ Clean Selected ]      │
│ 9 items selected of 11   Select all · None   │
├──────────────┬──────────────┬───────────────┤
│ 🟧 System     │ 🟨 App Logs   │ 🟩 Developer   │   ← selectable category cards
│   Caches  ☑︎  │          ☑︎   │   Junk    ☑︎   │     with 3-file preview each
│ ─────────────│──────────────│───────────────│
│ Safari.cache │ Diagnostic…  │ DerivedData    │
│ QuickLook…   │ install.log  │ iOS DeviceSup… │
│ +1 more      │              │ +1 more        │
└──────────────┴──────────────┴───────────────┘
ⓘ Files move to Quarantine and can be restored from History.
```

## Smart Clean — completed

```
            ✅   (bounces in)
          All clean
   Reclaimed 14.8 GB across 9 items.
   [ ↩︎ Undo ]   [ Done ]
```

---

## Duplicates

```
Duplicates                     [ Keep newest ▾ ]
3 groups • 12.6 MB reclaimable
┌─────────────────────────────────────────────┐
│ 🖼 IMG_4821.HEIC   3 copies • 8.4 MB           │
│ ─────────────────────────────────────────────│
│ ☐ IMG_4821.HEIC          ~/Pictures   4.2 MB │   ← keeper unchecked
│ ☑︎ IMG_4821 copy.HEIC     ~/Desktop    4.2 MB │
│ ☑︎ IMG_4821 (1).HEIC      ~/Downloads  4.2 MB │
└─────────────────────────────────────────────┘
… [ 6 copies • 12.6 MB ]      [ 📦 Move to Quarantine ]   ← pinned action bar
```

---

## Large Files

```
Large Files                         [ Largest first ▾ ]
7 files • 84.2 GB total
 1  🖴 Time Machine local snapshots ▓▓▓▓▓▓▓▓▓▓  24.5 GB
 2  🖴 VM-ubuntu.qcow2              ▓▓▓▓▓▓▓▓     18.2 GB
 3  🗜 Xcode_16.4.xip               ▓▓▓▓         9.8 GB
 4  🔨 DerivedData                  ▓▓▓          6.4 GB
```

Each row has an inline proportional bar tinted by file kind.

---

## Applications

```
Applications  ( 6 apps • 20.4 GB )            🔍 Search apps
 🔨 Xcode          com.apple.dt.Xcode    14.6 GB  used today    🗑
 📦 Docker         com.docker.docker      2.8 GB  3 days ago    🗑
 🖼 Old Photo Tool [Unused]               640 MB  7 months ago  🗑
```

"Unused" pill appears for apps untouched > 120 days. Trash icon reveals on hover.

---

## Quarantine

```
Quarantine ( 2 items • 1.1 GB )                 [ Empty ]
ⓘ Items are safe to restore. Emptying deletes them permanently.
 🎞 screen-recording.mov   ~/.Trash   740 MB   [ Restore ]
 🖼 export.psd             ~/.Trash   410 MB   [ Restore ]
```

"Empty" triggers a destructive confirmation dialog.

---

## History (timeline)

```
History — 23.9 GB reclaimed all-time
 ✅ ── Smart Clean • caches & logs          1 day ago • 38 items • Cleaned
 │      Restore this clean                                        4.2 GB
 ↩︎ ── Duplicates • photos                   4 days ago • 12 items • Restored
 │                                                                640 MB
 ✅ ── Developer junk • DerivedData         11 days ago • 4 items • Cleaned
                                                                 11.8 GB
```

---

## Inspector (trailing)

```
┌── Inspector ──────────────┐
│ 🟧  Safari.cache            │
│     Cache                  │
│ ──────────────────────────│
│ 🖴 Size      842 MB         │
│ 📁 Path      ~/Library/…    │
│ 🕘 Last access  6 days ago  │
│ 📅 Added     Apr 25, 2026   │
│ 🛡 Safety    Safe to remove │
│ ──────────────────────────│
│ [ 🔍 Reveal in Finder ]     │
│ [ 📦 Move to Quarantine ]   │
└───────────────────────────┘
```

Toggle with the toolbar button or **⌥⌘I**.
```
