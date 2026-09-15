---
name: misafir-giris-progress
description: "Misafir Giriş S1-S10 demir sırası — S1-S4 backend prod'da karanlık; S5-S8 iOS sırada"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-08T16:06:28.860Z
---

Kaynak spec: `CryptoHighwayIOS/Doctrine/MISAFIR_GIRIS_TASARIM.md` (her adım buna karşı doğrulanır).

**LANDED (prod'da karanlık, 2026-08-08):**
- S1 şema: email nullable + isGuest + linkedAt + identityNamedAt (backfill=createdAt) + renameCount; migration prod'da uygulandı.
- S2 kapılar: `assertLinkedAccount` (403 ACCOUNT_LINK_REQUIRED) satın alma/abonelik/claim yollarında; `getExcludedRewardUserIds` (bot ∪ guest) üç dağıtım noktasında. Misafir yokken tam no-op — canlı doğrulandı.
- S3 yaratılış+bağlama (9714b77): POST /users/guest (sunucu kod adı, `guest-codename.ts`) + POST /users/me/link (atomik updateMany count===1, `handleGuestLinked` kontenjan yollarını ancak bağlanınca açar). `assertAdult` tek yaş eşiği. GUEST_ENABLED kapalı.
- S4 isim töreni (8b8090d): GET/POST /users/me/identity-claim; ilk isim tanıkla bedava (ALL_TIME LfaLeaderboard = OMEGATSU ya da MANUEL kapanış = POSITION; likidasyon sayılmaz), sonrakiler Gold merdiveni 100→250→500→1000 (`RENAME_COST_LADDER`, açılış öncesi ayarlanabilir); renameCount = YALNIZ bedelli değişimde artar; IDENTITY_RENAME audit aynı tx; isProfane devrede (TR liste + ayraç normalizasyonu); bot_ rezerve; uid limiter 10/saat. IDENTITY_CLAIM_ENABLED kapalı.

Not: check-username sıkılaştırma + USERNAME_RULE tekilleştirme S4 kapsamındaydı ama 2026-08-05 kayıt-kilidi fix'inde zaten landed çıktı.

- B1-B5 uyum paketi (8b6f442, PROD CANLI + backfill 12/12): B1 teslim yolu kapıları KALDIRILDI (satın alma kapısı istemcide S7'de kurulacak — `StoreError.accountLinkRequired` hazır), B2 link kanıt şartı (email_verified YA DA pre-verify işareti; 403 EMAIL_PROOF_REQUIRED), B3 `EarlyUserGrantAnchor` (ilişkisiz, sha256, silinmeden sağ çıkar), B4 marketplace emri kapısı + /users/guest IP limiter, B5 kampanya bağlanmayı bekler. 4 mutasyon kanıtlı, 159/159.
- S5 iOS (29de7ca): AgeGateField ekstraksiyonu + GuestSession iskeleti + StoreError case.
- S10 budama aracı (landed; KOŞTURULMADI): `guest-prune.service` (FKLESS_USER_TABLES 22 tablo TEK kaynak; check-user-cascade aynı listeden 'manual' sınıfıyla denetler; yarış korkuluğu deleteMany isGuest:true; Firebase eşleme + LFA Redis ZSET temizliği) + `scripts/prune-guests.ts` (dry-run default; ALLOW_PRUNE=1 + --execute + min 14 gün). 3 mutasyon kanıtlı, 162/162.
- S8 iOS (01c96ba): IdentityClaimCeremonyHost (FounderPeak DNA; B8 — AchievementCTA'ya case YOK, NotificationCenter `.identityClaimCandidate`; iki tanık sinyali: completeDismiss + PnL kutlama sonu) + IdentityClaimSheet (üç-durum canlı filtre, bedel sunucudan, "Bir tane yaptın. Şimdi kendine bir isim ver.") + AccountInfo kalıcı giriş (seal/pencil) + throttled VM. Hak sunucuda; R8 retry 15×2sn. Build exit 0. Flag kapalı → sıfır iz.
- S7 iOS (249dd23) + backend zemini (3eb5568): IAP kapısı StoreKit-öncesi throw (B1) + StoreError LocalizedError + LiveEventDetail alert (R4 kapandı); LinkAccountSheet GÜVENLİ SIRA (OTP+işaret → link → /users/me/link — taslak sıra T0-8d yetim onarımıyla misafir hesabını sildirirdi, tasarımdan bilinçli sapma); link ucu Firebase emailVerified'ı SUNUCUDAN çevirir; AccountInfo "Kaydını bağla" + misafir signOut onayı; B6 silme çıkmazı (anonim reauth sheet yok + bastırma + işaret temizliği). Build exit 0.
- S6 iOS (2489d4c): SessionManager anonim dal + yetim-misafir kurtarması (§3.4, açılış başına 2 deneme, B6 bastırması) + isLinking kilidi + 401-misafir koruması ×2 + AuthOptions üçüncü eylem + GuestEntryView + EN/TR anahtarları. Build exit 0. Sunucu flag'i kapalı → bu build misafir açamaz (App Store'a önce gitmek güvenli).

**KALAN (tek adım):** S9 açılış (GUEST %5→%25→%100, sonra IDENTITY_CLAIM; kill-switch tersi), S10 budama aracı (yalnız yazılır). Küçük kuyruk: yeni uçlara openapi blokları (guest/link/identity-claim).

Test disiplini: her S-adımı mutasyon-kanıtlı; mutasyon kır/geri-al `scripts/mutate.sh` ile (.mutbak kopya — git-checkout-uncommitted ve çok-eşleşen-string-revert sınıfları kapandı). `-t` filtreli koşu yanıltıcı (testler sıra-bağımlı) — TAM paketle koş. Deploy YALNIZ `bash scripts/deploy.sh` (sunucuda): pipefail + koşulsuz prisma generate + rollback'li build — 2026-08-08 prod-diszsiz-kalma kırığının üç sınıfı yapısal kapalı.

İlgili: [[feedback-ilerle-rule]] — her S-adımı ayrı "ilerle" onayıyla.
