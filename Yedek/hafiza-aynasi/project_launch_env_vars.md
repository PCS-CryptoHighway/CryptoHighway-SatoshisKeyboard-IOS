---
name: Launch Öncesi Env Vars
description: Production'a gitmeden önce set edilmesi gereken env değişkenleri — checklist.
type: project
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Launch öncesi `.env` (production) içinde tanımlı olması GEREKLİ env değişkenleri.

## Apple (StoreKit + Webhooks)

| Env | Kaynak | Not |
|---|---|---|
| `APPLE_ISSUER_ID` | App Store Connect → Users and Access → Keys → Issuer ID | JWT signing için |
| `APPLE_KEY_ID` | App Store Connect → Keys | AuthKey_XXXX.p8 dosyasıyla eşleşir |
| `APPLE_IAP` | `sandbox` veya `production` | Environment toggle |
| `APPLE_APP_ID` | **YENİ — 2026-04-23 eklendi** App Store Connect → My Apps → General Information → Apple ID (numeric) | JWS notification doğrulamasında production'da bundle check için gerekli. Sandbox'ta opsiyonel. |
| `LFA_ONLY_LAUNCH` | **YENİ — 2026-04-23 eklendi** `true` veya unset | `true` ise trading endpoint'leri (marketplace/deployment/activeMission/favorites/pcs/pnl/v3-exchange) mount edilmez. Launch için TRUE set edilmeli; sonraki fazda FALSE. |

`AuthKey_${APPLE_KEY_ID}.p8` dosyası `secrets/` klasöründe olmalı (gitignore'lu).

Apple Root CA sertifikaları `secrets/apple-root-ca/`:
- `AppleRootCA-G3.cer` — StoreKit 2 ECC root (ana)
- `AppleRootCA-G2.cer` — backward compat RSA root

## Firebase

| Env | Not |
|---|---|
| `FIREBASE_API_KEY` | Auth için |
| Firebase Admin SDK | `secrets/firebase-admin-key.json` (var) |

## SMTP (email)

| Env | Not |
|---|---|
| `SMTP_HOST`, `SMTP_USER`, `SMTP_PASS` | Launch öncesi production email'e geçirilmeli (şu an SMTP_USER uzayzihin@gmail.com) |

## Database

| Env | Not |
|---|---|
| `DATABASE_URL` | Production RDS PostgreSQL connection string, Secrets Manager'a taşınmalı |
| `REDIS_URL` | ElastiCache endpoint |

## Neden memory:

Bu liste `.env.example` dosyası YOK iken tek source-of-truth. Asistan veya kullanıcı "bu env nereden geliyor" diye baktığında buraya bakmalı. Yeni env eklendiğinde buraya ekle.

## How to apply:
- Yeni env okunuyor mu diye kod eklerken: bu dosyaya ekle.
- Launch checklist'inde: tüm env'ler production değerleriyle set edildi mi doğrula.
- Secrets Manager migration zamanı geldiğinde: bu liste referans.
