# DURUM.md — save point (canlı iOS · son güncelleme: 2026-09-03)

> **Yeni oturum buradan devam eder.** Bu dosyayı oku, `AKTİF GÖREV`in altındaki
> `SONRAKİ ADIM`ı al ve yürüt — soru sorma, plan yapma, başla. Adım bitince bu
> dosyayı **aynı turda** güncelle: iş `TAMAMLANANLAR`a taşınır, yeni `SONRAKİ ADIM`
> yazılır; `~/.claude/plans/fazlar/00-INDEKS.md`de alt-fazın `durum` + `kanıt`
> sütunu yazılır; `python3 tools/plan/damgala.py` (sunucu deposu) damgayı tazeler.
> Çalışma dizini: `~/Documents/CryptoHighwayIOS`, dal `feat/simulated-framing-compliance`.
>
> ⚠ **Tek imleç `~/.claude/plans/PLAN.md`de** (`⟶ İLERLE` satırı). Bu dosya onun
> iOS aynasıdır — ikisi ayrışırsa PLAN.md kazanır.

---

## AKTİF GÖREV — İLK DALGA ① F25 · GERÇEK REKABET (iOS yarısı)

Reader'ın cümlesi: *"leaderboards çalışmıyor, insanlar gerçek rekabet haline giremiyor,
saliselik güncellenmesi ve gerçekten çalışması gerekiyor, üstelik ödülleri de gelmiyor,
ne ödül alacaklarını bile bilmiyorlar … görsel deneyim çok kusurlu"*

### SONRAKİ ADIM

**F25.1 / 25.3 / 25.5 — CİHAZ KARESİ.** Kod 31 Ağu'da indi (`eedee120` WS aboneliği +
Timer söküldü · `541718aa` ödül önizlemesi + tahta), **kare YOK**:
1. `bash scripts/device-deploy.sh` → LeaderBoard ekranı: (a) sıralamanın tap'la kımıldadığı
   kısa kayıt/kare, (b) ödül şeridi görünür, (c) hangi tahtaların ekranda olduğu
   (`LBModule` 10 hat taşıyor, ödül konfigü 5 tahtada — kaç tanesi çiziliyor?)
2. Kareler `karne/f25/` altına → `00-INDEKS.md` 25.1/25.3/25.5 satırları `İNMİŞ(kare)` ya da
   `AÇIK(<ne eksik>)` → damga.
3. *"Telefona attım, bak"* ⏸ → Reader **"ilerle"** → `bash scripts/testflight.sh` (düz build).

Sunucu yarısı (F25.2 ödül teslimi prod sayımı) `kusak-0` oturumunda, PLAN.md imlecinde.

## GÖREV LİSTESİ — iOS'a düşen alt-fazlar (PLAN.md İLK DALGA sırası)

| # | Alt-faz | Ne | Ağırlık |
|---|---|---|---|
| 1 | 25.1 · 25.3 · 25.5 | cihaz kareleri (yukarıda) | 1 |
| 2 | 25.6 → 25.9 | ÜSTÜNDEKİ İNSAN (fark tık cinsinden, tapınca kımıldar) · GEÇİLME ANI (brandRed meşru, satış YASAK) · RAKİP ("bu hafta üçüncü kez", bot YASAK) · KAPANIŞ TÖRENİ (mühür sunucudan) | 1-4 |
| 3 | 11.14 | 7 GÜNLÜK DENEME: `Product.subscription.introductoryOffer` okunur · 3.1.2 ifşası · `.storekit` ×2 paritesi · ölü vaat dizesi kalkar (10 PK) | 1 |
| 4 | 20.4 | çöküş üç katman — crash-free altyapısı sıfır; üçüncü taraf SDK YASAK | 1 |
| 5 | 18.1 · 18.2 | yaş kapısı 17+ · hesap silme asimetrisi (iOS yarısı) | 1+3 |
| 6 | 11.7 | ön kayıt iOS istemcisi (backend 654 satır hazır, iOS'ta 0 çağrı) | 3 |
| 7 | 1.1 → 1.10 | görünürlük: CODEX 41 silüet · quest ışınlanma · Live Events rafı · combo/streak merdiveni sicili · VIP vitrini | 4 |
| 8 | 7.1 | kabuk katmanının dokunuş sağırlığı — anatomi worktree'sinde ölçülür, kök `MainTabView` ailesi burada | 1 |

## TAMAMLANANLAR (31 Ağu — bu hatta inen, commit kimliğiyle)

`541718aa` sıralamada ödül görünür + tahta canlı · `eedee120` sıralama anında canlı (Timer
söküldü, WS) · `f2f1bbae` + `26a0d782` AC-1 sayılmayan koşunun sebebi ekranda
(**kanıt: `karne/probe/ac1-cadence.png` · `ac1-pace.png` — indekste 25.10 İNMİŞ(sim)**) ·
`388c9299` probe LFA sekmesi · `e3625e93` ios_sozlesme_guard worktree kapsamı ·
`8fbad67b` ARK şeridi (makro ark) · `92dbf6a5` TME tören anı · `ab063810` T10 adlandırma satırı ·
`0655dae6` + `5b11fb19` LFA tap outbox (**başka oturum** — `86a3c33f`, ana klasör; "Plan §61"
belgesi diskte yok).

⚠ Bunların **yalnız 25.10'u** indekste kanıtlı; kalanı `ÖLÇÜLMEDİ` — sıradaki turda kare/ölçümle damgalanır.

## BACKLOG (gizlenmiyor)

- **WS saniyede bir kopup bağlanıyor** (outbox commit'inin kök nedeni) — sunucu tarafında mı, ölçülmedi → F19/F20 alt-faz adayı; outbox bir yama, kök neden değil.
- iOS sözleşme borcu: `evidence` · `askKind` (19.8).
- `SittingArc.swift` mikro ark (makro indi) — 6 · cila.
- DM gelen kutusu canlı rozet — indi mi, kare yok.
- Motor ikinci yarısı: `CryptoHighwayIOS-anatomi` (F0.8) — bu oturum kurar, çakışma yok (anatomi ajanı aktif değilse).
- 7 unindexed commit (yukarıda) → alt-faz damgası.
