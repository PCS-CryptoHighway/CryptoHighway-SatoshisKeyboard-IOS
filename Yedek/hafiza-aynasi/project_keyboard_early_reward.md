---
name: keyboard-early-reward-feature
description: "İlk 10k reward → Keyboard (auto-equip) + FIRE/REFINE_MASTER; crypto trade keyboard gerektiriyor (403 KEYBOARD_REQUIRED); signup-kritik, TEST-FIRST"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
---

**BUG/INSIGHT (2026-07-05):** Crypto trade (Terminal) açmak, crypto slot'ta takılı **KEYBOARD** item gerektiriyor. `src/features/leverage/deployment/deployment.service.ts` → `resolveKeyboardMultiplier`: klavye yoksa **403 KEYBOARD_REQUIRED**; keyboard enhancement level = kaldıraç (level 0 = 1x, level 1 = 2x...). Taze hesapta klavye yok → trade açılamaz → kullanıcının bulduğu **"Select Pair'e basınca bir şey olmuyor"** bug'ının kaynağı bu. Demo hesap intentionalreader reviewer:setup ile ekipman aldığı için çalışır. (Not: 26 ACTIVE TechNetwork pair'i ITEM/GOLD marketplace pair'i — crypto BTC/ETH/SOL trade'i leverage/deployment sistemi, ayrı.)

**KULLANICI KARARI (2026-07-05):** İlk 10.000 kullanıcı early-adopter reward'u değişecek:
- `EARLY_USER_REWARD_ITEMS` (`src/features/reward/early-user-reward.service.ts:36`): `['APS_MASTER','OMEGATSU_MASTER','FIRE_MASTER']` → **`['FIRE_MASTER','KEYBOARD','REFINE_MASTER']`** (APS/OMEGATSU ÇIKAR; daha önce grant edilmiş kullanıcılarda kalır, yeni user almaz). Kullanıcı "Değiştir" seçti.
- **Keyboard AUTO-EQUIPPED başlasın** (crypto slot, level 0 = 1x) → ilk 10k direkt 1x trade açabilsin.

**iOS UX (part B):** Terminal'de klavye takılı DEĞİLSE → "önce klavyeyi tak" bilgi mesajı → giyme ekranına link → coachmark tutorial (klavye nasıl takılır) → profesyonel onboarding.

**IMPLEMENTASYON NOTLARI (backend):**
- Grant: `addUserItemByCode(tx, userId, code, 1)` (`user.item.service.ts:575`) → envantere level 0 ekler, EQUIP ETMEZ.
- Equip fn: `equipUserItem(userId, userItemId, gameSlug, slot)` (`user.item.service.ts:686`) — slot 1-3 geçerli (slot 0 yok), gameSlug='crypto'. AMA kendi prisma'sını kullanır (tx değil) → reward tx'i içinde ÇAĞIRMA; direkt `tx.userItemEquipment.create({ data: { userId, userItemId: <keyboard userItem id>, gameSlug:'crypto', slot:1 } })` kullan. Keyboard userItemId'yi addUserItemByCode dönüşünden VEYA tx query ile al. `UserItemEquipment @@unique([userId,gameSlug,slot])` — yeni user'da crypto slot boş, çakışma yok.
- ⚠️ **SIGNUP-KRİTİK:** `tryGrantEarlyUserReward` HER yeni kayıtta çalışır → buradaki tx/constraint hatası signup'ı bozabilir. **PROD'A ATMADAN ÖNCE local'de 31-test suite (Jest) ile TEST ET.** (Kullanıcı Option A seçti: Full Disk Access restore + test-first.)
- Test DB engeli: `.env.test` `dev` user'ı prod'da yok değil — LOCAL PG'de `dev` rolü YOK (P1010) + Prisma AI-guard `migrate reset`'i AI onayı ister. Test için: ya `dev` rolünü (NON-superuser, owner) oluştur, ya da .env.test DATABASE_URL'ini geçici `ustareader@localhost`'a çevir (patch+restore); + `migrate reset` için PRISMA_USER_CONSENT_FOR_DANGEROUS_AI_ACTION=<kullanıcının açık onay mesajı> gerekir (local test DB, prod DEĞİL — güvenli, ama kullanıcı onayı şart).

**✅ UYGULANDI (2026-07-05/06, plan onaylı):**
- **Backend (commit 5a06963, push'lu):** items=[FIRE_MASTER,KEYBOARD,REFINE_MASTER] + keyboard auto-equip aynı tx'te `tx.userItemEquipment.upsert(userItemId_gameSlug)` crypto/slot1. **Test 2/2 PASS** (`tests/reward/early-user-reward.test.ts` — grant+auto-equip+idempotency; .env.test patch/restore yöntemi, TRUNCATE-based light reset, migrate reset GEREKMEDİ). tsc temiz. TUTARLILIK KANITI: /v3/badges getBadgeSlot AYNI UserItemEquipment tablosunu okur (SLOT_GAME_MAP 3='crypto') → iOS isKeyboardEquipped/leverage otomatik doğru akar. Deploy başlatıldı (doğrulama bekliyor).
- **iOS (commit 957c00c + 40b3e43=build72, push'lu, 5 dosya parse OK):** (B) LongShortSheet: keyboardMissing computed (badgeSlots dolu+klavye yok), keyboardRequiredCard (brandCyan, Equip Keyboard CTA→goToEquipScreen: dismiss+0.3s+router.pushCryptoEquipment), trade butonu disable, 403 alert'i .keyboardRequired dalında "Equip Keyboard" butonlu; @EnvironmentObject router eklendi (CryptoView+Market environment'ında var). CoachmarkEngine: .cryptoEquip case (equip.slots+equip.hero, EN+TR tr dict). CryptoEquipmentView: 2 anchor + startIfNeeded(.cryptoEquip) + @EnvironmentObject coachmark. (C) NewTerminalView: 5×.sheet ayrı .background(EmptyView().sheet) düğümlerine ayrıldı; getPairs errorMessage→showInAppToast (pairs boşken); Select Pair tap self-heal refetch. SelectPairSheet: boş/hata durumunda Try Again butonu. KEŞİF NOTU: Terminal tab (NewTerminalView)=marketplace klavye GEREKTİRMEZ; Pro tab (CryptoView→LongShortSheet createOrder)=403 KEYBOARD_REQUIRED burada; kullanıcının Select Pair bug'ı klavyeden bağımsız UI/fetch sorunuydu.

**✅ DEPLOY CANLI (2026-07-06 03:18):** OLAY: ilk deploy SSH kopması sırasında sunucu OOM-kilitlendi (ping/SSH/HTTPS tamamen yanıtsız; dist silinmiş+build yarım) → kullanıcı AWS reboot yaptı (IP 56.228.79.197, AWS) → reboot sonrası: 2GB swap ZATEN kuruluymuş (yine de kilitlenmişti; reboot şart oldu) → nohup sunucu-tarafı build (~7dk) → pm2 online → health 200. DOĞRULANDI: HEAD=5a06963, dist'te KEYBOARD reward kodu derli, health JSON tam ok. DERS: bu makinede build sırasında SSH koparsa nohup kullan; build HER ZAMAN nohup ile başlatılmalı (`nohup bash -c "npm run build && pm2 restart ecosystem.config.js" > /tmp/deploy.log 2>&1 &`), pm2 restart localhost curl'ü yanıltıcı (iç port 3000 değil — public health'e bak).

**KALAN:** (1) kullanıcı iOS repo'da `git pull` (957c00c+40b3e43) → **1.2 (72)** archive+upload; (2) TestFlight uçtan uca test: YENİ hesap→klavye TAKILI gelir→Pro'da 1x Attack/Reinforce (ben prod log izlerim); Terminal Select Pair→sheet+26 pair; klavyesiz hesapta (UZ) fallback kartı+Equip Keyboard+coachmark; (3) sonra ASC submission (version 1.1→1.2+build 72 bağla+metadata+demo creds intentionalreader+yaş17+/App Privacy).
