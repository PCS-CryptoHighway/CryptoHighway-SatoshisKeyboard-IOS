# DALGA 5 — 5-YASA KARNESİ

Yöntem (plan §0 Dalga 5): simülatör DAVRANIŞ kanıtlar; fps/hitch/pil YALNIZ
cihazda (iPhone Air, Release, HUD). Kanıt görselleri: `karne/2026-08-09-sim/`
(git-dışı; klasör .gitignore'da).

## SİM YARISI — 2026-08-09 · iPhone 17 Pro sim · Debug + `-fbCustomToken` + `-uiProbe`

| Ekran | GERÇEK | KİMLİKLİ | CANLI | DÜRÜST | KUSURSUZ (davranış) |
|---|---|---|---|---|---|
| LFA Play | PASS — gerçek combo/PUAN, 10/10 rung çipi | PASS — worn aksan | PASS — HUD çalışır | PASS — DAY ONE, kök nokta | PASS — layout temiz |
| Side Navigator | PASS — pulse gerçek claim'den | PASS — TEMPEST·1/5 başlık | PASS — kademe girişi | PASS — sinyal hafızayı ezdi, rozet YAPRAKTA (rollup inişi) | PASS — kapalı 1pt kılavuzlar |
| Activity | PASS — 938.2T P1X, gerçek streak | PASS — RONIN/unvan | PASS — hero halkası | PASS — tam barda DAY ONE + NavPulse "2" | PASS |
| Inventory | PASS — 1.596.562 gerçek toplam | PASS — tier çerçeveleri | PASS | PASS — DÖVÜLMEMİŞ·TABAN köken satırı | PASS |
| Order Hub (KALİBRASYON) | PASS — Convergence 340/6/2 + 11h33m server saati | PASS — Unbroken aksanı | PASS — LIVE feed | PASS — boş Crest Hall dürüst | PASS |
| Pro | PASS — canlı BTC + edge şeridi | PASS — zincir notasyonu | PASS | PASS — SIMULATED çerçevesi + ZeroLaw boş durum | PASS |

**Sim yarısı hükmü: 6/6 ekran davranış kanıtlarıyla PASS.**

## AÇIK NOTLAR (cihaz yarısına devreden)
1. FPS/hitch/pil: yalnız cihazda okunur (HUD çalışıyor; sim değerleri karneye girmez).
2. TabBarItem→LFA Play şeridi benimsemesi: yalnız cihazda önce/sonra HUD ile (Dalga 6 kararı).
3. Envanter coachmark turu sim akışında görünmedi — olası sebep: LFA turu aktifken
   (activeScreen kilidi) probe push'u; cihazda gerçek akışta doğrulanacak.
4. Pro'da fiyat rakamı screenshot anında kısmen bulanıktı (numericText geçişi olasılığı) —
   cihazda gözle kontrol.

## CİHAZ YARISI — bekliyor
iPhone Air + Release + HUD; oyuncu (The Reader) gezinti notları + min-fps/hitch okumaları.
