---
name: Apple Developer Keys (Production)
description: APN Production Key + Team ID + Bundle ID — Firebase FCM ve App Store Connect operasyonları için referans.
type: reference
originSessionId: cce36ec3-e060-4143-ac57-4a307ccc4444
---
# Apple Developer Keys — Production (2026-06-11)

PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ (Apple Dev hesabı `CB27R6K37R`).

## APN Authentication Key (Production)

Oluşturulma tarihi: 2026-06-11. Key Name: "CryptoHighway APNs Production".

| Alan | Değer |
|---|---|
| **Key ID** | `HFCU9L2KA7` |
| **Team ID** | `CB27R6K37R` |
| **.p8 dosya** | `~/Documents/DECISION/AuthKey_HFCU9L2KA7.p8` (Apple Dev Portal TEK SEFER indirme verir; kullanıcı bu yola kaydetti) |
| **Environment** | Sandbox & Production (combined) |
| **Service** | Apple Push Notifications service (APNs) |

`.p8` dosyası kullanıcının lokalinde (`~/Downloads/` veya `~/Documents/Apple-Keys/`).
**KAYIP DURUMUNDA**: revoke + yeniden create + Firebase'e yeniden yükle + backend `secrets/` klasörüne sync.

## Sign in with Apple Key — bağ koparma (2026-09-06, 18.10)

Apple ile giriş yapan oyuncu hesabını silince Apple'daki bağın da kopması için
(Apple 5.1.1(v) + 2022-06-30 şartı) Firebase'in Apple sağlayıcısında **OAuth code
flow** üçlüsü dolu olmalı. Reader 2026-09-06'da doldurdu; salt-okur ölçümle
doğrulandı (Identity Toolkit admin v2 GET; **gizli değer basılmaz**):

| Alan | Değer |
|---|---|
| **SIWA Key ID** | `BB3X2K5LMS` |
| **Team ID** | `CB27R6K37R` |
| **Firebase `clientId`** | `com.pcs.cryptohighway` (= bundle id) |
| **Firebase projesi** | `cyriptohighway` ⚠ "cryptohighway" DEĞİL — yazım hatası sanılıp düzeltilmeye çalışılmasın |

⚠ **"Services ID boş kalabilir" YANLIŞTIR.** OAuth code flow bölümü doldurulunca
Firebase formu Services ID kutusunu ZORUNLU kılar (*"A services ID is required
when OAuth code flow is set"*). Native-only projede oraya **bundle id** yazılır ve
kabul edilir (2026-09-06'da ölçüldü) — Apple portalında ayrı Services ID üretmek
gerekmez. Bu satır `READER_RUNBOOK.md` §5'te düzeltilmiş hâliyle duruyor.

🔁 **BEKLEYEN: anahtar tazeleme.** `BB3X2K5LMS`in .p8 içeriği bir ekran
görüntüsüyle dışarı çıktı (değeri hiçbir deftere yazılmadı). Yenisi üretilip
Firebase'de değiştirilecek ve eskisi revoke edilecek; sonra bu tablodaki Key ID
bayat olur. **Reader'dan .p8 içeriği hiçbir koşulda istenmez.**

## Backend kullanımı (ileride)

Backend Apple Store Server Notifications V2 için ayrı bir key tutuyor (`APPLE_KEY_ID` env, `secrets/AuthKey_${APPLE_KEY_ID}.p8`). Bu APN key (push) farklı, karıştırılmamalı:
- APN key (push notification) → Firebase FCM'e yüklenir.
- ASC API key (StoreKit JWS) → backend `.env`'e + `secrets/`'e yüklenir.

## Firebase FCM upload (2026-06-11)

Yüklendi: Firebase Console → Project settings → Cloud Messaging → Apple app configuration → APNs Authentication Key.

## How to apply

- Push notification debug'larında Key ID/Team ID burada.
- Üç ayrı Apple anahtarı var, karıştırma: **APN** (push) · **ASC API** (StoreKit/mağaza) · **Sign in with Apple** (hesap silmede bağ koparma).
- Memory'i her şey üzerinde TEK referans tut; user'a sorma, buradan oku.
- Apple Dev Portal'daki key listesi: https://developer.apple.com/account/resources/authkeys/list
