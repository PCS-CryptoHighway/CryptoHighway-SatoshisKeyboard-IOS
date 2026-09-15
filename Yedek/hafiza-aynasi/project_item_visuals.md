---
name: item-g-rselleri-pixel-art-i-kon-seti
description: "Item ikonları için minimalist pixel-art SVG seti (11 item) + ItemIcon view + ASCII→SVG jeneratör. Item görselleri prod'da Firebase items/'ta (imageUrl); seed stok flaticon."
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
---

Kullanıcı: "tüm item'lara Fire Master gibi tutarlı görsel." Stil kararı: **minimalist pixel-art** (gradient değil).

## Item görseli mekanizması (KANIT)
- iOS item ikonları **remote `imageUrl` (KFImage)** ile render edilir. Backend seed/script'leri **stok** (flaticon/placehold). **Prod DB `Item.imageUrl` → Firebase Storage `items/`** klasörü (avatarlarla aynı bucket `cyriptohighway.firebasestorage.app`; kanıt `items/dollar.png` trade.pair/market.trade service'lerinde hardcoded). Kod dışı prod-data → seed'e bakınca stok görünür.
- Chip/bodies asset'leri (Figma export `pattern0_3386_*` embedded PNG, initial commit) gerçek item ikonu DEĞİL — placeholder/demo.

## KISIT: Claude Code raster ÜRETEMEZ
Foto-AI raster (Fire Master gibi) görsel-AI/Claude uygulaması işidir; bende araç yok + ortamda SVG→PNG rasterizer yok (rsvg/cairo/sharp). **Çözüm: elle yazılmış vektör SVG pixel-art** (app SVG'yi natif render eder), **yerel asset** olarak.

## Yapılan (iOS branch `feat/simulated-framing-compliance`, push'suz)
- **11 pixel-art SVG ikon** `Assets.xcassets/Images/items/item-<x>.imageset` (16×16 grid, `shape-rendering=crispEdges`, sınırlı palet, koyu rounded kart + accent glow + border): fire/aps/omegatsu/ultimate(taç)/atack(kılıç)/refine(örs)/keyboard/prism/gold(sikke)/boost-scroll/copy-scroll. `preserves-vector-representation`.
- **Jeneratör:** `$CLAUDE_JOB_DIR/tmp/gen_icons.py` (ASCII grid → SVG; her imageset'e svg+Contents.json yazar). Yeni/değişiklik için bunu düzenle + `python3 gen_icons.py <Assets/.../items>`. **qlmanage -t** ile PNG render edip gözle doğrula (`qlmanage -t -s 384 -o <out> <svg>`).
- **`ItemIcon(itemCode:imageUrl:size:contentMode:)`** (`Components/Common/ItemIcon.swift`): bilinen itemCode → `localAsset` switch (11 kod) → yerel SVG; bilinmeyen+URL → **ZStack(item-default ARKADA + KFImage üstte)** (spinner YOK — eski ProgressView placeholder sonsuz dönüyordu, `db299e9` fix); URL yok → `item-default` (jenerik pixel sandık, boş görünmez). `contentMode: SwiftUI.ContentMode` (Kingfisher ContentMode ile ambiguous'tu, `454893e`). `ItemIcon.localAsset(for:)` static.
- **Bağlandığı yerler:** Forge (target+itemRow+sacrifice), LFAItemEquipSection (grid+picker), CryptoMarketEquipSection (grid+picker), CryptoEquipmentView (grid+picker), InventoryPageItem (+itemCode param, callers Inventory/CreateStoreItem), Wallet item satırı.
- **Bağlanmadı (gerekçe):** Silkroad marketplace (StoreItem modelinde **itemCode YOK** → map edilemez, imageUrl fallback) + Terminal pair kartları (USD pair/imageUrl). itemCode taşımıyorlar.

## Commit'ler: `52e7e46` (Faz1 3 ikon+ItemIcon+Forge) · `9e88d7a` (pixel stil) · `8afcdb8` (8 ikon+mapping) · `ec492de` (equip+inventory wiring) · `e9af1b9` (Wallet).
## Beklenti: vektör pixel-art (tutarlı/temiz), foto-AI raster değil. Raster istenirse → görsel-AI üret + Firebase `items/` upload + DB imageUrl (avatar.service pattern'i; rasterizer kurulmalı).
## Doğrulama: swiftc-parse temiz; full build = user Cmd+B. Equip/Inventory/Forge/Wallet'ta master item'lar pixel ikonla; bilinmeyen → imageUrl bozulmadan.

**TEK KAYNAK KURALI (2026-07-17, kök çözüm — commit 33edfdb):** Item görseli iOS'ta SADECE `ItemIcon(itemCode:imageUrl:size:)` ile çizilir (avatar/coin logoları hariç). Kök neden: ~15 yüzey 3 farklı mekanizmayla (KFImage/AsyncImage/CustomAsyncImage/SF-simge) elle çiziyordu → tek yerdeki düzeltme diğerlerine yayılmıyordu. Dönüştürülen tam liste: SelectPairSheet, TerminalMerchants/Cash/ValueCard, ItemView, OpenMerchant, BuyItemModal, ItemDetailView, InventoryItem, QuantumForge kurban, LFAOmegatsuResultHost drop kartı, ItemDropPopup (itemCode paramı eklendi — Omegatsu 2. popup), PriceSheet (base/quoteItemCode paramları), HistoryCard/Detail, TradeItem, ShowcaseManagement, Wallet satırı. YENİ YÜZEY EKLERKEN: ham KFImage/AsyncImage ile item çizme — ItemIcon kullan; kod alanı yoksa nil geç (item-default çıkar). Pair/store/drop payload'ları itemCode taşır (backend 427e380+).
