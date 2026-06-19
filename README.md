# CleanFlow

A native macOS disk-cleaning utility built with **Swift 6**, **SwiftUI**, and a clean **MVVM + Services + DI** architecture. Targets **macOS 15+**. No Electron, no storyboards, no custom window chrome — just modern, HIG-aligned SwiftUI.

> CleanFlow is **safe by design**: it never deletes files directly. Everything moves to a restorable **Quarantine** first, and only an explicit "Empty" removes it for good.

---

## Highlights

- **Sidebar · Content · Inspector** three-region layout (`NavigationSplitView` + `.inspector`)
- **Real async scanning** with live progress, cooperative cancellation, and undo
- **Actor-isolated services** (`ScanService`, `CleanService`, `StorageService`, `IndexService`, `PermissionService`)
- **`@Observable` MVVM** view models on the main actor; `Sendable` value-type models
- **Design-token system** + light/dark theming + Dynamic Type + accessibility labels
- **Restrained motion**: spring transitions, a phase-animated scan orb, `matchedGeometryEffect`
- Compiles and runs out of the box with sample data — **no setup required**

---

## Requirements

| | |
|---|---|
| macOS | 15.0 (Sequoia) or later |
| Toolchain | Swift 6 (Xcode 16+) |
| UI | SwiftUI only |

---

## Build & Run

This is a Swift Package with an executable target, so you can build from the command line **or** open it in Xcode.

### Command line

```bash
cd clean-flow
swift build          # compile
swift run            # launch the app
```

### Xcode

```bash
cd clean-flow
open Package.swift    # opens the package in Xcode
```

Then select the **CleanFlow** scheme and press **⌘R**.

> **Shipping a sandboxed `.app`?** For App Store / notarized distribution, wrap this package in an Xcode *App* target and add the entitlements you need (e.g. `com.apple.security.files.user-selected.read-write`, Full Disk Access). The service layer is already structured so the mock `IndexService`/`ScanService` can be swapped for real `FileManager` implementations without touching the UI.

---

## Architecture

```
┌─────────────┐     ┌────────────────┐     ┌──────────────────┐
│   SwiftUI   │ ──▶ │  ViewModels    │ ──▶ │  Services         │
│   Views     │ ◀── │  (@Observable, │ ◀── │  (actors,         │
│             │     │   @MainActor)  │     │   Sendable)       │
└─────────────┘     └────────────────┘     └──────────────────┘
        ▲                                          │
        └──────────  Sendable value Models  ◀──────┘
```

- **Views** are dumb and declarative; they read an `AppContainer` from the environment.
- **`AppContainer`** (`@MainActor @Observable`) is the composition root: it owns navigation state, the inspector selection, the service layer, and the long-lived view models.
- **ViewModels** orchestrate flows and expose observable state. They never touch the file system directly — they call services.
- **Services** are `actor`s. Shared mutable state (quarantine, history, the file index) lives behind actor isolation, so the whole thing is data-race-free under Swift 6 strict concurrency.
- **Models** are `Sendable` value types, safe to cross actor boundaries.

### Folder structure

```
Sources/CleanFlow/
├── App/            CleanFlowApp, AppContainer (DI root), AppServices
├── Core/           Theme (tokens, tint, appearance), Navigation
├── Models/         FileItem, ScanResult, ScanCategory, CleanJob, CleanRule, …
├── Services/       Scan / Clean / Index / Storage / Permission + MockData
├── Features/       One folder per screen (View + ViewModel)
│   ├── Dashboard/  SmartClean/  Duplicates/  LargeFiles/
│   └── Applications/  Trash/  History/  Settings/  Inspector/
├── UI/             RootView (split layout), SidebarView
├── Components/     IconBadge, ProgressRing, StatTile, FileRow, ActionBar, …
└── Extensions/     Formatting, View+Card
```

---

## The Scan → Clean flow

The Smart Clean screen is a state machine driven by `ScanPhase`:

```
idle → scanning → categorizing → preview → confirming → cleaning → completed
                      │                                                │
                   (cancel)                                         (undo)
```

- **Non-blocking** — all work runs in detached actor tasks; the UI stays at 60/120 fps.
- **Real progress** — `ScanService` and `CleanService` emit `AsyncThrowingStream` progress events.
- **Cancellable** — cancelling the consuming `Task` tears down the stream via `onTermination`.
- **Undoable** — cleaned files go to Quarantine; "Undo" restores the whole job.

---

## Safety model

1. **Scan** — read-only discovery.
2. **Preview** — you choose what's selected; flagged files are visually marked.
3. **Quarantine** — "cleaning" *moves* files into a holding area (never `rm`).
4. **Restore** — any job or item can be restored from History / Quarantine.
5. **Delete** — only an explicit *Empty Quarantine* permanently removes data, behind a confirmation dialog.

---

## Design system

See [`DESIGN.md`](DESIGN.md) for the full token reference. In short:

- **Spacing** on a 4 pt grid (`Spacing.xs … .section`)
- **Radii** kept restrained — `Radius.sm…xl` (no oversized corners)
- **Motion** tokens — calm springs, no excessive bounce (`Motion.quick/.smooth/.ring`)
- **Tints** map semantic categories to system colors (`Tint` enum), so models stay UI-free
- **Materials** — `.regularMaterial` for hero/glass surfaces, `.background.secondary` for cards
- Full **light / dark / system** support via the Appearance setting

---

## Accessibility

- Every interactive element has an accessibility label; decorative icons are hidden.
- Metric tiles, rings, and rows combine children into single, meaningful elements.
- Type scales with **Dynamic Type**; layout uses adaptive grids and dynamic spacing.
- Color is never the only signal (icons + text accompany every status tint).

---

## Replacing mock data with real scans

`MockData` feeds `IndexService` / `ScanService`. To go live:

1. Implement `ScanService.scan()` with `FileManager.enumerator(at:includingPropertiesForKeys:)`, summing `.fileAllocatedSizeKey`.
2. Implement `CleanService` to move files to a real quarantine directory (e.g. `~/Library/Application Support/CleanFlow/Quarantine`).
3. Back `StorageService` with SwiftData or a plist for persistence.
4. Wire `PermissionService` to probe a protected path and deep-link to System Settings when denied.

The view layer needs **zero** changes — that's the point of the boundary.

---

## License

Sample / reference project. Use freely.
