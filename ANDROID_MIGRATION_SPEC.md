# CryptoHighway V3 — Android Migration Spec (Pixel-Perfect)

> Generated from iOS codebase. Every color, font size, spacing value, and animation parameter is exact.
> Backend API is shared — all endpoints identical.

---

## DESIGN SYSTEM

### Normalize System (Responsive Scaling)

Base device: **iPhone 14 Pro (393 x 852)**

```kotlin
// Android equivalent (use screen density + ratios)
val BASE_WIDTH = 393f
val BASE_HEIGHT = 852f

fun normalizeWidth(value: Float): Dp {
    val screenWidth = LocalConfiguration.current.screenWidthDp
    return (value * screenWidth / BASE_WIDTH).dp
}

fun normalizeHeight(value: Float): Dp {
    val screenHeight = LocalConfiguration.current.screenHeightDp
    return (value * screenHeight / BASE_HEIGHT).dp
}

fun normalize(value: Float): Dp {
    val scaleW = screenWidth / BASE_WIDTH
    val scaleH = screenHeight / BASE_HEIGHT
    return (value * min(scaleW, scaleH)).dp
}
```

### Font Families

| Family | Weights Available |
|--------|-------------------|
| **Inter** | Thin, ExtraLight, Light, Regular, Medium, SemiBold, Bold, ExtraBold |
| **DM Sans** | Thin, ExtraLight, Light, Regular, Medium, SemiBold, Bold |

```kotlin
// Usage pattern:
Text(style = inter(size = 14.normalize(), weight = FontWeight.Bold))
Text(style = dmSans(size = 13.normalize(), weight = FontWeight.Bold))
```

### Color Palette

```kotlin
// Core theme
val colorTabBar = Color(0xFF0A0A0A)        // Primary dark background
val colorBackgroundDark = Color(0xFF0A0A0A) // Deep background
val colorTextDark = Color(0xFFFFFFFF)       // Primary text (white on dark)
val colorBlack = Color(0xFF000000)          // True black

// Brand / Accent
val brand = Color(0xFF2DD4A8)              // Primary teal/emerald
val colorPrimary1 = Color(0xFF2DD4A8)      // Green (profit, success)
val colorPrimary2 = Color(0xFF2DD4A8)      // Secondary teal
val colorError = Color(0xFFFB2C36)         // Red (loss, error)

// Gold / Premium
val gold = Color(0xFFFFD700)
val amber = Color(0xFFFFA500)
val orangeAccent = Color(0xFFF59E0B)

// Extended palette
val teal00917D = Color(0xFF00917D)         // InstantComboView BG
val cyan00D9F5 = Color(0xFF00D9F5)         // Open status
val purple8B5CF6 = Color(0xFF8B5CF6)       // Laser mode
val green10b981 = Color(0xFF10B981)        // Success green

// Game mode accents
val miniAccent = Color(0xFF2DD4A8)         // Teal
val classicAccent = Color(0xFFF59E0B)      // Amber
val laserAccent = Color(0xFF8B5CF6)        // Purple
```

### Opacity Scale

| Level | Value | Usage |
|-------|-------|-------|
| Full | 1.0 | Primary elements |
| Very High | 0.95 | Modal BGs |
| High | 0.8 | Secondary text |
| Medium-High | 0.6 | Tertiary text |
| Medium | 0.5 | Section headers, inactive |
| Medium-Low | 0.4 | Disabled, placeholder |
| Low | 0.3 | Borders, faint icons |
| Very Low | 0.2 | Card BGs, subtle dividers |
| Minimal | 0.1 | Hover states |
| Micro | 0.06-0.08 | Input fields, progress bars |

### Spacing Scale (All normalized)

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4 | Minor spacing |
| sm | 8 | Component internal |
| md | 12 | Between elements |
| lg | 16 | Screen margins, section spacing |
| xl | 20 | Header padding |
| xxl | 24 | Major layout spacing |
| xxxl | 32 | Modal padding |

### Corner Radius

| Size | Value |
|------|-------|
| Small | normalize(6) |
| Medium | normalize(8) |
| Default | normalize(10) |
| Card | normalize(12) |
| Large | normalize(14) |
| Modal | normalize(20) |
| Pill | normalize(32) / Capsule |

---

## COMMON COMPONENTS

### ScaleButtonStyle

All primary buttons use this:
```
Press: scale to 0.95
Animation: easeInOut, 0.1s duration
Release: scale back to 1.0
```

### Card Style (dark glass)

```
Background: white at 0.05-0.06 opacity
Border: white at 0.08 opacity, 1px
Corner radius: normalize(12-14)
```

Alternative (darker):
```
Background: black at 0.2 opacity
Border: colorTextDark at 0.06 opacity, 1px
Corner radius: normalize(12)
```

### Haptic Feedback

- Light: navigation, subtle feedback
- Medium: game taps, button presses, claims
- Use Android `HapticFeedbackType.LongPress` or Vibrator API

---

## PHASE 1: Signal Positions Display

### API
```
GET /signals/positions
Response: { data: Position[] }
```

### Position Model
```kotlin
data class Position(
    val id: String,
    val orderId: String?,
    val userId: String,
    val symbol: String,           // "BTCUSDT"
    val side: String,             // "LONG" | "SHORT"
    val leverage: Int,
    val fee: Int,
    val entryPrice: String,       // Decimal as string
    val sizeUsd: String,
    val marginUsd: String,
    var pnlUsd: String,           // Only updated on close
    val status: String,           // "OPEN" | "CLOSED"
    val liquidationPrice: String?,
    val stopLossPrice: String?,
    val takeProfitPrice: String?,
    val closePrice: String?,
    val closeReason: String?,     // TAKE_PROFIT|STOP_LOSS|LIQUIDATION|MANUAL|SIGNAL_CLOSE
    val openedAt: String,
    val closedAt: String?,
    val mode: String,             // "MARKET" | "CRYPTO_MARKET"
    val source: String,           // "MARKETPLACE" | "SIGNAL"
    val signalLocked: Boolean?,
    val actioned: Boolean
)
```

### UI: Position Card

```
Container:
  - BG: black 0.2 opacity
  - Corner radius: normalize(12)
  - Padding: normalize(14)

Symbol text:
  - Font: Inter 14 bold
  - Color: colorTextDark

Side badge:
  - LONG: green (#2DD4A8), SHORT: red (#FB2C36)
  - Font: Inter 10 bold
  - Capsule BG: color at 0.15 opacity
  - Padding H: normalize(8), V: normalize(4)

Margin:
  - Font: Inter 13 semibold
  - Format: "$44,420" (comma separated)

Live PnL:
  - Font: Inter 14 bold
  - Positive: colorPrimary1 (#2DD4A8)
  - Negative: colorError (#FB2C36)
  - Calculate client-side from WebSocket price feed:
    LONG: (currentPrice - entryPrice) / entryPrice * sizeUsd
    SHORT: (entryPrice - currentPrice) / entryPrice * sizeUsd
```

---

## PHASE 2: Execute Migration

### API
```
POST /signals/execute
Response: { data: ExecuteSignalData }

GET /signals/can-execute
Response: { data: { canExecute: Bool, message: String? } }
```

### Execute Response Model
```kotlin
data class ExecuteSignalData(
    val applied: Boolean,
    val action: String,    // see action types below
    val message: String?,
    val signalStatus: String?,
    val results: List<ExecuteResult>?,
    val meta: ExecuteMeta?
)

// action types:
// "SOLD_ALL", "APPLIED_FIRST_TIME", "SCALED_WITH_NEW_BALANCE",
// "ROTATED_TO_NEW_SIGNAL", "REOPENED_AFTER_MANUAL_CLOSE",
// "NOOP_ALREADY_APPLIED", "NOOP_FOLLOWING"
```

### Toast Colors per Action
| Action | Color | Message |
|--------|-------|---------|
| APPLIED_FIRST_TIME | Green + confetti | "Sinyaller uyguland&#305;!" |
| SCALED_WITH_NEW_BALANCE | Green | "Bakiye eklendi" |
| NOOP_ALREADY_APPLIED | Gray subtle | "Zaten takip ediyorsun" |
| NOOP_FOLLOWING | Gray subtle | "Sinyalleri takip ediyorsun" |
| SOLD_ALL | Amber | "Pozisyonlar kapat&#305;ld&#305;" |
| ROTATED_TO_NEW_SIGNAL | Blue | "Sinyal de&#287;i&#351;ti" |
| REOPENED_AFTER_MANUAL_CLOSE | Green | "Pozisyonlar yeniden a&#231;&#305;ld&#305;" |

---

## PHASE 3: Streak & Progress

### API
```
GET /signals/progress
Response: { data: SignalProgress }
```

### Model
```kotlin
data class SignalProgress(
    val currentStreak: Int,
    val longestStreak: Int,
    val totalExecutions: Int,
    val signalLevel: Int,       // 1, 2, or 3
    val signalXp: Int,
    val paidTier: Int,
    val lastActiveDate: String?
)
```

### UI: Streak Bar
```
Layout: HStack
  - Flame icon: "flame.fill" equivalent, color #F59E0B
  - Streak text: "{count} days"
    Font: Inter 13 bold, color: colorTextDark
  - Level badge:
    Level 1: Bronze, Level 2: Silver, Level 3: Gold
    Font: DMSans 10 bold
    Capsule BG: gold at 0.15 opacity
  - XP: "{xp} XP"
    Font: Inter 11 medium, opacity 0.5
```

---

## PHASE 4: Emoji Reactions

### API
```
GET /signals/{id}/reactions → { data: ReactionCount[] }
POST /signals/{id}/react   → body: { "emoji": "⚡️" }
```

### Valid Emojis: `["⚡️", "🪖", "🔥"]`

### UI: SignalReactionsBar

```
Container:
  - HStack spacing: normalize(12)
  - Padding V: normalize(10), H: normalize(16)
  - BG: black 0.2 opacity, corner radius: normalize(12)

Each button:
  - Capsule BG: colorTextDark 0.08 opacity
  - Padding H: normalize(14), V: normalize(8)
  - Emoji font: normalize(18)
  - Count font: Inter normalize(14) bold
  - Tap animation: scale 1.0 → 1.2 → 1.0
    Spring: response 0.3s, damping 0.5

Optimistic update:
  - Increment count immediately on tap
  - Rollback on API failure (save snapshot BEFORE increment)
```

---

## PHASE 5: Signal Leaderboard

### API
```
GET /signals/leaderboard/streak?limit=50
GET /signals/leaderboard/executions?limit=50
Response: { data: { data: LeaderboardEntry[], userRank: LeaderboardEntry? } }
```

### Model
```kotlin
data class LeaderboardEntry(
    val rank: Int,
    val userId: String,
    val username: String?,
    val avatarUrl: String?,
    val value: Int
)
```

### UI: Leaderboard Sheet

```
Sheet/Modal, full dark BG (colorTabBar)

Header:
  - "Leaderboard" font: Inter 18 bold
  - Close button: X icon, 24pt, opacity 0.5

Tab picker:
  - Two tabs: "Streak" | "Executions"
  - Capsule BG: black 0.2 opacity
  - Selected: colorTextDark 0.1 BG capsule, Inter 14 bold
  - Unselected: Inter 14 medium, opacity 0.4
  - Tab padding V: normalize(10)
  - Animation: easeInOut 0.2s

Row layout:
  - Padding V: normalize(12), H: normalize(16)
  - Rank 1: gold_rank image 28x28
  - Rank 2: silver_rank image
  - Rank 3: bronz_rank image
  - Rank 4+: DMSans 14 bold, opacity 0.7
  - Avatar: 30x30 circle, margin-left: normalize(12)
  - Username: Inter 14 semibold, margin-left: normalize(8)
  - Value: Inter 15 semibold, color: brand (#2DD4A8)
  - Current user row BG: brand 0.15 opacity, corner radius: normalize(8)
  - Divider: 1px, colorTextDark 0.06 opacity

User rank footer (if not in top 50):
  - Divider: colorTextDark 0.1
  - "Your Rank" label: Inter 11 medium, opacity 0.5
  - Rank number: Inter 13 bold, color: brand
```

---

## PHASE 6: Signal History Cards

### API
```
GET /signals/cards?limit=20&includeCurrent=true&cursor={cursor}
Response: { data: SignalCard[], cursor: String?, limit: Int }
```

### Model
```kotlin
data class SignalCard(
    val id: String,
    val status: String,                // "OPEN" | "CLOSED"
    val entryAt: String,
    val exitAt: String?,
    val officialEntryAt: String,
    val officialExitAt: String?,
    val officialPnlPercent: String?,   // "2.45"
    val playerPnlPercent: String?,
    val cycleId: String,
    val assets: List<CardAsset>
)
data class CardAsset(val symbol: String, val percentage: Int)
```

### UI: History Section

```
Section title: "Signal History"
  Font: Inter 16 bold
  Padding top: normalize(20)

Cards (LazyColumn, spacing: normalize(10)):
  Padding: normalize(14)
  Corner radius: normalize(12)
  BG: black 0.2 opacity

  Row 1: Assets summary + Status badge
    Assets: "BTC 60% · SOL 40%"
      Font: Inter 14 bold
    Status badge:
      OPEN: cyan text, cyan 0.15 BG
      CLOSED: colorTextDark 0.5, colorTextDark 0.08 BG
      Font: Inter 10 bold
      Capsule padding H: normalize(8), V: normalize(4)

  Row 2: Entry/Exit dates
    Label: Inter 10 medium, opacity 0.4
    Value: Inter 12 semibold, opacity 0.7
    Spacing between date groups: normalize(16)

  Row 3: PnL
    Font: Inter 14 bold
    Positive: colorPrimary1 (#2DD4A8), prefix "+"
    Negative: colorError (#FB2C36), prefix "-"
    Format: "+2.45%"

Pagination: cursor-based infinite scroll
  Last item onAppear triggers next page load
  Check hasMoreCards (cursor != nil)

Empty state:
  Text: "No signal history yet"
  Font: Inter 14 medium, opacity 0.4
  Container: normalize(24) padding V, black 0.2 BG, radius normalize(12)
```

---

## PHASE 7: Barbell Strategy Toggle

### API
```
PATCH /wallets/strategy-mode
Body: { "mode": "BARBELL" | "SIGNAL_FOLLOW" }
Response: { data: { id, strategyMode } }
```

### UI: BarbellToggleCard

```
Card:
  Padding H: normalize(14), V: normalize(12)
  Corner radius: normalize(12)
  BG: black 0.2 opacity

Row 1: Title + Toggle
  "Barbell Strategy": Inter 14 bold
  Toggle: tint #2DD4A8

Row 2: Mode label
  ON: "Signals 90% · Manual 10%", color: #2DD4A8
  OFF: "Signals 100%", color: colorTextDark
  Font: Inter 11 medium

isProgrammaticChange flag:
  Prevents API call when syncing toggle state from server data

Confirmation dialog (OFF → SIGNAL_FOLLOW):
  Title: "Barbell Strategy"
  Message: "Turning off will close all market positions. Continue?"
  Destructive: "Turn Off"
  Cancel: "Cancel"

After toggle: refresh wallet data
```

---

## PHASE 8: LFA Equipment Slots

### API
```
GET  /users/{userId}/items/equipped/lfa    → { data: EquippedGameItem[] }
GET  /users/{userId}/items/game/lfa        → { data: UserGameItem[] }
POST /users/{userId}/items/equip           → body: { userItemId, gameSlug: "lfa", slot: 1 }
DELETE /users/{userId}/items/equip/lfa/{slot}
```

### Stat Formula (client-side display)
```kotlin
fun computeStat(blueprint: ItemBlueprint, level: Int): Double {
    val lvl = max(0, level)
    val standard = min(lvl, 10).toDouble() * blueprint.standardScaling
    val paragon = max(0, lvl - 10).toDouble() * blueprint.paragonScaling
    return blueprint.base + standard + paragon
}

enum class ItemBlueprint(val base: Double, val std: Double, val par: Double) {
    ULTIMATE_MASTER(20.0, 5.0, 1.0),   // usdMultiplier
    CPS_MASTER(5.0, 2.0, 1.0),         // cpsMaxLimit
    MUGETSU_MASTER(2.0, 0.8, 0.5),     // mugetsuMultiplier
    ITM_104(1.0, 0.5, 0.2)             // cpsPerTrigger
}
```

### UI: Equipment Section (3 slots, horizontal)

```
HStack spacing: normalize(12)
Horizontal padding: normalize(16)

Each slot card:
  Width: normalize(80)
  Padding V: normalize(10)
  Corner radius: normalize(12)
  BG: TransparentBlur + white 0.05 overlay

  Filled slot:
    Border: #2DD4A8, 1px, 0.3 opacity
    Image: 40x40, corner radius: normalize(8) (Kingfisher/Coil)
    Name: Inter 10 semibold, colorTextDark
    Stat: Inter 9 bold, color #2DD4A8

  Empty slot:
    Border: dashed, colorTextDark, 0.2 opacity, dash 6px
    Icon: "+" system icon, normalize(16), opacity 0.3
    Text: "Empty", Inter 10 medium, opacity 0.3

Tap empty → picker sheet (available items list)
Tap filled → confirmation dialog: "Swap" / "Unequip"

Picker sheet:
  Title: "Select Item", Inter 18 bold
  Row:
    Image: 36x36, radius normalize(6)
    Name: Inter 14 semibold
    Level: Inter 11 bold, color #2DD4A8
    Qty: Inter 11 medium, opacity 0.4
    Stat preview: Inter 13 bold, color #2DD4A8
    Chevron: normalize(12), opacity 0.3
  Row BG: black 0.2, radius normalize(10), padding: normalize(12)
```

---

## PHASE 9: Badge System

### API
```
GET /lfa/badge → { data: BadgeStatus }
```

### Model
```kotlin
data class BadgeStatus(
    val setComplete: Boolean,
    val equippedCount: Int,           // 0-3
    val setItems: List<SetItem>,
    val activeBadge: ActiveBadge?
)
data class SetItem(val itemCode: String, val equipped: Boolean)
data class ActiveBadge(
    val setId: String,
    val itemCode: String,
    val displayName: String,
    val description: String,
    val passives: Map<String, Double>  // e.g., {"usdMultiplier": 1060}
)
```

### UI: Badge Section

```
Container:
  Padding: normalize(14)
  Corner radius: normalize(14)
  BG: black 0.2 opacity
  Border (complete): #FFD700, 1.5px, opacity animates 0.15 ↔ 0.5
    Animation: easeInOut 1.5s, repeatForever, autoreverses
  Border (incomplete): #FFD700 0.15 opacity, 1.5px

Header row:
  Badge icon: normalize(16)
  Title: "LFA Badge Set", Inter 14 bold
  Count: "{n}/3", Inter 13 bold
    Complete: color #FFD700
    Incomplete: colorTextDark 0.5

Progress bar:
  Height: normalize(6)
  BG: colorTextDark 0.08
  Corner radius: normalize(4)
  Fill (incomplete): solid #2DD4A8
  Fill (complete): gradient #FFD700 → #FFA500 (left to right)
  Width: percentage of equippedCount/3

Set item chips (HStack):
  Each chip:
    Icon: checkmark.circle.fill (equipped) or xmark.circle.fill (!equipped)
    Size: normalize(12)
    Color: #2DD4A8 (equipped) or colorTextDark 0.25
    Label: item display name
    Font: Inter 10 semibold
    Color: colorTextDark 0.7 (equipped) or 0.35

Locked state (setComplete = false):
  Lock icon: normalize(16), colorTextDark 0.25
  Text: "Complete set to unlock: Ultimate Master Badge"
  Font: Inter 12 medium, opacity 0.35

Active state (setComplete = true):
  Badge emoji: normalize(20)
  Name: Inter 14 bold, color #FFD700
  Description: Inter 10 medium, opacity 0.5
  Passives list:
    Each passive:
      Bullet: 5pt circle, #FFD700
      Label: Inter 11 medium, opacity 0.6
      Value: Inter 12 bold, color #FFD700
    Container: #FFD700 0.06 BG, radius normalize(8), padding normalize(10)
```

---

## PHASE 10: LFA Game Modes

### Game Mode Selection

```
3 mode cards on LFA entry screen:

Mini:
  Icon: bolt.fill
  Accent: #2DD4A8
  Subtitle: "Quick tap session"
  Endpoint: POST /lfa/claim { combo }

Classic:
  Icon: flame.fill
  Accent: #F59E0B
  Subtitle: "Extended clicker mode"
  Endpoint: POST /lfa/claim { combo }

Laser:
  Icon: scope (crosshair)
  Accent: #8B5CF6
  Subtitle: "3.7s burst score"
  Endpoint: POST /lfa/score { score, mr }
```

### Mode Card Style
```
HStack, spacing: normalize(16)
Padding H: normalize(16), V: normalize(18)
Corner radius: normalize(14)
BG: white 0.06 opacity
Border: mode accent color, 1px, 0.15 opacity

Icon circle: 52x52, accent color 0.15 BG
Icon: normalize(22) semibold, accent color

Title: Inter 18 bold
Subtitle: Inter 12 medium, opacity 0.5
Hint capsule: DMSans 10 semibold, accent 0.8, BG: accent 0.1
Chevron: normalize(14), opacity 0.3
```

### LFA Gameplay (LFAPlayView)

```
Full-screen dark BG (colorTabBar)

Combo display (centered):
  Mode icon: normalize(28) semibold, accent color
  Combo number: System 72pt, black weight, rounded design
    Numeric text transition + snappy animation
  Label: "TAP TO START" (idle) or "COMBO" (active)
    DMSans 14 bold, opacity 0.4, tracking 3pt

CPS indicator (when > 0):
  "CPS: {value}" DMSans 14 bold, #2DD4A8 0.8 opacity

Action buttons (bottom):

  Tap button (center, all modes):
    Circle 72x72 (normalized width)
    Fill: mode accent color
    Shadow: accent 0.4, radius 12
    Icon: "cryptohighway2" image, 36x36, dark color
    Pump animation: scale 1.0 → 1.12, 0.13s, snap back

  Claim button (Mini/Classic, left side):
    Circle 56x56
    BG: #FFD700, opacity 0.2 (active) / 0.08 (inactive)
    Icon: "dollarsign.circle.fill", normalize(26)
    Icon opacity: 1.0 (active) / 0.4 (inactive)
    Loading: ProgressView replaces icon
    Label: "CLAIM", DMSans 10 bold, opacity 0.5

  Onegetsu activate (Laser, left side):
    Circle 56x56
    BG: #8B5CF6 0.15
    Image: "electric"
    Combo text overlay: System 10 bold, white

  Onegetsu start (Laser, right side):
    Circle 56x56
    BG: #8B5CF6, opacity 0.3 (active) / 0.08 (inactive)
    Icon: "scope", normalize(24)
    Ripple effect when active (2 expanding circles)
    Shake rotation: 30 shakes, 10deg intensity, 0.6s

Claim success overlay:
  Scale+opacity transition
  Checkmark icon: normalize(48), #2DD4A8
  Title: "Claimed {combo}x Combo!", Inter 18 bold
  Subtitle: "Reward deposited to wallet", Inter 13 medium, opacity 0.5
  Container: radius normalize(20), colorTabBar 0.95
  Border: #2DD4A8 0.3, 1px
  Shadow: black 0.4, radius 30
  Auto-dismiss: 2 seconds
```

### LFA Game Engine (Tick Loop)

```kotlin
// CADisplayLink equivalent: Choreographer.FrameCallback
// Preferred frame rate: 10-15 FPS
// Idle timeout: 100 seconds

fun click() {
    combo += 1
    manualClickCount += 1

    // CPS: enabled by CPS_MASTER equipped
    if (hasCPSMaster) {
        val rawCPS = (manualClickCount / 10).toDouble()
        cps = min(rawCPS, cpsMaxLimit)
    }

    // ITM_104: every 10 taps, add bonus CPS
    if (cpsPerTrigger != null && manualClickCount % 10 == 0) {
        cps = min(cps + cpsPerTrigger, cpsMaxLimit)
    }
}

fun tick(deltaTime: Double) {
    if (cps > 0) {
        accumulator += cps * deltaTime
        if (accumulator >= 1.0) {
            val add = accumulator.toInt()
            combo += add
            accumulator -= add.toDouble()
        }
    }
}

// Onegetsu burst (Laser mode):
// Duration: 3.7 seconds
// Score = sessionClickCount * mugetsuMultiplier
// MR = calculateMR(timestamps) — sliding window max CPS

fun calculateMR(timestamps: List<Double>): Double {
    if (timestamps.size < 5) return 0.0
    var maxCPS = 0.0
    val K = 4
    for (i in K until timestamps.size) {
        val deltaT = timestamps[i] - timestamps[i - K]
        if (deltaT > 0) {
            val currentCPS = K.toDouble() / (deltaT / 1000.0)
            if (currentCPS > maxCPS) maxCPS = currentCPS
        }
    }
    return "%.6f".format(maxCPS).toDouble()
}
```

### LFA API Endpoints

```
POST /lfa/claim  → body: { "combo": Int }  → 204 No Content
POST /lfa/score  → body: { "score": Int, "mr": Double }  → 204 No Content
GET  /lfa/stats?periodType=DAILY  → { data: LfaStats }
GET  /lfa/badge  → { data: BadgeStatus }
```

**CRITICAL**: After claim/score, refresh wallet: `GET /users/{userId}/wallet`

---

## SLASH FX OVERLAY (Visual Effect)

```
Fullscreen overlay, non-interactive (passthrough touches)

On each click(), spawn a slash line:

Slash line:
  Width: 1.5px
  Length: random 10-30% of screen height
  Position: random X (15-85%), Y (22-75%)
  Angle: alternating -50deg / +50deg
  Color: default = brand (#2DD4A8), Mugetsu theme = white
  Gradient: transparent → color → color → transparent (top to bottom)
  Glow: 2 shadows at radius 6 and 14

Animation:
  Appear: scaleY 0→1, opacity 0→1, easeOut 0.07s
  Fade: scaleY 1→0, opacity 1→0, easeIn 0.3s, delay 0.18s
  Total lifetime: 0.55s

Mugetsu theme (when Mugetsu item equipped):
  Line: white
  Glow: black 0.8
  Dark flash: fullscreen black 0.32 opacity
    Flash in: easeOut 0.05s
    Flash out: easeIn 0.25s, delay 0.06s
```

---

## WEBSOCKET (Real-time PnL)

```
URL: wss://api.cryptohighway.app?token={firebaseToken}
Protocol: RAW WebSocket (NOT socket.io)

// Subscribe
send: { "type": "subscribe", "payload": { "topics": ["pnl","positions"], "positionIds": [...] } }

// Receive
"pnlUpdate": { "positionId": "...", "userId": "...", "pnl": "3653.02" }
"equityUpdate": { "userId": "...", "balanceUsd": "...", "unrealizedPnlUsd": "...", ... }
"positionsDirty": { "reason": "CREATED" | "CLOSED" }  // re-fetch positions
"reauthRequired": {}  // send refreshAuth within 15s

// Refresh auth
send: { "type": "refreshAuth", "payload": { "token": "newFirebaseToken" } }
```

---

## IMAGE ASSETS

| Name | Usage |
|------|-------|
| cryptohighway2 | Tap button center icon (app logo) |
| electric | Claim/Onegetsu activate button |
| lfa_circle | Onegetsu start button |
| gold_rank | Leaderboard rank 1 |
| silver_rank | Leaderboard rank 2 |
| bronz_rank | Leaderboard rank 3 |
| default_rank | Leaderboard rank 4+ |
| CaretRight | Navigation arrow (CustomTextButton) |
| 2gold | Signal card image |
| crypto_market | Market card image |

---

## AUTH

```
All API calls require:
  Header: Authorization: Bearer {Firebase ID Token}
  Content-Type: application/json

User ID: Firebase Auth currentUser.uid
Token refresh: Firebase getIdToken(forceRefresh: true)
```

---

## FILE STRUCTURE MAPPING (iOS → Android)

| iOS Layer | iOS Pattern | Android Equivalent |
|-----------|-------------|-------------------|
| Model | `struct X: Decodable` | `data class X` + Gson/Moshi |
| Service | `static let shared`, AnyPublisher | Retrofit interface + suspend fun |
| ViewModel | `ObservableObject` + `@Published` | `ViewModel` + `StateFlow` / `MutableState` |
| View | SwiftUI `View` + `body` | `@Composable` function |
| Router | `NavigationStack` + enum Screen | NavHost + sealed class Route |
| Store | `@MainActor` class + CADisplayLink | ViewModel + Choreographer.FrameCallback |

---

## TESTING CHECKLIST

- [ ] Signal positions show with live PnL from WebSocket
- [ ] Execute button calls POST /signals/execute, shows correct toast per action
- [ ] Streak bar shows correct count, level, XP
- [ ] Emoji reactions increment optimistically, rollback on failure
- [ ] Leaderboard shows both tabs, current user highlighted
- [ ] Signal history cards paginate with cursor
- [ ] Barbell toggle calls PATCH /wallets/strategy-mode, confirmation on OFF
- [ ] Equipment slots: equip/unequip/swap work, stats display correctly
- [ ] Badge shows progress, activates with golden glow when 3/3
- [ ] LFA game modes: Mini/Classic claim combo, Laser submits score
- [ ] POST /lfa/claim actually fires (check pm2 logs)
- [ ] Wallet refreshes after claim/score
- [ ] Auto-claim on navigate away (combo > 0)
- [ ] Slash FX appears on tap, Mugetsu theme when equipped
