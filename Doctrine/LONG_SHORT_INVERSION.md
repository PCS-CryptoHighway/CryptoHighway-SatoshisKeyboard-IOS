# LONG/SHORT SEMANTİK TERSLİĞİ — kanıt, etki, düzeltme tasarımı

## KANIT

LONG/SHORT INVERSION — RAW EVIDENCE FILE (verified by Read/grep/blame, no inference where marked "quote")

===============================================================
PART 1 — THE FOUR CLAIMS, VERIFIED ONE BY ONE
===============================================================

CLAIM 1 — BACKEND MATH. **CONFIRMED, exact.**
`/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer/src/utils/p1xelScore.ts:5-16`
```ts
export const calculatePnL = (pos: ActiveMission, currentPrice: Decimal): Decimal => {
  const positionSize = pos.baseEnergy.times(pos.powerMultiplier).div(pos.deploymentIndex);
  let pnl: Decimal;
  if (pos.side === DeploymentSide.ATTACK) {
    // ATTACK = fiyat düşerse kazanç (eski SHORT)
    pnl = pos.deploymentIndex.minus(currentPrice).times(positionSize);
  } else {
    // REINFORCE = fiyat yükselirse kazanç (eski LONG)
    pnl = currentPrice.minus(pos.deploymentIndex).times(positionSize);
  }
  return pnl;
};
```
ATTACK ⇒ (entry − current) ⇒ profits on a FALL. REINFORCE ⇒ (current − entry) ⇒ profits on a RISE. Code comments state it explicitly.

CLAIM 2 — API NAMING. **CONFIRMED, exact.**
`.../src/features/leverage/activeMission/activeMission.controller.ts:32-35`
```ts
  // Plan §57 — Apple-safe terminology remap (Plan §16.5 + §23.2). DB
  // enum ATTACK/REINFORCE → API LONG/SHORT.
  if (result.side === 'ATTACK') result.side = 'LONG';
  else if (result.side === 'REINFORCE') result.side = 'SHORT';
```
So the fall-profiting side is published to clients as **"LONG"**. Same mapping duplicated in 3 more places (see Part 3).

CLAIM 3 — iOS ORDER SUBMISSION. **CONFIRMED for the code; one detail of the quoted comment differs.**
`/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift:188-192`
```swift
// 2026-05-03 — Display rename: "LONG"→"REINFORCE", "SHORT"→"ATTACK".
// Trading-standard color preserved: Reinforce (green) / Attack (red).
CustomButton(
    title: orderVM.isLoadingCreate ? "..." : (isShort ? "ATTACK" : "REINFORCE"),
    bgColor: isShort ? .colorError : .colorPrimary1,
```
`:204-209`
```swift
// Plan §60 PASS 5 — Backward-compat: ATTACK/REINFORCE legacy
// enum hem legacy backend (z.nativeEnum) hem yeni backend
// (z.preprocess) tarafından kabul edilir. Display "Long"/
// "Short" SideFormatter ile unified — backend response form
// bağımsız. Semantik: isShort=true → SHORT → REINFORCE.
side: isShort ? "REINFORCE" : "ATTACK",
```
Correction to the task text: the belief comment at line 208 reads "Semantik: isShort=true → SHORT → REINFORCE" (the "isShort=false → LONG → ATTACK" wording is at the FILE HEADER, lines 8-10):
```swift
// Rename `isLong` → `isShort`, semantik açık:
//   isShort=true  → SHORT pozisyon → backend "REINFORCE" (legacy enum)
//   isShort=false → LONG pozisyon  → backend "ATTACK"    (legacy enum)
```
Substance of the claim holds: green button (bullish intent, `isShort=false`, label "REINFORCE") sends `side:"ATTACK"` ⇒ DB row ATTACK ⇒ PnL = (entry − current) ⇒ the player profits when the price FALLS. The header belief contradicts p1xelScore.ts.

Extra: the segmented toggle above the button (`:114-132`) labels the same two options "Reinforce" (green, `sideIsShort:false`) / "Attack" (red, `sideIsShort:true`) — same inversion, same colors.

CLAIM 4 — iOS LIVE PnL. **CONFIRMED** (line 165, not "PositionsViewModel.swift:165" in a Terminal folder — actual path is `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/ViewModel/PositionsViewModel.swift`).
`:160-171`
```swift
let priceDiff: Double
// Plan §57 PASS 2 ROLLBACK — backward-compat. Backend deploy
// edilmediği sürece eski "REINFORCE" string'i de gelir; her iki
// form da aynı SHORT semantic'i taşır. iOS hem yeni hem eski
// backend response ile uyumlu çalışır.
if pos.side == "SHORT" || pos.side == "REINFORCE" {
    priceDiff = (currentPrice - entryPrice) / entryPrice
} else {
    priceDiff = (entryPrice - currentPrice) / entryPrice
}
let pnl = priceDiff * margin * leverage
```
Matches backend exactly: "SHORT"/"REINFORCE" gain on a rise; "LONG"/"ATTACK" gain on a fall.

VERDICT ON THE CHAIN: all four confirmed. Math is globally self-consistent. The defect is purely nomenclature: **the thing the product calls "Long" profits when price falls, and the thing it calls "Short" profits when price rises.** Every displayed side label in the app is the exact opposite of what the position actually does.

===============================================================
PART 2 — SURFACE-BY-SURFACE IMPACT MAP
===============================================================
Legend: NAME = what the player sees; MATH = what actually happens; V = internally consistent with the (inverted) convention; X = additional bug beyond the naming inversion.

1. ORDER OPEN — Terminal (Pro) market+limit sheet
   `LongShortSheet.swift:114-132` (toggle) and `:191` (button)
   NAME "Reinforce" (green, bullish read) / "Attack" (red, bearish read) → MATH: Reinforce sends ATTACK = falls-profit; Attack sends REINFORCE = rises-profit. **INVERTED.** V with convention.

2. ORDER OPEN — Terminal 3-zone action panel
   `/CryptoHighway/View/Main/Terminal/CryptoView.swift:172-205`
   ```swift
   //  Sol  A    → Short (attack, red)
   //  Sağ  R    → Long (reinforce, green)
   onAttack: { … tradeIsShort = true … }      // → sheet sends REINFORCE (rises-profit)
   onReinforce: { … tradeIsShort = false … }  // → sheet sends ATTACK (falls-profit)
   ```
   **INVERTED.** The comment's own claim ("attack = short", "reinforce = long") is backwards relative to p1xelScore.ts.

3. ORDER OPEN — Market screen (second trade surface)
   `/CryptoHighway/View/Main/Market/Market.swift:302-322`
   ```swift
   private func createShortOrder() { vm.createOrder(side: "REINFORCE", …) }
   private func createLongOrder()  { vm.createOrder(side: "ATTACK", …) }
   ```
   NAME Long → MATH ATTACK = falls-profit. **INVERTED.** V.

4. LIMIT ORDER FILL DIRECTION — **X, a second, independent inconsistency**
   `.../src/workers/deployment.worker.ts:176-179`
   ```ts
   const isAttack = ord.side === 'ATTACK';
   const shouldFill = (isAttack && mid.lte(limit)) || (!isAttack && mid.gte(limit));
   ```
   ATTACK (shown as "LONG") fills when price ≤ limit — that is BUY-LIMIT behavior, i.e. it follows the DISPLAY name. But the same ATTACK row's PnL is short math. So within the backend itself, limit-fill semantics and PnL semantics for the same enum value disagree. A "Long" limit resting below market fills like a long and then pays like a short.

5. LIMIT ORDER LIST (Orders tab)
   `/CryptoHighway/Components/CryptoMarket/OrdersList.swift:27-30` → `formatSide(order.side)`, color `isLongSide(...) ? green : red`
   `/CryptoHighway/Components/CryptoMarket/OrdersCard.swift:13,36` — `var side: String = "Long"`, `Text("\(leverage)x \(side)")`
   NAME "Long"/green for ATTACK → MATH falls-profit. **INVERTED.** V.

6. POSITION LIST + POSITION CARD
   `/CryptoHighway/Components/Common/PositionsListCore.swift:31-34`
   ```swift
   side: formatSide(position.side),
   sideColor: isLongSide(position.side) ? .colorPrimary1 : .colorError,
   ```
   `/CryptoHighway/Components/CryptoMarket/Positions/PositionsCard.swift:14,29,104`
   ```swift
   var side: String = "Long"
   return "\(leverage)x \(side)"
   Text("\(derivedKeyboardLabel) · \(side.uppercased())")
   ```
   NAME "…x LONG" green → MATH falls-profit. **INVERTED.** V.

7. LIVE uPNL TICKER + Top-Navigator aggregate
   `PositionsViewModel.swift:146-190` (branch at :165, broadcast `.uPnlUpdated` at :183-188)
   MATH matches server; NAME on the same card says the opposite. **INVERTED naming, correct math.** V.

8. THE SIDE FORMATTER ITSELF (single point that fixes/breaks all display)
   `/CryptoHighway/Components/Common/SideFormatter.swift:21-51`
   ```swift
   case "LONG", "ATTACK":  return "Long"
   case "SHORT", "REINFORCE": return "Short"
   func isLongSide(_ raw: String) -> Bool { case "LONG", "ATTACK": return true … }
   func isShortSide(_ raw: String) -> Bool { case "SHORT", "REINFORCE": return true … }
   ```
   This is the canonical inverted dictionary. Everything downstream inherits it. (Also the single best remediation point for display.)

9. CLOSE / CLOSE-ALL-BY-SIDE
   `/CryptoHighway/View/Main/Market/Market.swift:222-224`
   ```swift
   closeButton(side: "REINFORCE", text: "Close\nShort")
   closeButton(side: "ATTACK",   text: "Close\nLong")
   ```
   Backend accepts these (`closeAllActiveMissionsSchema` = `z.nativeEnum(DeploymentSide)`, no LONG/SHORT preprocess — `.../activeMission/activeMission.schema.ts:60-62`). NAME "Close Long" closes ATTACK rows = falls-profit rows. **INVERTED.** V.
   **X (separate bug), Market.swift:237-241:**
   ```swift
   let positions = side != nil ? positionsVM.openPositions.filter { $0.side == side } : positionsVM.openPositions
   let totalPnl = positions.compactMap { Double($0.pnlUsd) }.reduce(0, +)
   ```
   `openPositions[].side` is the sanitized server value "LONG"/"SHORT", compared against "REINFORCE"/"ATTACK" ⇒ filter always empty ⇒ the celebration payload posts pnl 0 / pct 0 for side-scoped close-all. The API call itself (`closeAllPositions(side:)` → `PositionsService.closeAllPosition(side:)`, PositionsViewModel.swift:454-466) is unaffected.

10. TRADE HISTORY (Trades tab / closed positions)
    `/CryptoHighway/Components/CryptoMarket/TradesList.swift:21-30` → `formatSide(position.side)` + `isLongSide` color
    `/CryptoHighway/Components/CryptoMarket/TradesCard.swift:14,92` — `var side: String = "LONG"`, `Text("\(leverage)x \(side)")`
    **INVERTED.** V.

11. LIQUIDATION
    `.../src/features/leverage/activeMission/liquidation.watcher.ts:127,142-146`
    ```ts
    pnl = calculatePnL(pos, price);
    const liquidationThreshold = new Decimal(pos.baseEnergy).mul(0.995);
    if (pnl.abs().lt(liquidationThreshold)) continue;
    void this.safeClose(pos, price);
    ```
    There is NO side-branching liquidation-price formula anywhere; liquidation is purely PnL-driven, so it inherits calculatePnL and is directionally correct FOR THE MATH. Same in `/src/workers/activeMission.worker.ts:238-240` (`pnl.isNegative() && pnl.abs().gte(baseEnergy)`) and `/src/scripts/liquidate-underwater-positions.ts`. **Not an extra bug — but the player's mental model is wrong**: their "LONG" liquidates when price goes UP.
    Note: `activeMission.controller.ts:29` sets `result.liquidationPrice = null` — the server never sends a liquidation price. iOS renders `position.liquidationPrice ?? ""` (`PositionsListCore.swift:43`, `TradesList.swift:30`), so no wrong number is displayed; `PositionsCard.swift:35` has a hardcoded default `"118000"` that is overridden by the empty string at every real call site.

12. PUSH / IN-APP NOTIFICATIONS
    `.../src/workers/deployment.worker.ts:277-288`
    ```ts
    templateKey: 'trade_order_filled',
    data: { symbol: ord.symbol, side: ord.side === 'ATTACK' ? 'Long' : 'Short', … }
    ```
    "Your Long filled" for a falls-profit position. **INVERTED.** V.

13. WEBSOCKET PUSHES (position open/update/close, order updates)
    `.../src/features/leverage/sanitize-side.ts:11-17` (same ATTACK→LONG map), consumed at
    `activeMission.service.ts:75, 307, 389, 595` and `deployment.service.ts:220, 237, 253, 340, 390`; plus inline map at `deployment.worker.ts:290-294`.
    Every realtime payload carries the inverted label. **INVERTED.** V.

14. SIGNAL / AUTOMATIC (MISSION-SOURCED) POSITIONS — worst teaching surface
    `.../src/features/mission/mission.service.ts:71-85`
    ```ts
    const order = await createOrder({ …, side: DeploymentSide.ATTACK, … });
    ```
    ALL signal-driven positions are ATTACK ⇒ every automatic position in the game profits only when price falls, while being presented to the player as "LONG" (`mission.controller.ts:145-149` applies the same remap).
    Seed content makes the mis-teaching explicit — `.../src/seed/start.ts:722-731`:
    ```ts
    truePositionLabel: 'ATTACK',
    currentMarket: 'BULLISH',
    marketTrend: 'UPTREND',
    ```
    i.e. "bullish uptrend ⇒ correct answer is ATTACK", and ATTACK is mathematically the short. Rendered raw at `/CryptoHighway/View/Main/Signal/Signal.swift:106` (`positionName: signal.truePositionLabel ?? ""`) — this string is NOT passed through `formatSide`, so the Signal screen shows the raw DB word while every other screen shows the remapped word.

15. DAILY-CHALLENGE "TAKE TODAY'S POSITION" OFFER — **X, a DOUBLE inversion**
    Backend descriptor: `.../src/features/daily-challenge/daily-challenge.config.ts:43-45` (`side: string; // "ATTACK" | "REINFORCE"`).
    iOS decode: `/CryptoHighway/Service/BackendService/DailyChallengeService.swift:35-46` (`case attack = "ATTACK"`, `displayName` returns the raw word).
    iOS consume: `/CryptoHighway/View/Main/Terminal/CryptoView.swift:729-730`
    ```swift
    // Side pre-fill: ATTACK = short, REINFORCE = long.
    tradeIsShort = (offer.side == .attack)
    ```
    `tradeIsShort = true` → sheet sends `"REINFORCE"` (LongShortSheet.swift:209). So an admin/server offer of **ATTACK is pre-filled as an order that submits REINFORCE** — the opposite DB side from the one the offer names. This is an inversion ON TOP of the global one, so this path is the only one where the offer's stated side and the submitted side genuinely disagree.

16. TRADE-EXECUTION ANIMATION (bull/bear overlay)
    `LongShortSheet.swift:236-239` posts `TradeExecutedPayload(isShort:)`; `CryptoView.swift:497` `attackType = payload.isShort ? .bear : .bull`; Market path `/CryptoHighway/View/Main/Market/MarketScreenViewModel.swift:134-137`
    ```swift
    if side == "SHORT" || side == "REINFORCE" { attackType = .bear } else { attackType = .bull }
    ```
    Green/BULL burst plays for the order that will profit if price falls. **INVERTED.** V.

17. ENGRAVE / SHARE-CARD TEXT (the exported, screenshot-able artifact)
    `/CryptoHighway/Components/CryptoMarket/Positions/PositionsCard.swift:135`
    ```swift
    "\(prettySymbol(coinName)) · \(derivedKeyboardLabel) · \(side.uppercased()) · ENTRY $… · PNL … · SIMULATED — CryptoHighway"
    ```
    `/CryptoHighway/Components/CryptoMarket/TradesCard.swift:251` and `/CryptoHighway/Components/CryptoMarket/OrdersCard.swift:64` — same pattern with `side.uppercased()`.
    Shared artifacts state "LONG" for a position whose PnL moved against price. **INVERTED.** V — and this is the surface that leaves the app.

18. LEADERBOARD / STATS / PORTFOLIO
    `grep -rn "side" src/features/leaderboard src/features/portfolio` → **no matches**. No side-branching there; those aggregate PnL only. Not affected.

19. Non-affected same-word namespaces (checked, unrelated):
    `MarketDeploymentSide` = BUY/SELL for the item marketplace (`src/features/marketplace/**`), `src/features/v3-prompt/prompt.service.ts:7` (`directive:'ATTACK'`, a gated stub per `src/app.ts:254-256`), `fightarena.service.ts:12` (copy only), Swift `isLongPress` in `CandleStickGraph.swift:333-337`. Chart has NO position/side overlay.

===============================================================
PART 3 — BACKEND: EVERY SIDE-BRANCHING SITE AND ITS ASSUMED SEMANTICS
===============================================================
(root `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer`)

| file:line | code | assumed semantics |
|---|---|---|
| src/utils/p1xelScore.ts:8-13 | `if (pos.side === DeploymentSide.ATTACK) pnl = entry−current` | **ATTACK = SHORT** (source of truth for money) |
| src/features/leverage/activeMission/activeMission.controller.ts:34-35 | `ATTACK→'LONG'`, `REINFORCE→'SHORT'` | **ATTACK = LONG** (display) — contradicts the row above |
| src/features/leverage/sanitize-side.ts:11-17 | same map, used by all WS publishes | ATTACK = LONG |
| src/features/leverage/deployment/deployment.controller.ts:24-28 | same map for order responses | ATTACK = LONG |
| src/features/mission/mission.controller.ts:141-149 | same map for signal/mission responses | ATTACK = LONG |
| src/features/leverage/deployment/deployment.schema.ts:14-18 | `z.preprocess(v => v==='LONG' ? 'ATTACK' : v==='SHORT' ? 'REINFORCE' : v)` | ATTACK = LONG (inbound) |
| src/features/leverage/activeMission/activeMission.schema.ts:17 / :61 | `z.nativeEnum(DeploymentSide)` — **no** LONG/SHORT preprocess | raw enum only; a client sending "LONG" to close-all gets 400 |
| src/workers/deployment.worker.ts:177-178 | `shouldFill = (isAttack && mid.lte(limit)) \|\| (!isAttack && mid.gte(limit))` | **ATTACK = LONG** (buy-limit below market) — conflicts with p1xelScore |
| src/workers/deployment.worker.ts:283 | notification `side: ord.side === 'ATTACK' ? 'Long' : 'Short'` | ATTACK = LONG |
| src/workers/deployment.worker.ts:290-294 | pub/sub `ATTACK→'LONG'` | ATTACK = LONG |
| src/features/mission/mission.service.ts:80 | `side: DeploymentSide.ATTACK` for every signal order | inherits: all auto positions are shorts labeled Long |
| src/seed/start.ts:725 | `truePositionLabel:'ATTACK'` with `BULLISH`/`UPTREND` | content assumes ATTACK = LONG |
| src/features/daily-challenge/daily-challenge.config.ts:44 | `side: string; // "ATTACK" \| "REINFORCE"` | raw enum passed to client unremapped |
| src/features/leverage/activeMission/activeMission.service.ts:490,500,508 | `side?: DeploymentSide` filter for close-all, `reason = CLOSE_ALL_${side}` | pass-through, no semantics |
| src/features/leverage/activeMission/liquidation.watcher.ts:127,142 | PnL-driven, no side branch | inherits p1xelScore |
| src/workers/activeMission.worker.ts:238 | PnL-driven, no side branch | inherits p1xelScore |
| src/features/leverage/deployment/deployment.route.ts:34 | swagger `enum: [ATTACK, REINFORCE]` | doc drift (API actually accepts/returns LONG/SHORT) |

Count: **1 site assumes ATTACK = SHORT (the one that pays money); 10 sites assume ATTACK = LONG.**

===============================================================
PART 4 — iOS: EVERY SIDE-BRANCHING SITE
===============================================================
(root `/Users/ustareader/Documents/CryptoHighwayIOS`)

| file:line | code | semantics |
|---|---|---|
| Components/Common/SideFormatter.swift:23-25,36,46 | `"LONG","ATTACK"→"Long"` / `"SHORT","REINFORCE"→"Short"` | ATTACK = LONG (canonical display dict) |
| ViewModel/PositionsViewModel.swift:165 | `if side=="SHORT"\|\|"REINFORCE" → (cur−entry) else (entry−cur)` | **ATTACK = SHORT** (matches server math) |
| NewComponents/Terminal/LongShortSheet/LongShortSheet.swift:8-10 (header) | belief comment "isShort=false → LONG → ATTACK" | ATTACK = LONG |
| …LongShortSheet.swift:122-132 | toggle `("Reinforce", isShort:false)` / `("Attack", isShort:true)` | Reinforce = bullish |
| …LongShortSheet.swift:191-192 | title/color `isShort ? "ATTACK"(red) : "REINFORCE"(green)` | Reinforce = bullish |
| …LongShortSheet.swift:209 | `side: isShort ? "REINFORCE" : "ATTACK"` | ⇒ green/bullish submits ATTACK = falls-profit |
| View/Main/Terminal/CryptoView.swift:172-205 | `onAttack→tradeIsShort=true`, `onReinforce→tradeIsShort=false` | comment says attack=short; net effect inverted |
| View/Main/Terminal/CryptoView.swift:497 | `attackType = payload.isShort ? .bear : .bull` | visual follows label, not math |
| View/Main/Terminal/CryptoView.swift:729-730 | `tradeIsShort = (offer.side == .attack)` | **ATTACK = SHORT** here ⇒ double inversion vs :209 |
| View/Main/Market/Market.swift:223-224 | `"REINFORCE"→"Close Short"`, `"ATTACK"→"Close Long"` | ATTACK = LONG |
| View/Main/Market/Market.swift:237 | `filter { $0.side == side }` vs sanitized "LONG"/"SHORT" | **X** always-empty filter |
| View/Main/Market/Market.swift:308,321 | `createShortOrder→"REINFORCE"`, `createLongOrder→"ATTACK"` | ATTACK = LONG |
| View/Main/Market/MarketScreenViewModel.swift:134-137 | `"SHORT"\|"REINFORCE" → .bear else .bull` | ATTACK = LONG (bull anim) |
| Components/Common/PositionsListCore.swift:32-33 | `formatSide` + `isLongSide` color | ATTACK = LONG |
| Components/CryptoMarket/TradesList.swift:22-23 | same | ATTACK = LONG |
| Components/CryptoMarket/OrdersList.swift:28-29 | same | ATTACK = LONG |
| Components/CryptoMarket/Positions/PositionsCard.swift:14,29,104,135 | `side` text + ENGRAVE string | ATTACK = LONG |
| Components/CryptoMarket/TradesCard.swift:14,92,251 | same | ATTACK = LONG |
| Components/CryptoMarket/OrdersCard.swift:13,36,64 | same | ATTACK = LONG |
| Service/BackendService/DailyChallengeService.swift:36-46 | raw `.attack/.reinforce` + raw `displayName` | unremapped raw enum shown to user |
| View/Main/Signal/Signal.swift:106 | `positionName: signal.truePositionLabel` | raw "ATTACK" shown, bypasses formatSide |
| Components/Animations/PnLCelebrationOverlay.swift:50,65,72 | carries `side` string | display only |

Count: **1 site (live PnL) uses the true math; ~20 sites use the inverted label.**

===============================================================
PART 5 — WHEN THE INVERSION ENTERED (git)
===============================================================

T0 — CORRECT, pre-refactor. `git show a30a24c^:src/utils/pnl.ts`:
```ts
if (pos.side === PositionSide.LONG) {
  pnl = currentPrice.minus(pos.entryPrice).times(positionSize);   // LONG = rises-profit ✔
} else {
  pnl = pos.entryPrice.minus(currentPrice).times(positionSize);
}
```
Enum then: `prisma/migrations/20251020120547_position_schema_added/migration.sql:2` — `CREATE TYPE "PositionSide" AS ENUM ('LONG','SHORT');`

T1 — 2026-04-11, backend `a30a24c` "feat: P1xelcrafts RPG Refactor — complete domain migration" (BREAKING CHANGE, Position→ActiveMission, PnL→P1xelScore). Created `src/utils/p1xelScore.ts` in its current form (`git log -L5,16:src/utils/p1xelScore.ts` shows the block was born here, never edited since). The refactor chose **ATTACK ≙ old SHORT, REINFORCE ≙ old LONG**. `DeploymentSide` was introduced with no migration SQL mapping values (schema.prisma:1648-1651; no `ATTACK` string anywhere under prisma/migrations).

T2 — 2026-04-19, iOS `276b12c` "feat: complete game transformation — navigators, IAP, Apple compliance, missing features". THE INVERSION POINT. Diff on LongShortSheet.swift:
```diff
-                title: … (isLong ? "LONG" : "SHORT"),
+                title: … (isLong ? "ATTACK" : "REINFORCE"),
-                    side: isLong ? "LONG" : "SHORT",
+                    side: isLong ? "ATTACK" : "REINFORCE",
```
iOS mapped LONG→ATTACK; backend had defined ATTACK = old SHORT eight days earlier. The two renames were done under opposite dictionaries.

T3 — 2026-04-20, iOS `5691075` "feat: live PNL, WebSocket fix, UI reverts, barbell fix, feedback system". Live PnL written to the SERVER's dictionary (`git show 56910758:…PositionsViewModel.swift:112` → `if pos.side == "REINFORCE" { (cur−entry) }`), i.e. correct math, cementing the divergence from the label.

T4 — 2026-04-27, backend `f2c2e24` "feat: enable trading endpoints + workers + cron (Plan §60 PASS 15)". Added the API remap `ATTACK→'LONG'` (`git blame` on activeMission.controller.ts:32-35 → f2c2e245, 2026-04-27). This is the moment the fall-profiting side started being *called* "LONG" on the wire.

T5 — 2026-04-28, iOS `055ce1d` "feat: StoreKit IAP + WS idempotent + Localizable comprehensive (Plan §60 PASS 5-16)". The **PASS 2 ROLLBACK** commit. Renamed `isLong`→`isShort` (header comment: "Eski `isLong` flag adı yanıltıcıydı: aslında SHORT-semantik taşıyordu (Plan §57 PASS 2 not'u: 'isLong → previously REINFORCE → now SHORT')"), flipped UI labels back to Long/Short, added the `"SHORT" || "REINFORCE"` backward-compat branch at PositionsViewModel.swift:161-165, and kept the payload `isShort ? "REINFORCE" : "ATTACK"`. The rename fixed the *variable name* to match the label but never re-checked the label against p1xelScore.ts — the inversion was renamed, not resolved.

T6 — 2026-05-03/04, iOS `a3840eb` + `9ac89a1` "feat: TestFlight launch batch — chart + activity + terminal polish". The **display rename** noted in the task: button/toggle text switched from LONG/SHORT to REINFORCE/ATTACK (`git blame` LongShortSheet.swift:188-191 → 9ac89a15, 2026-05-04), payload untouched. Note this rename swapped which WORD sits on the green button but not which enum it sends, so the Terminal sheet now shows RPG words while lists/history show Long/Short via `formatSide` — two vocabularies over one inverted mapping.

T7 — 2026-04-27, iOS `055ce1d`-era `SideFormatter.swift` created (header cites user feedback: "ios tarafi da sacma sapan bazen long yaziyor bazen reinforce yaziyor") — unified all display on the inverted dictionary `"LONG","ATTACK"→"Long"`.

T8 — 2026-06-14, backend `3fa7d0c` "fix(leverage): ban-proof terminology hygiene - sanitize WS/notification side + close/editOrder response" — extended the same inverted remap to WS + notifications (`sanitize-side.ts`), widening the blast radius to realtime and push.

===============================================================
PART 6 — SUMMARY OF DEFECTS
===============================================================
A. GLOBAL NAMING INVERSION (systemic, 30+ sites). Displayed "Long" = mathematically short and vice-versa, in: order sheets ×2, action panel, orders list/card, positions list/card, live uPNL, trades/history, close-all buttons, WS payloads, push notifications, signal/mission auto-positions, share/ENGRAVE strings. Math is consistent everywhere; only the vocabulary is wrong. Single narrowest fix point for display = `SideFormatter.swift:21-51` + the 4 backend remap sites (`activeMission.controller.ts:34-35`, `sanitize-side.ts:16-17`, `deployment.controller.ts:27-28`, `mission.controller.ts:148-149`) + `deployment.worker.ts:283,291-293`; the narrowest fix for behavior = `LongShortSheet.swift:209` + `Market.swift:308,321` (but flipping the submit side without flipping the remap would invert the app twice and require an ActiveMission/Deployment data migration for existing rows).
B. `deployment.worker.ts:177-178` — limit-fill direction follows the LONG label while PnL follows the SHORT math. Genuine internal contradiction, independent of naming.
C. `CryptoView.swift:730` — daily-challenge offer pre-fill inverts a second time; server-offered ATTACK submits REINFORCE.
D. `Market.swift:237` — side-scoped close-all celebration always computes $0 (string namespace mismatch "REINFORCE"/"ATTACK" vs sanitized "LONG"/"SHORT").
E. `Signal.swift:106` + `DailyChallengeService.swift:41-42` — raw DB words "ATTACK"/"REINFORCE" leak to the UI unremapped (also a terminology-hygiene regression against `sanitize-side.ts`'s stated goal).
F. Content-level mis-teaching: `seed/start.ts:722-731` pairs BULLISH/UPTREND with `truePositionLabel:'ATTACK'`, and `mission.service.ts:80` opens every signal position as ATTACK — so the product's "correct answer" in an uptrend is the position that profits from a fall.

---

## DÜZELTME TASARIMI

# SPEC — LONG/SHORT Adlandırma Tersliği Düzeltmesi (kod adı: **SIDE-SEMANTICS v2**)

Tarih: 2026-08-03 · Sahip: baş mimar · Durum: **uygulanmaya hazır spec, kod yazılmadı, branch/commit yok**

> **DURUM (2026-09-04): UYGULANDI — PLAN B.** Sunucu `308c3ba` 2026-08-03 (eklemeli `direction` alanı; teldeki `side` bilerek donuk — eski kurulumlarda uPNL işareti dönmesin diye) · `fde0965` 2026-08-21 (sinyal emirleri etiketten) · iOS `1c9aa7e9` 2026-08-03 + `4fe571a5` 2026-08-24 (`Components/Common/SideFormatter.swift` tek karar noktası; `tools/numbers/yon_sozlugu_guard.py` nöbeti, GEREK-0078). Matematik (`p1xelScore.ts`) değişmedi. Sunucu `tests/side/` 7 süit + `sinyal-yonu` (2026-09-04 lokal DB: 265 test yeşil). Kalan: "Emir doldu" bildirimi hâlâ donuk kelimeyi basıyor (`sanitize-side.ts:129-130 legacyWireSideTitle` → yeni iOS kartıyla zıt) — sunucu indeksi 20.16; §7 takip kuyruğu (minVersion kapısı vb.) AÇIK. Yukarıdaki "Durum" satırı tarihli tutanaktır, değiştirilmedi.
Backend kökü: `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer`
iOS kökü: `/Users/ustareader/Documents/CryptoHighwayIOS`

---

## 0. Karar özeti

Hata **matematikte değil, sözlükte**. Paranın hesaplandığı tek yer (`src/utils/p1xelScore.ts:5-16`) şunu söylüyor ve bu **doğrudur**:

| DB enum | Formül | Gerçek anlamı |
|---|---|---|
| `ATTACK` | `(entry − current) × size` | fiyat düşerse kazanır ⇒ **SHORT** |
| `REINFORCE` | `(current − entry) × size` | fiyat yükselirse kazanır ⇒ **LONG** |

Ürünün her yerinde kullanılan sözlük bunun tam tersi (`ATTACK → "LONG"`). Düzeltme = **sözlüğü ters çevirmek**, 1 satır matematik değiştirmeden.

**Kanonik sözlük (bundan sonra tek gerçek, kod içinde tek yerde tanımlı):**

```
DB → tel (outbound):   ATTACK → "SHORT"      REINFORCE → "LONG"
tel → DB (inbound):    "SHORT" → ATTACK      "LONG"    → REINFORCE
renk:                  LONG = yeşil (colorPrimary1)   SHORT = kırmızı (colorError)
```

**DEĞİŞMEYECEKLER (sert kural):**
- `src/utils/p1xelScore.ts` — tek karakter bile değişmez.
- `prisma/schema.prisma` `DeploymentSide` enum'u (`ATTACK`/`REINFORCE`) — değişmez.
- Hiçbir migration, hiçbir `UPDATE`, hiçbir veri dokunuşu.
- `liquidation.watcher.ts`, `activeMission.worker.ts` likidasyon mantığı (zaten side-branch'siz, PnL güdümlü).
- Mevcut satırların `side` sütunu, `craftedP1x`'i, cüzdan bakiyeleri.

**Bu düzeltmenin kök nedeni tekrarlamasın diye:** eşleme bugün **10 ayrı yerde kopyalanmış** (bu yüzden 3,5 ay yaşadı). Spec, tüm kopyaları tek modüle indirger. Kopyala-yapıştır eşleme yasaklanır.

---

## 1. (a) Minimal doğru düzeltme — dosya/satır

### 1.1 Backend — Görev 1: tek gerçek kaynak modülü

**`src/features/leverage/sanitize-side.ts`** (mevcut dosya, tamamen yeniden yazılır — satır 11-19 dahil):

```ts
// KAYNAK-DOĞRU: p1xelScore.ts:8-13 — ATTACK = (entry−current) = SHORT,
// REINFORCE = (current−entry) = LONG. Bu tablo o formülün türevidir;
// formül değişmeden bu tablo değişemez.
export const DB_TO_WIRE = { ATTACK: 'SHORT', REINFORCE: 'LONG' } as const;
export const WIRE_TO_DB = { SHORT: 'ATTACK', LONG: 'REINFORCE' } as const;

export const remapSideForClient = <T extends Record<string, unknown>>(obj: T) => { ... }
export const wireSide = (s: DeploymentSide) => DB_TO_WIRE[s];       // 'LONG' | 'SHORT'
export const wireSideTitle = (s: DeploymentSide) => (s === 'ATTACK' ? 'Short' : 'Long'); // bildirim copy'si
```

`remapSideForClient` gövdesi `DB_TO_WIRE` üzerinden çalışır; satır 16-17'deki `ATTACK → 'LONG'` **ters çevrilir**.

### 1.2 Backend — Görev 2: 6 outbound sınırı tek modüle bağla (inline kopyalar silinir)

| # | Dosya:satır | Bugün | Sonra |
|---|---|---|---|
| 1 | `src/features/leverage/activeMission/activeMission.controller.ts:32-35` | inline `ATTACK→'LONG'` | `result.side = wireSide(result.side)` |
| 2 | `src/features/leverage/deployment/deployment.controller.ts:22-28` | inline `ATTACK→'LONG'` | aynı helper |
| 3 | `src/features/mission/mission.controller.ts:147-149` | inline `ATTACK→'LONG'` | aynı helper |
| 4 | `src/workers/deployment.worker.ts:288-294` | inline pub/sub map | `remapSideForClient(updated)` |
| 5 | `src/workers/deployment.worker.ts:283` | `side: ord.side === 'ATTACK' ? 'Long' : 'Short'` | `side: wireSideTitle(ord.side)` |
| 6 | `src/features/leverage/sanitize-side.ts` (WS/Redis) | Görev 1'de düzeldi | — |

### 1.3 Backend — Görev 3: inbound sözlük

**`src/features/leverage/deployment/deployment.schema.ts:13-19`**

```ts
// bugün:  v === 'LONG' ? 'ATTACK' : v === 'SHORT' ? 'REINFORCE' : v
// sonra:  v === 'LONG' ? 'REINFORCE' : v === 'SHORT' ? 'ATTACK' : v
```
Ham enum (`'ATTACK'`/`'REINFORCE'`) **passthrough olarak kalır** — çünkü admin/script/mission çağrıları DB değerini kasten gönderir. Passthrough'un eski istemci için anlamı §3'te açıkça yazılı.

**`src/features/leverage/activeMission/activeMission.schema.ts:60-62`** — `closeAllActiveMissionsSchema.side`'a aynı `z.preprocess` eklenir. Bugün sadece `z.nativeEnum` olduğu için istemci `LONG` gönderemiyor; bu eksik hem **D bulgusunun** hem de "iOS ham enum göndermek zorunda" borcunun sebebi.

**`src/features/leverage/deployment/deployment.route.ts:34`** — swagger `enum: [ATTACK, REINFORCE]` → `[LONG, SHORT]` (doküman kayması).

### 1.4 Backend — Görev 4 (zorunlu eşlik eden davranış düzeltmesi, bulgu **B**)

**`src/workers/deployment.worker.ts:176-178`** — LIMIT dolum yönü bugün *etiketi* takip ediyor, PnL'i değil:

```ts
// bugün: shouldFill = (isAttack && mid.lte(limit)) || (!isAttack && mid.gte(limit))
// sonra: ATTACK = SHORT ⇒ limit satış piyasanın ÜSTÜNDE bekler ⇒ mid.gte(limit)
//        REINFORCE = LONG ⇒ limit alış piyasanın ALTINDA bekler ⇒ mid.lte(limit)
const isShort = ord.side === 'ATTACK';
const shouldFill = (isShort && mid.gte(limit)) || (!isShort && mid.lte(limit));
```

Bu, veri değil davranış değişikliğidir ve **şu an PENDING duran LIMIT emirlerini etkiler**. Migration yasak olduğu için: deploy öncesi **salt-okunur** envanter (`§6.1 adım 2`) alınır; yeni kuralla anında dolacak veya artık dolmayacak emirler listelenir. Otomatik iptal/refund YOK — liste kullanıcıya sunulur, karar onundur.

### 1.5 Backend — Görev 5 (öğreti içeriği, bulgu **F**) — ayrı ve fenslenmiş

- `src/features/mission/mission.service.ts:80` — `side: DeploymentSide.ATTACK` sabiti kaldırılır; side, sinyalin `truePositionLabel` alanından türetilir (`WIRE_TO_DB` + ham enum toleransı; bilinmeyen değerde emir açılmaz, hata döner).
- `src/seed/start.ts:725` — `truePositionLabel: 'ATTACK'` → `'LONG'` (içerik `BULLISH`/`UPTREND` ile tutarlı hale gelir).
- `src/features/daily-challenge/daily-challenge.config.ts:44` — `side: string; // "ATTACK" | "REINFORCE"` → `// "LONG" | "SHORT"`; servis sınırında ham enum gelirse `wireSide` ile normalize edilir.

Bu görev, ürünün "doğru cevap" diye öğrettiği şeyi düzeltir; §5'teki doktrin gerekçesiyle **atlanamaz**, ancak ayrı commit olarak stage edilebilir.

### 1.6 iOS — Görev 6: kanonik sözlük

**`/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/Components/Common/SideFormatter.swift:19-51`** — tek dosyada tüm display düzelir:

```swift
func formatSide(_ raw: String) -> String {
    switch raw.uppercased() {
    case "LONG", "REINFORCE":  return "Long"     // (eskiden "LONG","ATTACK")
    case "SHORT", "ATTACK":    return "Short"    // (eskiden "SHORT","REINFORCE")
    default: return raw
    }
}
func isLongSide(_ raw: String) -> Bool  { ["LONG","REINFORCE"].contains(raw.uppercased()) }
func isShortSide(_ raw: String) -> Bool { ["SHORT","ATTACK"].contains(raw.uppercased()) }

/// Emir gönderiminde kullanılacak TEK kelime dağarcığı. Ham enum artık gönderilmez.
func wireSide(isShort: Bool) -> String { isShort ? "SHORT" : "LONG" }
```

Dosya başlığındaki gerekçe notu, `p1xelScore.ts:8-13`'e atıfla yeniden yazılır.

### 1.7 iOS — Görev 7: canlı PnL dalı (davranış **aynen korunur**)

**`CryptoHighway/ViewModel/PositionsViewModel.swift:159-171`**

```swift
// bugün: if pos.side == "SHORT" || pos.side == "REINFORCE" { (cur−entry) } else { (entry−cur) }
// sonra:
if isLongSide(pos.side) { priceDiff = (currentPrice - entryPrice) / entryPrice }
else                    { priceDiff = (entryPrice - currentPrice) / entryPrice }
```

**Kritik ispat (bu satır neden PnL'i değiştirmez):** bir `ATTACK` satırı için bugün tel `"LONG"` gelir → `else` dalı → `(entry−cur)`. Düzeltmeden sonra tel `"SHORT"` gelir → `isLongSide == false` → `(entry−cur)`. **Aynı sonuç.** Sözlük ve dal birlikte döndüğü için her mevcut satırın hesabı birebir korunur. `REINFORCE` için de simetrik olarak `(cur−entry)` kalır.

### 1.8 iOS — Görev 8: emir gönderimi + buton etiketleri

**`CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift`**

| Satır | Bugün | Sonra |
|---|---|---|
| 4-10 (başlık yorumu) | `isShort=false → LONG → backend "ATTACK"` (YANLIŞ inanç) | doğrulanmış sözlük + `p1xelScore.ts:8-13` atfı |
| 116-132 (toggle) | `("Reinforce", isShort:false)` / `("Attack", isShort:true)` | `("Long", isShort:false)` / `("Short", isShort:true)`; renkler aynen (yeşil sol / kırmızı sağ) |
| 188-192 (buton) | `title: isShort ? "ATTACK" : "REINFORCE"` | `title: isShort ? "SHORT" : "LONG"`; `bgColor` aynen |
| 204-209 (payload) | `side: isShort ? "REINFORCE" : "ATTACK"` | `side: wireSide(isShort: isShort)` ⇒ `"SHORT"`/`"LONG"` |
| 236-239 | `TradeExecutedPayload(isShort:)` | **değişmez** — `isShort` artık gerçekten short demek, bull/bear animasyonu kendiliğinden doğrulanır |

**`CryptoHighway/View/Main/Market/Market.swift`**

| Satır | Bugün | Sonra |
|---|---|---|
| 221-224 | `closeButton(side:"REINFORCE", "Close Short")` / `("ATTACK","Close Long")` | `("SHORT","Close Short")` / `("LONG","Close Long")` (backend Görev 3 preprocess'i şart) |
| 237 | `filter { $0.side == side }` — ham enum vs sanitize edilmiş değer ⇒ **daima boş** (bulgu D) | `filter { side == "LONG" ? isLongSide($0.side) : isShortSide($0.side) }` |
| 305-322 | `createShortOrder → "REINFORCE"`, `createLongOrder → "ATTACK"` | `"SHORT"` / `"LONG"` |

**`CryptoHighway/View/Main/Market/MarketScreenViewModel.swift:133-137`** → `attackType = isShortSide(side) ? .bear : .bull`.

**`CryptoHighway/View/Main/Terminal/CryptoView.swift`**
- `171-176` ProActionPanel yorumu ("Sol A → Short", "Sağ R → Long"): **kod değişmez** — `onAttack → tradeIsShort = true` yeni sözlükte zaten doğrudur (A = Attack = ATTACK = short). Yorum artık gerçeği söylüyor; sadece "artık doğrulanmıştır" notu eklenir.
- `729-730` `tradeIsShort = (offer.side == .attack)` — **kod değişmez**; çift terslik (bulgu C) sözlük düzelince kendiliğinden çözülür. Yorum güncellenir. Offer sözlüğü Görev 9 ile kanonikleşir.
- `397` yorum güncellenir.

**`CryptoHighway/Service/BackendService/DailyChallengeService.swift:33-46`** (Görev 9) — enum ham değerleri kanonikleşir (`long = "LONG"`, `short = "SHORT"`), eski `ATTACK`/`REINFORCE` için tolere eden custom `init(from:)` bırakılır; `displayName` → `formatSide(rawValue)` (ham DB kelimesi artık UI'a sızmaz).

**`CryptoHighway/View/Main/Signal/Signal.swift:106`** (bulgu E) → `positionName: formatSide(signal.truePositionLabel ?? "")`.

**Yorum/doküman kayması:** `CryptoHighway/View/MainTabView.swift:124-133`, `CryptoHighway/Routing/MainFlowRouter.swift:40`.

**Düşük öncelik ama aynı PR'da:** `PositionsCard.swift:14`, `TradesCard.swift:14`, `OrdersCard.swift:13` — `var side: String = "Long"` varsayılanları `""` yapılır (yanlış varsayılanın ENGRAVE/paylaşım metnine sızma ihtimali kapanır). `PositionsCard.swift:35`'teki `"118000"` sabit likidasyon varsayılanı **kapsam dışı**, ayrı iş olarak not edilir.

### 1.9 Değişiklik hacmi

Backend 13 dosya-noktası (formül ve enum hariç), iOS 13 dosya, **0 migration, 0 veri yazımı**.

---

## 2. (b) Mevcut açık pozisyonlar

### 2.1 Gerçekte ne olur

| Şey | Değişir mi? |
|---|---|
| DB `side` sütunu | **Hayır** |
| `craftedP1x` / gerçekleşen PnL | **Hayır** |
| Canlı uPNL sayısı ve işareti | **Hayır** (§1.7 ispatı) |
| Likidasyon eşiği ve yönü | **Hayır** (PnL güdümlü) |
| Kapanış tutarı, cüzdan | **Hayır** |
| Ekranda görünen **kelime** | **Evet** — "12x LONG" → "12x SHORT" |
| Kartın rengi | **Evet** (kelimeyle birlikte) |
| Bekleyen LIMIT emrin dolum yönü | **Evet** — Görev 4, ayrıca ele alınır |

Yani: **hiçbir oyuncunun parası, pozisyon yönü veya riski geriye dönük değişmez; sadece o pozisyonun adı doğrulanır.**

### 2.2 Üç seçenek

**(i) Etiket düzeltmesi herkese anında, sessizce.**
Artı: en basit, tek sözlük, sıfır ek kod. Eksi: açık pozisyonu olan oyuncu "LONG"un bir gecede "SHORT" olduğunu görür ve **pozisyonunun çevrildiğini** sanar. Support/İnceleme riski; güven kaybı. Sessizlik, düzeltmeyi hataya benzetir.

**(ii) Yalnız yeni pozisyonlar doğru etiketli, eskiler kapanana kadar eski etiketle.**
**REDDEDİLDİ.** Gerekçe: (1) satır bazlı "etiket çağı" bilgisi gerektirir ⇒ yeni kolon ⇒ **migration yasak**; (2) aynı ekranda iki sözlük = kalıcı çift render yolu ve gelecekteki her bakımın tuzağı; (3) **eğitim ürünüdür** — bilinerek yanlış etiket göstermek, düzeltmenin varlık sebebini iptal eder; (4) tarihçe (Trades) sonsuza dek karışık kalır.

**(iii) Düzeltme + oyuncuya tek seferlik açıklama.** ✅ **ÖNERİLEN**
(i)'nin tüm teknik sadeliği + tek ekranlık dürüstlük.

### 2.3 Önerilen uygulama (iii)

- Tetik: düzeltilmiş build'in **ilk açılışı** ve kullanıcının ≥1 açık pozisyonu **veya** ≥1 kapanmış işlemi varsa. Yeni kullanıcıya **gösterilmez** (düzeltilecek bir yanlış görmediler).
- Kalıcılık: `UserDefaults` tek atımlık anahtar `sideSemanticsNoticeShown_v2`. **Sunucu bağımlılığı yok, flag yok, backend deploy'una bağlı değil.**
- Yüzey: mevcut bilgi kartı/alert deseni (yeni host yok — Overlay Exclusion kuralı gereği yeni celebration host'u açılmaz).
- Ton: sakin, teknik, suçlayıcı değil, yatırım tavsiyesi içermez, SIMULATED çerçeveyi korur.

Taslak copy (EN):
> **We corrected a naming error.**
> Position directions were labelled the wrong way round: what the app called *Long* was mathematically a *Short*, and vice-versa. We fixed the labels. **Nothing about your positions changed** — no entry, no size, no profit or loss, no liquidation level. Only the name on the card is now correct. All trading here is simulated.

Taslak copy (TR):
> **Bir adlandırma hatasını düzelttik.**
> Pozisyon yönleri ters etiketlenmişti: uygulamanın *Long* dediği şey matematiksel olarak *Short*'tu, tersi de geçerliydi. Etiketleri düzelttik. **Pozisyonlarınızda hiçbir şey değişmedi** — giriş, büyüklük, kâr/zarar ve likidasyon seviyesi aynı. Yalnızca karttaki isim artık doğru. Buradaki tüm işlemler simülasyondur.

- App Store "What's New" tek satır: *"Fixed inverted Long/Short labels. No positions were changed."*

---

## 3. (c) Geriye dönük uyumluluk ve güvenli sıralama

### 3.1 Dört kombinasyonun tam analizi

| İstemci | Backend | Etiket | Canlı uPNL işareti | Emir yönü | Close-all | Sonuç |
|---|---|---|---|---|---|---|
| eski | eski (bugün) | **yanlış** | doğru | **ters** (yeşil = short açar) | etikete ters ama tutarlı | bugünkü hata |
| eski | **yeni** | *doğru olur* (tel kelimesini aynen basıyor) | **TERS** ⚠️ | hâlâ ters (ham enum gönderiyor, passthrough) | "Close Long" artık SHORT etiketli kovayı kapatır | **KABUL EDİLEMEZ** |
| **yeni** | eski | yanlış | **TERS** ⚠️ | ters (yeni `"LONG"` → eski preprocess → ATTACK) | bozuk | **KABUL EDİLEMEZ** |
| yeni | yeni | doğru | doğru | doğru | doğru | hedef |

⚠️ satırının sebebi: `PositionsViewModel.swift:165` işareti **tel kelimesine** göre seçiyor. Tel kelimesinin anlamı değişince eski istemcinin yerel tick interpolasyonu ters döner — sunucudan gelen `pnlUsd` doğru gelse bile oyuncu her fiyat tick'inde kâr/zarar işaretinin zıplamasını görür.

**Sonuç: PLAN A'da tek taraflı güvenli sıra YOKTUR. iOS ve backend birlikte canlı olmalıdır.**

### 3.2 PLAN A — Atomik çevirme (§1'in tamamı) — **ÖNERİLEN, tek koşulla**

**Koşul:** Eski sözleşmeyi kullanan, zorla güncellenemeyen **halka açık bir build yok** (App Store'da yayında değil; TestFlight test kullanıcıları kontrol altında ve yeni build'e alınabilir).
Doğrulama sorumluluğu kullanıcıda; bu tek soru planı belirler.

Sıralama:
1. Backend dalı + iOS dalı **birlikte** yazılır, birlikte review edilir, **hiçbiri deploy edilmez**.
2. iOS build App Store Connect'e yüklenir, review'a gönderilir.
3. Apple onayı **beklenir**. Onay gelmeden backend deploy edilmez.
4. Release'i "manual release" olarak tut. Backend deploy → duman testi (§6) → hemen ardından iOS release "Release this version".
5. Maruziyet penceresi = backend deploy ile ilk kullanıcı güncellemesi arası. TestFlight'ta bu pencere, testçilere yeni build zorunlu kılınarak dakikalara indirilir.
6. Geri alma: tek `git revert`. Veri değişmediği için revert **eksiksizdir** (§6.4).

### 3.3 PLAN B — Ek alanlı sözleşme sürümleme — **eski build varsa ZORUNLU**

Koşul sağlanmıyorsa (yayında eski sürüm var), `side`'ın **anlamına dokunulmaz**:

- Backend outbound: `side` **bugünkü haliyle donar** (ters ama eski istemci için tutarlı). Aynı 6 sınıra **ek alan** yazılır: `direction: "LONG" | "SHORT"` = `wireSide(dbSide)` (doğru sözlük).
- Backend inbound: `createOrder` gövdesine opsiyonel `direction` eklenir. `direction` varsa **o kazanır** ve `WIRE_TO_DB` ile doğru enum'a çevrilir; yoksa mevcut legacy `side` yolu **bit-birebir korunur**. `closeAll` için de aynı.
- iOS: yalnız `direction` okur/yazar; `side` alanını hiç görmez. `SideFormatter` yine kanonik sözlüğe geçer ama girdisi artık `direction`'dır.
- Eski istemci: **davranışı byte-birebir aynı kalır** — sıfır regresyon, sıfır ters tick, açık pozisyonlarda sıfır etki. Etiketleri güncelleyene kadar yanlış kalır (bugünkü durum *— 2026-08-03; iOS `4fe571a5` 2026-08-24 ile etiketler güncellendi*), düzeltme onlara update ile ulaşır.
- Deploy sırası **serbest**: backend tek başına, önce ve güvenle deploy edilebilir (tamamen eklemeli). iOS istediği zaman çıkar.
- Borç: `side` bir süre telde ters kalır. Kapanışı: eski build popülasyonu sıfırlandığında `side` response'lardan **silinir** (ayrı, planlı iş).

### 3.4 Her iki planın ortak takip işi (bu PR'da değil)

`minVersion` altyapısı backend'de var (`src/features/app/app.service.ts`, `app.schema.ts`) ama iOS'ta **yalnız Settings ekranında gösteriliyor** (`AppInfoViewModel` sadece `AppVersionSheet`/`Settings` tarafından tüketiliyor) — **zorlayıcı kapı yok**. Bir sonraki sözleşme değişikliğinin güvenli olması için `AppCoordinator` seviyesinde `minVersion` engeli açılmalı. Bu spec'in kapsamı dışında, ancak PLAN A'yı gelecekte "koşulsuz güvenli" yapan tek şey budur.

---

## 4. (d) Buton dili — karar

**KARAR: Standart `LONG` / `SHORT`'a dönülür. Yeşil = LONG, kırmızı = SHORT korunur.**

Gerekçeler:

1. **Doktrin.** `Doctrine/TRUE_MIND_EDUCATION.md:493` üç eğitimin üçüncüsünü açıkça "**CryptoMarket'te kripto trading eğitimi**" diye tanımlıyor ve `:512` CryptoMarket'i "en içteki, en çok acıtan test" yapıyor. Oyuncunun burada öğrendiği kelime, gerçek borsada karşılaşacağı kelime olmalıdır. Kendi lehçesini öğreten bir eğitim, eğitim değildir — özellikle şu an o lehçe **tersini** öğretiyorken.
2. **Apple gerekçesi zaten terk edilmiş.** RPG kelimeleri "Apple-safe" diye konmuştu (`sanitize-side.ts` başlığı, `deployment.controller.ts:22-25`) — ama backend bugün zaten `LONG`/`SHORT` yayınlıyor ve iOS'ta tüm listeler/kartlar/geçmiş `formatSide` ile "Long"/"Short" gösteriyor. `ATTACK`/`REINFORCE` yalnız Terminal'in iki butonunda kalmış. Yani ürün **tek uygulamada iki sözlük** taşıyor; bu, hatanın gizlenmesini kolaylaştıran şeyin ta kendisi.
3. **Tek kelime = tek hakikat.** Emir açan yüzeydeki kelime ile pozisyon kartındaki kelime aynı olmalı; aksi halde oyuncu eşlemeyi kafasında yapmak zorunda kalır ve tam bu eşleme yanlıştı.

**Kimlik nereye gider (silinmez, dönüştürülür):** ATTACK/REINFORCE karakteri **metinden çıkar, histe kalır** —
- `ProActionPanel`'in A/R glif kimliği, sesleri (`ActionSound.attack`), `MarketAttackOverlay` bull/bear patlaması, haptikler **aynen korunur**;
- butonların altına ikincil, küçük punto kimlik satırı bırakılabilir: `LONG` (birincil) · *reinforce* (ikincil, opsiyonel);
- iç kod adları (`onAttack`, `attackType`, `MarketAttackOverlay`) **değişmez** — bunlar oyuncuya görünmeyen isimler, gereksiz diff üretmezler.

---

## 5. (e) Test senaryoları

Backend: yeni dosya `tests/leverage/side-semantics.test.ts` (mevcut `tests/leverage/*` deseniyle). iOS: **proje bir test target'ı içermiyor** (`CryptoHighwayTests` yok) — bu yüzden T13 için `#if DEBUG` altında çalışan saf-fonksiyon self-check dosyası + T14/T15 için simülatör matrisi öngörülür. Xcode proje dosyasına test target eklemek bu değişikliğin kapsamı dışıdır.

| # | Senaryo | Beklenen |
|---|---|---|
| **T1** | **Formül kilidi (regresyon).** `calculatePnL` altın değerler: ATTACK entry 100 → fiyat 90; REINFORCE entry 100 → fiyat 110 (aynı size) | Her ikisinde de **pozitif ve bugünküyle birebir aynı sayı**. Bu test, formülün kazara değişmesini kalıcı olarak engeller. |
| **T2** | **Outbound sözlük, 6 sınır.** REST pozisyon listesi, REST emir yanıtı, mission yanıtı, WS pozisyon publish, WS emir publish, bildirim payload'u | Hepsinde `ATTACK → "SHORT"`, `REINFORCE → "LONG"`; bildirimde `"Short"`/`"Long"` |
| **T3** | **Inbound sözlük.** `POST /order {side:"LONG"}` ve `{side:"SHORT"}` | DB satırı sırasıyla `REINFORCE` ve `ATTACK` |
| **T4** | **Legacy passthrough.** `{side:"ATTACK"}` | DB satırı `ATTACK` (değişmedi) — eski istemci davranışının belgelenmiş kilidi |
| **T5** | **Uçtan uca LONG.** `LONG` aç (entry 100) → fiyat 110 → canlı PnL → kapat | Satır `REINFORCE`; canlı PnL **> 0**; kapanış `craftedP1x` **> 0**; her yanıtta `side == "LONG"` |
| **T6** | **Uçtan uca SHORT.** `SHORT` aç (entry 100) → fiyat 90 → kapat | Satır `ATTACK`; PnL **> 0**; `side == "SHORT"` |
| **T7** | **Yanlış yön işareti.** `LONG` aç (entry 100) → fiyat 90; `SHORT` aç → fiyat 110 | Her ikisinde PnL **< 0** |
| **T8** | **Likidasyon yönü.** `REINFORCE` (LONG) satır → fiyat baseEnergy'yi silecek kadar **düşer**; ayrıca aynı satır fiyat **yükselirken** | Düşüşte likide olur; yükselişte **olmaz**. `ATTACK` (SHORT) için simetrik ters. `liquidation.watcher.ts` ve `activeMission.worker.ts` yolları ayrı ayrı. |
| **T9** | **LIMIT dolum yönü (bulgu B).** LONG limit piyasa altında / üstünde; SHORT limit piyasa üstünde / altında | LONG yalnız `mid ≤ limit`'te dolar; SHORT yalnız `mid ≥ limit`'te. Negatif vakalar dolmamalı. |
| **T10** | **Eski kayıt değişmezliği.** Değişiklik öncesi mantıkla hesaplanmış altın anlık görüntüye karşı: sabitlenmiş fiyatla `ATTACK` ve `REINFORCE` satırları için PnL, kapanış tutarı, cüzdan deltası | **Tam eşitlik.** Bu test spec'in en önemli garantisidir. |
| **T11** | **close-all by side.** `{side:"SHORT"}`, `{side:"LONG"}`, side'sız | Sırasıyla yalnız `ATTACK` satırları, yalnız `REINFORCE` satırları, hepsi. `LONG`/`SHORT` artık 400 dönmemeli (Görev 3). |
| **T12** | **Sinyal/mission (bulgu F).** `truePositionLabel: 'LONG'` + `BULLISH`/`UPTREND` sinyalinden pozisyon aç | Satır `REINFORCE`; yanıt `side == "LONG"`; yükselişte kâr. Bilinmeyen etikette emir açılmaz. |
| **T13** | **iOS saf fonksiyon tablosu** (`#if DEBUG` self-check): `formatSide`/`isLongSide`/`isShortSide` × {LONG, SHORT, ATTACK, REINFORCE, long, bilinmeyen}; `wireSide(isShort:)` gidiş-dönüş; PnL dalı işareti 4 girdi için | Tablonun tamamı geçer; bilinmeyen değer ham döner ve `isLongSide` **false** verir (savunmacı) |
| **T14** | **iOS UI matrisi (simülatör, elle).** Yeşil butona bas → ağ gövdesi; animasyon; kart etiketi; canlı tick işareti sunucu `pnlUsd` işaretiyle | Gövde `side:"LONG"`; **bull** patlaması; kart "Long" + yeşil; tick işareti sunucu ile **aynı yönde**. Kırmızı buton için simetrik ters. |
| **T15** | **Dışa çıkan yüzey.** ENGRAVE/paylaşım metni (`PositionsCard.swift:135`, `TradesCard.swift:251`, `OrdersCard.swift:64`) + Signal ekranı (`Signal.swift:106`) + Daily offer copy | Doğru yön kelimesi; ham `ATTACK`/`REINFORCE` **hiçbir yüzeyde görünmüyor**; `SIMULATED` ibaresi korunuyor |

Ek kabul kriteri: `grep -rn "'ATTACK'" src/ --include="*.ts"` sonucunda kalan tek grup = `p1xelScore.ts`, `sanitize-side.ts` tablosu, prisma tipleri ve mission/script'lerin kasıtlı DB kullanımları. Kopyalanmış inline eşleme **sıfır**.

---

## 6. (f) Doğrulama planı — "mevcut pozisyonlar etkilenmedi" nasıl kanıtlanır

### 6.1 Deploy öncesi (salt-okunur, prod'da güvenli)

1. **Anlık görüntü.** Yeni salt-okunur script `src/scripts/side-semantics-snapshot.ts` (yalnız `findMany`, tek bir `update`/`create` içermez): tüm `status = OPEN` `ActiveMission` için `id, userId, side, deploymentIndex, baseEnergy, powerMultiplier, craftedP1x` + **sembol başına sabitlenmiş fiyatla** hesaplanan `calculatePnL`. Çıktı `snapshot-pre.json`.
2. **Bekleyen LIMIT envanteri** (Görev 4 için): tüm `PENDING` `LIMIT` emirleri + o anki mid; "yeni kuralla anında dolar" ve "artık dolmaz" kovalarına ayrılmış liste. Karar kullanıcıya sunulur; otomatik işlem yok.
3. **Cüzdan taban çizgisi.** Açık pozisyonu olan kullanıcıların bakiyeleri.
4. **API taban çizgisi.** 5 örnek açık pozisyon için ham HTTP yanıtları kaydedilir.

### 6.2 Kod düzeyinde kanıt (deploy'dan bağımsız)

- `git diff --stat` çıktısında **`prisma/` altında sıfır dosya**, `src/utils/p1xelScore.ts` **sıfır satır**.
- Diff'te yeni `prisma.activeMission.update` / `.updateMany` / ham SQL **yok**.
- T1 ve T10 yeşil = formül ve eski-kayıt davranışı kilitli.

### 6.3 Deploy sonrası (aynı sabitlenmiş fiyatlarla)

1. `snapshot-post.json` üretilir. **`diff snapshot-pre.json snapshot-post.json` boş olmalı** — `side` DB değeri dahil hiçbir alan değişmemiş olmalı (DB alanı zaten çevrilmiyor; çevrilen tel alanı).
2. 5 örnek pozisyonun API yanıtları taban çizgisiyle karşılaştırılır: **tek fark `side` kelimesi**; `pnlUsd`, `entryPrice`, `marginUsd`, `sizeUsd`, `leverage` **birebir aynı**.
3. Kapanmış 20 işlem örneklenir: `craftedP1x` değişmemiş.
4. Cüzdan bakiyeleri: yalnız normal oyun aktivitesi kaynaklı fark.
5. Likidasyon watcher: sabitlenmiş fiyatla "risk altında" sayılan pozisyon kümesi öncesi/sonrası **aynı**.
6. Duman testi (canlı, küçük tutar): 1 LONG aç → yükselişte artı görünüyor → kapat; 1 SHORT aç → düşüşte artı → kapat. Cihazda, zorla yeniden başlatılmış build ile (bkz. iOS Cihaz Build Reçetesi).

### 6.4 Geri alma

Veri dokunulmadığı için geri alma **eksiksizdir**: backend tek `git revert` + deploy; iOS bir sonraki build. Revert sonrası eski sözlük geri gelir, hiçbir satır tutarsız kalmaz. PLAN B'de geri alma daha da ucuzdur (yalnız eklenen alan ölür, `side` hiç değişmemiştir).

---

## 7. Kapsam dışı (bilinçli), takip kuyruğu

1. `AppCoordinator` seviyesinde `minVersion` zorlayıcı kapısı — gelecekteki sözleşme değişikliklerinin güvenlik kolu (§3.4).
2. `PositionsCard.swift:35` sabit `"118000"` likidasyon varsayılanı (bugün her gerçek çağrı yerinde boş string ile eziliyor, görünür hata yok).
3. Sunucunun likidasyon fiyatını hiç göndermemesi (`activeMission.controller.ts:29` `liquidationPrice = null`) — eğitim değeri yüksek ayrı bir iş.
4. PLAN B seçilirse: eski build popülasyonu sıfırlandığında `side` alanının response'lardan kaldırılması.
5. Marketplace `MarketDeploymentSide` (BUY/SELL) — **ilgisiz namespace, dokunulmaz**.