# CryptoHighway — App Store Review Notes

> Paste the relevant sections into **App Store Connect → App Review Information → Notes**.
> Demo credentials go into the **Sign-In Information** fields on the same screen.
> Items in `[BRACKETS]` must be filled in by the developer before submitting.

---

## 1. One-paragraph summary

CryptoHighway (bundle id `com.pcs.cryptohighway`, developer **PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ**, Istanbul, Türkiye) is a **crypto-trading-THEMED iOS game — not a real exchange and not a real-money app**. Every trade is **simulated** and played with **virtual in-game currency** (P1X and Gold). There is **no real money, no real cryptocurrency, no deposits, no withdrawals, and no cash-out** of any kind. Real coin tickers and live prices (BTC / ETH / SOL, sourced from the public Binance WebSocket API) are shown only for an authentic look-and-feel; no real trading, transfer, custody, or mining ever takes place. The heart of the app is **"LFA" (Laser Focus Again)** — a focus / patience / skill tapping game with combos, drops, tiers, and a leaderboard. The trading terminal is the wrapper; LFA is the actual game.

---

## 2. Age rating — 17+ (honest justification)

The app is rated **17+** because its theme depicts **simulated trading mechanics that mirror those of a real exchange** (leveraged-style positions, live-price reactions, upgrade-chance mechanics), which is gambling-adjacent in look-and-feel even though it is fully simulated and uses only virtual currency. We deliberately chose the most conservative rating rather than understating the theme. The app **additionally enforces a 17+ age gate in code, on both entry paths**: the final sign-up screen (`View/Auth/CreateAccount/StartView.swift`) and the guest entry screen (`View/Auth/GuestEntryView.swift`) each require a date of birth via the same shared `AgeGateField` component, and the continue button is **disabled** unless the computed age is **≥ 17** ("You must be at least 17 years old to use this app."). The backend independently enforces the same 17+ threshold when a guest account is created. Note the upgrade system (Quantum Forge) is **not random gambling** — it shows the exact success probability before each attempt and offers a deterministic 100%-guaranteed path (max resources), so there is always a non-random way forward.

---

## 3. Encryption / Export compliance

The app uses **only standard, exempt encryption**: HTTPS / TLS for network calls to our backend and Firebase. It does **not** implement, contain, or use any proprietary or non-standard cryptography.

- In **App Store Connect → Export Compliance**, answer **"No"** to "Does your app use non-exempt encryption?" (the app qualifies for the standard HTTPS/TLS exemption).
- This is already declared in the binary: **`ITSAppUsesNonExemptEncryption = NO`** is set in `Info.plist` and the build settings, so no annual self-classification report is required.

---

## 4. In-app purchases (StoreKit 2)

All 10 products are **real StoreKit 2 products** and grant **in-game virtual benefits only** — never real money, real crypto, or anything redeemable outside the app. Purchase flow is atomic: the transaction is finished **only after** our backend verifies it (`IAPManager.swift`). (Per-product ASC copy lives in the server repo: `docs/asc-product-metadata.md` — starter099 is §9, season pass is §10.)

| Product ID | Type | What it grants (virtual only) |
|---|---|---|
| `com.cryptohighway.gold_tier_1` | Consumable | 1,000 in-game Gold |
| `com.cryptohighway.gold_tier2` | Consumable | 5,000 in-game Gold |
| `com.cryptohighway.gold_tier3` | Consumable | 25,000 in-game Gold |
| `com.cryptohighway.pack.starter` | One-time (Non-Consumable) | Starter Pack of virtual items |
| `com.cryptohighway.pack.starter099` | One-time (Non-Consumable) | First Step Pack — 500 Gold + 1 Boost Scroll |
| `com.cryptohighway.pack.season1_premium_pass` | One-time (Non-Consumable) | Highway Pass — unlocks the Season 1 premium reward track (rewards still earned by playing; no P1X) |
| `com.cryptohighway.sub.basic` | Auto-renewable (monthly) | LFA Basic tier — cosmetic / passive in-game benefits |
| `com.cryptohighway.sub.premium` | Auto-renewable (monthly) | LFA Premium tier |
| `com.cryptohighway.sub.pro` | Auto-renewable (monthly) | LFA Pro tier |
| `com.cryptohighway.sub.ultimate` | Auto-renewable (monthly) | LFA Ultimate tier |

**Important:** The primary reward currency **P1X is never sold** and is **not** included in any IAP or subscription — it is earned only through gameplay. IAPs grant Gold and tier benefits only.

**How to test in sandbox:**
1. Sign in to the demo account (Section 7), then open the **Store / Paywall** (Section 6).
2. The paywall has three tabs: **Subscriptions / Gold / Packs**. To verify the full sandbox purchase loop, use a **Gold consumable** (e.g. `com.cryptohighway.gold_tier_1`) — consumables are always re-purchasable; the **Starter Pack** is also purchasable once. **NOTE:** the demo account is pre-provisioned with an active subscription, so the **Subscription** cards already show **ACTIVE** and will not start a new purchase for tiers at or below the active one — this is expected; please test IAP with a Gold consumable.
3. The App Review sandbox environment uses a **Sandbox Apple ID** automatically (no real charge). If prompted, use your sandbox tester or tap through the sandbox confirmation.
4. After the sandbox purchase completes, our backend verifies the transaction and the corresponding **virtual** Gold / tier is granted in-app.
5. Per Apple 3.1.2, the paywall exposes **Terms (EULA)** and **Privacy Policy** links directly.

---

## 5. First-launch mandatory disclaimer (EN + TR)

On first launch (immediately after the user reaches the main app), a **non-dismissible** full-screen disclaimer modal appears (`DisclaimerModal.swift`). It **cannot be tapped away** — the reviewer must tap the single CTA **"I Understand"** (English) / **"Anladım"** (Turkish) to proceed. It is shown once and tracked via the UserDefaults flag `hasSeenFirstLaunchDisclaimer`; it can be reopened anytime from **Settings → (see disclaimer)**.

The text is fetched from the backend with a **hard-coded bilingual fallback**, so the reviewer never sees an empty modal. It plainly states, in EN and TR:

- All in-game currencies (P1X and Gold) and items are **entirely virtual**, have **no real-world value**, **cannot be exchanged for real money/crypto**, and **cannot be transferred outside the app**.
- Crypto names and prices (BTC/ETH/SOL) are from the **public Binance API**, shown only as aesthetic context — **no real trading, transfer, custody, or mining**.
- Prices update live and mechanics mirror a real exchange so the **focus/skill is authentic**, but **everything is a simulation with virtual currency** — no real money, no real trades, no deposits/withdrawals.
- Subscriptions unlock in-game items with cosmetic passive effects; auto-renew terms and cancel path are disclosed.
- Nothing in the app is **financial advice** or an investment recommendation.

A persistent inline footer ("Simulated prices for gameplay only. No real transactions are executed. Price data via public market data feeds (e.g. Binance).") is also shown on every live-price surface.

---

## 6. How to reach the key surfaces

After login the app opens to `MainTabView`. The bottom tabs are **LFA** (formerly "Streak" hub) and **Terminal** (the trading-themed terminal, default landing), plus the **Activity** surface.

- **LFA focus game (the core game):** Open the **LFA** tab → tap **"Play to continue streak"** to enter the LFA play view. The **Activity** surface also exposes the LFA "Core" controls (the 3 tap buttons) directly.
- **Store / Paywall (IAP):** Tap the **Gold-count** in the top navigator, or the **Purchase** button in the side navigator, or the **Premium CTA** on the Terminal tab → opens `PurchaseScreen` (tabs: Subscriptions / Gold / Packs).
- **Account deletion (in-app):** **Profile → Account Info → "Sign out / Delete account" → Delete Account**, then confirm in the sheet and **re-authenticate** (password, or OAuth re-auth). This performs a **full data cascade deletion** (`deleteAuthUser`). Account deletion is also referenced in the Privacy Policy (Section 5).

---

## 7. Sign-in paths + demo account

Sign in is via **email + password** on the **Sign in** screen (`AuthOptions → "Sign in"`). (Google OAuth and Sign in with Apple also exist, but the reviewer should use the provided email/password demo account.)

**Guest sign-in (live in this build):** `AuthOptions` also offers a guest path. It uses **Firebase Anonymous Auth** plus a backend call (`POST /users/guest`) to create a playable guest account — no email required. The guest path enforces its **own 17+ age gate** (`GuestEntryView.swift`, the same shared `AgeGateField` component as sign-up), and the backend enforces the same threshold again server-side. A guest can later attach an email + password to keep their progress (`LinkAccountSheet.swift`). Guests **cannot place player-marketplace orders** (server-enforced). The guest path is available for a quick look, but we still recommend the **demo account below** for full access (inventory, subscription, all forge tiers).

**Enter these in App Store Connect → App Review Information → Sign-In Information:**

```
Username (email): appreview@cryptohighway.app
Password:         (provisioned out-of-band — see note)
```

> **PROVISIONED 2026-08-13.** The account exists on production and sign-in was
> verified end-to-end (Firebase `signInWithPassword` → 200, uid
> `BvUXxybZPrMuLGRLJ7ugzE4A5x72`, `emailVerified: true`).
>
> **The password is deliberately NOT written into this repository.** A live
> credential in version control outlives its usefulness and cannot be
> un-published from history. It was printed once by the provisioning script
> and belongs directly in the App Store Connect field.
> Lost it? Regenerate in one command — the account, its subscription and its
> inventory are untouched:
> ```
> ALLOW_WRITE=1 npx tsx scripts/provision-reviewer-account.ts --reset-password
> ```
> *(CryptoHighwayServer repo; prints a fresh password, idempotent otherwise.)*

The demo account is pre-loaded so the reviewer can immediately exercise gameplay, full inventory, every Quantum Forge tier, and an active subscription. It is provisioned by the backend script **`reviewer:setup`**:

**Provisioning (already done — recorded here so it can be repeated):**

The old recipe needed three manual steps (sign up in the app → find the
Firebase UID → run `reviewer:setup`). That is now two commands, both
idempotent:

```
# 1. Firebase Auth user + backend User + MemoryCore + role
ALLOW_WRITE=1 npx tsx scripts/provision-reviewer-account.ts

# 2. Demo inventory (prints the summary below)
npx tsx src/scripts/reviewer-setup.ts <FIREBASE_UID>
```

> ⚠ On the production box run these as **pre-bundled** files, never through
> `ts-node` — compiling on the server is forbidden (911 MB box, prior OOM
> lockup). Bundle on the Mac with `esbuild` and place the output under
> `dist/` so the logger's `__dirname/../../logs` path resolves inside the
> project; run from the repo root and it will write to `/home/logs` and fail.

**What the demo account actually holds (verified on production, 2026-08-13):**

| | |
|---|---|
| Subscription | **Basic Monthly — ACTIVE** (EARLY_ADOPTER) |
| P1X | 100,000,000,003,000 (ACTIVITY pool) — enough for every forge tier incl. Primal Ancient |
| Gold | 100,000 |
| Scrolls | 1,000 Boost · 1,000 Copy |
| Equipment | 38 items × Standard / Paragon / Ancient × 10 |
| Total rows | 117 `UserItem` |

This is demo-only scaffolding. P1X is gameplay-only in production
(§19.7 Apple compliance); these balances are testing support, not a grant
path that exists for real players.

**Suggested reviewer flow:** log in → **Activity** tab (combo counter + full inventory) → **LFA** tab → play → open `PurchaseScreen` (side menu → **Store**; note that tapping the **Gold count** in the top navigator now opens the two-currency primer first — reading a balance no longer jumps straight to checkout — and that sheet has a **Get Gold** button) → **Gold** tab → sandbox-purchase a **Gold consumable** → the **Gold balance updates immediately**. (The **Subscriptions** tab already shows **ACTIVE** because the demo account was pre-provisioned — see Section 7 step 3.)

---

## 8. Player marketplace (in-game, virtual-only) — ENABLED

The in-game **player marketplace ("Silkroad" / Merchant Zone) is ENABLED in this build**. It only ever moves **virtual items and virtual Gold between accounts inside the game** — there is **no real-money or real-asset transfer** of any kind, and nothing bought or sold there can leave the app. At launch the market is stocked by an in-game **vendor account (`caravan_trader`)** listing items across the trading pairs (the vendor never sells Gold), and **player listings are also live**. **Guest accounts cannot place marketplace orders** (server-enforced; a guest must first link a full email + password account).

---

## 9. Quick compliance recap for the reviewer

- Simulated, themed **game** — not a real exchange, not a real-money app.
- **No** real money, real crypto, deposits, withdrawals, or cash-out. Virtual currency only.
- Live BTC/ETH/SOL prices via public Binance API are **cosmetic context** only.
- IAPs and subscriptions grant **virtual in-game benefits only**; P1X is never sold.
- **17+** age gate enforced in-app on **both** sign-up and guest entry (date-of-birth check, ≥ 17 required; shared `AgeGateField`, plus server-side check on the guest path).
- Mandatory **non-dismissible** first-launch disclaimer (EN/TR).
- **In-app account deletion** with full cascade.
- Encryption: standard HTTPS/TLS only — **exempt** (`ITSAppUsesNonExemptEncryption = NO`).

**Hosted legal URLs (no login required):**
- Privacy Policy: `https://api.cryptohighway.app/privacy` (Turkish: `?lang=tr`)
- Terms of Use: `https://api.cryptohighway.app/terms` (Turkish: `?lang=tr`)

*(Served by the backend `legal.route.ts`, no auth token required; both verified live, HTTP 200. Note: the bare `cryptohighway.app/privacy` variant is NOT served — always use the `api.` URLs above.)*

**Support / contact:** support@cryptohighway.app
