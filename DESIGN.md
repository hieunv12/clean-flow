# CleanFlow — Design Tokens & Theme System

All tokens live in `Sources/CleanFlow/Core/Theme/`. Nothing in the UI hard-codes a
magic number or a raw color — everything routes through these tokens.

## Spacing (`DesignTokens.swift`)

A 4 pt base grid keeps rhythm consistent and layout breathable ("rộng rãi, ít noise").

| Token | Value | Typical use |
|-------|-------|-------------|
| `Spacing.xxs` | 2 | hairline gaps |
| `Spacing.xs`  | 4 | inline icon/text |
| `Spacing.sm`  | 8 | control padding |
| `Spacing.md`  | 12 | row spacing |
| `Spacing.lg`  | 16 | card padding |
| `Spacing.xl`  | 24 | screen padding |
| `Spacing.xxl` | 32 | large gaps |
| `Spacing.section` | 40 | hero top padding |

## Radius

Deliberately restrained — no oversized corners.

| Token | Value |
|-------|-------|
| `Radius.sm` | 6 |
| `Radius.md` | 10 |
| `Radius.lg` | 14 (cards) |
| `Radius.xl` | 18 (hero/glass) |

## Sizing

`iconBadge` 36 · `iconBadgeLarge` 44 · `ringSmall` 88 · `ringLarge` 168 · `thumbnail` 52 · `minCardWidth` 240

## Motion

Calm, no excessive bounce.

| Token | Curve |
|-------|-------|
| `Motion.quick` | spring(response 0.32, damping 0.86) |
| `Motion.smooth` | spring(response 0.50, damping 0.90) |
| `Motion.gentle` | easeInOut 0.28 |
| `Motion.ring` | spring(response 0.70, damping 0.92) |

Used by: card hover, phase transitions, the scan orb's `phaseAnimator` pulse, and the
progress-ring trim.

## Typography

System fonts only (SF). Rounded design for numerals to feel friendly without skeuomorphism.

| Token | Font |
|-------|------|
| `Typography.heroNumber` | 44 semibold rounded |
| `Typography.statNumber` | 22 semibold rounded |
| `Typography.scoreNumber` | 40 bold rounded |

Everything else uses semantic text styles (`.title2`, `.headline`, `.caption`) so it
scales with Dynamic Type automatically.

## Color & Tints (`Tint.swift`)

Models never import SwiftUI. They reference a `Tint` enum (`.blue`, `.green`, `.teal`,
`.indigo`, `.purple`, `.pink`, `.orange`, `.yellow`, `.red`, `.gray`) which maps to
**system colors** in the UI layer. Each tint also exposes `.soft` (16% opacity) for the
fills behind icon badges.

Semantic category → tint mapping lives on `FileKind.tint` and `SidebarRoute.tint`.

## Surfaces (`View+Card.swift`)

- `.cardSurface()` — `.background.secondary` fill, 0.5 pt separator border, `Radius.lg`.
- `.glassSurface()` — `.regularMaterial` (the "glass / material nhẹ" look) for hero and
  emphasis cards, `Radius.xl`.

## Appearance (`Appearance.swift`)

`AppAppearance` (`.system / .light / .dark`) drives `preferredColorScheme` from Settings.
All surfaces are material/semantic, so both modes look correct with no per-color overrides.

## Theming principles (the brief, encoded)

- ✅ Native macOS feel · sidebar layout · light glass/material · generous spacing
- ✅ System typography · Dynamic Type · SF Symbols · dark + light mode
- ❌ No custom window chrome / title bar · no CSS-like UI · no floating action button
- ❌ No heavy gradients · no neumorphism · no skeuomorphism · no oversized corners
