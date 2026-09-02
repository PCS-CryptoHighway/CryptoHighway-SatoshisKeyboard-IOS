# CLAUDE.md — CryptoHighwayIOS proje katmanı (CANLI iOS hattı)

> ## 🔴 OTURUMA BAŞLARKEN — SIRAYLA, İŞE BAŞLAMADAN ÖNCE
> 1. **`DURUM.md`** — nerede kaldık, sıradaki adım ne (imleç `~/.claude/plans/PLAN.md`nin aynasıdır)
> 2. **`THE_NEW_READER.md`** — bu ustayla nasıl çalışılır, kararların içyüzü
> 3. **`HUKUM-DEFTERI.md`** — YASAKLAR ve DOKUNULMAZLAR; yeni tura girmeden okunur
>
> Üçü okunmadan iş başlamaz. Sohbet RAM'dir ve silinir; bu dosyalar diskte kalır.
> Motor 2026-09-03'te kuruldu (Reader hükmü: *"tabiki burası"* — canlı iOS'un
> motorunu `kusak-0` sunucu oturumu kurar ve taşır).

---

## Bu proje ne

CryptoHighway'in **oyunun kendisi** — iOS istemcisi (SwiftUI, 560 dosya, ~299 view).
Kripto-ticaret TEMALI arcade: canlı BTC/ETH/SOL fiyatı akar, her işlem **%100 simülasyon**,
para **sanal**. Kalbi **LFA** (Laser Focus Again): odak ve sabır oyunu. Tez:
**LFA(ItemTerminal(CryptoMarket))** — odak kazanılır, ekonomide test edilir, bedeli
hissedilir. *"It is going to hurt more."* Bu depo oyuncunun gördüğü, dokunduğu her pikseli
taşır; sunucu (`CryptoH1/CryptoHighwayServer`) ekonomiyi ve kimliği.

## Üç worktree, tek depo

| Klasör | Dal | Kim | Motor |
|---|---|---|---|
| **`CryptoHighwayIOS`** (burası) | `feat/simulated-framing-compliance` | canlı hat — `kusak-0` sunucu oturumu | bu dosyalar |
| `CryptoHighwayIOS-gorsel` | `feat/gorsel-deneyim` | görsel stüdyo (Yönetmen: Reader) | kendi motoru VAR |
| `CryptoHighwayIOS-anatomi` | `feat/ev-ekrani` | anatomi ajanı | motor YOK (F0.8'in ikinci yarısı) |

Üçü `e35f1711` (build 272) tabanından çatallandı; ayrışma **dal** başına ölçülür.
Başka worktree'nin dosyasına yazılmaz; canlıya iniş F7.18 / F24.11 kararıdır.

## Kuzey yıldızı — MONEY IN (sıralama ölçütü, hedef değil)

`Gelir = Kurulum × Aktivasyon% × Ödeyen% × ARPPU × Tekrar` — ilk terim ≈ 0; onu açan
tek kapı App Store incelemesi (**build 272 IN_REVIEW'da KALIR** — Reader mührü).
Asıl amaç **Gerçek Zihin Eğitimi**: önce odak/sabır/mücadele, sonra ticaret.
Ağırlık merdiveni: 1 sessiz kayıp > 2 iddia doğruluğu > 3 paraya yakınlık > 4 bağ > 5 alet > 6 cila.

## Güvenlik çiti — bu depoda dokunulmayanlar

- **LFA mekaniği DONUK** (combo/drop/tier/sıralama/quantum/pasif). Tap zone'a **yeni gesture ASLA** — iki revert geçmişi.
- **`LFACard` toplam-pop KORUNUR** (Reader kararı; denetim "bug" derse REJECTED-by-design).
- **`MainTabView` köküne senkron reaktif kaynak YOK**; `overlayPreferenceValue`+`Anchor` kökte YASAK (cihaz donması kök nedeni).
- **Tören üç yasası:** `omegatsuResult` gating · `repeatForever` ⇒ `onDisappear` · ekran başına tek `.ceremony`.
- **Para etiği:** P1X satılmaz · loot box yok · Forge %100 · sahte kıtlık yok · skor satın alınamaz.
- **Her metin EN+TR lock-step**, `nokta.anahtar`; [K] adlar çevrilmez (`Streak · LFA · Gold · P1X · Forge …`).
- **`main`e push YOK · force-push YOK.** Dal: `feat/simulated-framing-compliance`.
- **Submission YOK:** `scripts/testflight.sh` **düz build**; inceleme kuyruğuna dokunulmaz.
- Build **daima Mac'te**; cihaza `bash scripts/device-deploy.sh` (iPhone Air, uyanık + kilit açık).

## Bitiş tanımı (her kalem)

kod + nöbet (`bash tools/nobetler.sh` kırmızı yok · `strings_doctor --strict` 0) +
`BUILD SUCCEEDED` + **cihaz karesi** (`karne/…png`) + *"telefona attım, bak"* ⏸ →
Reader **"ilerle"** → TestFlight düz build → `00-INDEKS.md` satırı (durum + kanıt) →
`DURUM.md` imleç aynı turda → commit + push (`rev-list --count` ile ÖLÇ — bu depo
feature dalında; `push origin main` sessiz no-op'tur).

## Roller

| Kim | Ne yapar |
|---|---|
| **The Reader** | Ürün kararları · Apple hesabı · "ilerle" kapısı · veto |
| **Claude** | Ölçüm · kod · nöbet · mutasyon · kare · SKILL/ÖLÇÜM yetkisindeki kararlar |

Yetki testi (Reader'a giden 4. yol yok): Apple eli mi → READER-EL · ekonomi/prod → ÖLÇÜM ·
copy/ton/eşik/kadraj → SKILL (veto Reader'ın).

## ÖNCE DEFTER, SONRA EKRAN

Her önemli anlayış/karar/cevap **önce dosyaya tam** (anlayış → THE_NEW_READER · hüküm →
HUKUM-DEFTERI · durum → DURUM · cevap → CEVAPLAR), ekrana özet.

*Kullanıcı kimliği, iletişim sözleşmesi ve MONEY-IN protokolü `~/.claude/CLAUDE.md`'de
(global) — otomatik yüklenir. Bu dosya yalnız PROJE katmanıdır.*
