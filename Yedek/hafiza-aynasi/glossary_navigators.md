---
name: Navigator Glossary
description: Top-Navigator (7 eleman), Side-Navigator (4 kategori), Main-Navigator (3 tab) kesinleşmiş yapısı ve her elemanın ne olduğu
type: project
originSessionId: 8c58c243-1f71-454c-8a6f-8b352a2cb4bb
---
## Top-Navigator (her ekranda, soldan sağa)

| # | Eleman | Gösterir | Tıklayınca |
|---|--------|----------|------------|
| 1 | Profile-Icon | Seçili profil ikonu | Side-Navigator açar |
| 2 | Gold-Count | Available gold (GOLD item quantity) | Purchase-Screen (gold sekmesi) |
| 3 | $-Count | Available $ (p1xBalance) | Core-Strategy-Screen |
| 4 | Online-Count | Online oyuncu sayısı (WebSocket presence) | LeaderBoard-Screen |
| 5 | Streak(DailyQuest) | Minimalist çember grafik (streak progress) | Streak-Terminal-Screen |
| 6 | History | Geçmiş ikonu | History-Screen |
| 7 | uPNL | Canlı unrealized PNL (WebSocket pcs) | Terminal-CryptoMarket-Screen |

**Why:** Kullanıcı "Top-Navigator'deki X" dediğinde doğru elemanı bulmak için.
**How to apply:** "Top-Navigator'deki Gold-Count" = HeaderView.swift'teki Gold-Count indicator.

## Side-Navigator (sol çekmece, yukarıdan aşağıya)

- Profile button → Profile-Screen
- **Account-Management:** History, Inventory, Leaderboards, Notifications, Wallet
- **Try-Train:** LFA, Streak, Crypto
- **Trade-Forge:** Item-Terminal, Quantum-Forge
- **Fun-Games:** Merge-Fall, Mine-Rift, Fight-Arena
- Alt sol: Purchase | Alt sağ: Settings

## Main-Navigator (alt tab bar)

| Tab | Tek tıklama | Zaten orada + yukarıda / Çift tık |
|-----|-------------|-----------------------------------|
| Activity | Activity-Screen | LFA-Screen |
| Terminal | Terminal-Screen (Store\|Item\|Streak) | Streak-Terminal-Screen |
| Pro | CryptoMarket-Screen | CryptoMarket-Screen |

**Terminal iç tab'ları:** Store (eski Caravan), Item (numpad'li terminal), Streak (eski Signal)

## iOS Kritik Dosyalar
- Top-Navigator: `CryptoHighwayIOS/CryptoHighway/NewComponents/Activity/HeaderView.swift`
- Side-Navigator: `CryptoHighwayIOS/CryptoHighway/Components/MainTab/SideMenuView.swift`
- Main-Navigator: `CryptoHighwayIOS/CryptoHighway/View/MainTabView.swift`
- Router: `CryptoHighwayIOS/CryptoHighway/Routing/MainFlowRouter.swift`
- Terminal Tabs: `CryptoHighwayIOS/CryptoHighway/NewComponents/Terminal/TerminalTabs.swift`
